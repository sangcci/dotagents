#!/usr/bin/env bash
# 사용법:
#   branch-status.sh list
#   branch-status.sh set <branch> <status> [--note TEXT] [--design PR_URL] [--blocked TEXT]
#   branch-status.sh check <branch>
# 브랜치 상태를 git config의 branch.<name>.* 키에 기록하고 읽는다.
# config는 모든 worktree가 공유하는 common dir에 저장되므로 다른 worktree에서도 보인다.
set -euo pipefail

statuses="designing ready implementing reviewing pr-open parked"

usage() {
  cat >&2 <<EOF
usage: $(basename "$0") list
       $(basename "$0") set <branch> <status> [--note TEXT] [--design PR_URL] [--blocked TEXT]
       $(basename "$0") check <branch>
status: $statuses
EOF
  exit 2
}

cfg() { git config --get "branch.$1.$2" || true; }

cmd_list() {
  local paths key name path
  paths=$(git worktree list --porcelain | awk '/^worktree /{p=substr($0,10)} /^branch /{sub("refs/heads/","",$2); print $2"\t"p}')
  git config --get-regexp '^branch\..*\.status$' | while read -r key _; do
    name=${key#branch.}
    name=${name%.status}
    path=$(printf '%s\n' "$paths" | awk -F'\t' -v b="$name" '$1==b{print $2}')
    echo "$name  $(cfg "$name" status)  $(cfg "$name" updated)  ${path:--}"
    for field in note design blocked; do
      [ -z "$(cfg "$name" "$field")" ] || echo "  $field: $(cfg "$name" "$field")"
    done
  done
}

cmd_set() {
  [ $# -ge 2 ] || usage
  local branch=$1 status=$2
  shift 2
  git show-ref --verify --quiet "refs/heads/$branch" || { echo "브랜치가 없습니다: $branch" >&2; exit 1; }
  case " $statuses " in
    *" $status "*) ;;
    *) echo "알 수 없는 상태입니다: $status (가능한 값: $statuses)" >&2; exit 2 ;;
  esac

  git config "branch.$branch.status" "$status"
  git config "branch.$branch.updated" "$(date +%F)"

  while [ $# -gt 0 ]; do
    [ $# -ge 2 ] || usage
    case $1 in
      --note) set_or_unset "$branch" note "$2" ;;
      --blocked) set_or_unset "$branch" blocked "$2" ;;
      --design) set_design "$branch" "$2" ;;
      *) usage ;;
    esac
    shift 2
  done
}

# 빈 문자열이면 키를 지운다.
set_or_unset() {
  if [ -n "$3" ]; then
    git config "branch.$1.$2" "$3"
  else
    git config --unset "branch.$1.$2" || true
  fi
}

# 설계 PR URL과 그 시점의 head 커밋을 함께 기록한다.
set_design() {
  git config "branch.$1.design" "$2"
  local rev
  if rev=$(gh pr view "$2" --json headRefOid -q .headRefOid 2>/dev/null) && [ -n "$rev" ]; then
    git config "branch.$1.design-rev" "$rev"
  else
    echo "설계 PR의 head를 조회하지 못해 design-rev를 기록하지 않았습니다." >&2
  fi
}

cmd_check() {
  [ $# -eq 1 ] || usage
  local branch=$1 design recorded state head
  design=$(cfg "$branch" design)
  [ -n "$design" ] || { echo "design이 기록되어 있지 않습니다: $branch" >&2; exit 1; }
  recorded=$(cfg "$branch" design-rev)
  read -r state head < <(gh pr view "$design" --json state,headRefOid -q '[.state, .headRefOid] | @tsv')
  echo "design: $design"
  echo "state: $state"
  if [ -z "$recorded" ]; then
    echo "design-rev: 기록 없음"
  elif [ "$recorded" = "$head" ]; then
    echo "design-rev: 변경 없음"
  else
    echo "design-rev: 설계가 바뀌었습니다 ($recorded -> $head)"
  fi
}

[ $# -ge 1 ] || usage
cmd=$1
shift
case $cmd in
  list) cmd_list ;;
  set) cmd_set "$@" ;;
  check) cmd_check "$@" ;;
  *) usage ;;
esac
