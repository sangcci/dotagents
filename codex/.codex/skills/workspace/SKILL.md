---
name: workspace
description: 저장소 루트의 .claude/worktrees 아래에 브랜치 이름과 같은 경로로 git worktree를 만들고 그 안에서 작업한다. 브랜치별 작업 상태(designing, implementing 등)를 git config에 기록하고 다른 브랜치의 상태를 읽는다. 파일을 수정하는 작업에 새 브랜치가 필요할 때, 사용자가 브랜치나 worktree를 만들라고 할 때 사용한다.
---

# Workspace

현재 작업 디렉터리가 속한 Git 저장소의 메인 루트 아래 `.claude/worktrees/<브랜치 이름>`에 worktree를 만듭니다. 브랜치 이름과 디렉터리 이름은 같게 둡니다. Claude Code의 `EnterWorktree`는 `.claude/worktrees/` 밖의 경로로 들어갈 때마다 승인을 요청하므로 이 위치를 씁니다. 브랜치마다 작업 상태를 기록해 두어, 다른 worktree에서 일하는 에이전트와 사용자가 각 브랜치가 어디까지 왔는지 알 수 있게 합니다.

## 만들기

1. 브랜치 이름을 정합니다. 사용자가 지정한 이름을 그대로 쓰고, 지정하지 않았다면 작업 내용에 맞는 이름을 제안해 확인받습니다.
2. 이 스킬 폴더의 `scripts/worktree-add.sh`를 대상 저장소 안에서 실행합니다.

   ```sh
   <skill-dir>/scripts/worktree-add.sh <branch> [start-point]
   ```

   - 로컬 브랜치가 있으면 그 브랜치를 체크아웃합니다.
   - 로컬에 없고 `origin/<branch>`가 있으면 추적 브랜치로 만듭니다.
   - 둘 다 없으면 `start-point`(기본값 현재 HEAD)에서 새 브랜치를 만듭니다.
   - 브랜치가 이미 다른 worktree에 체크아웃돼 있으면 새로 만들지 않고 그 경로를 출력합니다. 이전 위치인 `.worktrees/`에 있는 worktree도 그대로 씁니다.
   - `.claude/worktrees/`가 ignore되지 않은 저장소에서는 `.git/info/exclude`에 추가합니다. 추적 중인 `.gitignore`는 수정하지 않습니다.

   스크립트는 `cd`, `&&`, 파이프와 묶지 않고 단독으로 실행합니다. Claude Code 샌드박스는 `.git/worktrees`를 읽기 전용으로 두므로, 사용자 설정의 `sandbox.excludedCommands`에 등록한 이 스크립트와 `git worktree *`만 샌드박스 밖에서 실행됩니다. 이 예외는 명령 전체가 패턴과 맞을 때만 적용됩니다. 그래도 샌드박스 때문에 실패하면 `git checkout -b`로 우회하지 말고 샌드박스 밖에서 다시 실행합니다.
3. stdout 마지막 줄이 worktree 절대 경로입니다. 세션을 이 경로로 옮기고, 이후 명령, 파일 읽기와 수정은 모두 이 경로를 기준으로 합니다.
   - Claude Code에서는 `EnterWorktree`에 `path`로 이 경로를 넘겨 세션의 작업 디렉터리를 옮깁니다. worktree를 남겨 두도록 나올 때는 `action: "keep"`을 씁니다.
   - 세션의 작업 디렉터리를 옮길 수 없는 도구라면 명령마다 작업 디렉터리를 지정합니다.
4. 처음 시작하는 상태를 기록합니다. 설계 PR이 있으면 `--design`으로 함께 넘깁니다. 설계를 다른 저장소(docs 등)에서 하는 경우 구현 브랜치는 보통 `implementing`부터 시작합니다.
5. 사용자에게 worktree 경로와 브랜치 이름을 알립니다.

`.env`처럼 Git이 추적하지 않는 파일은 worktree에 복사되지 않습니다. 작업에 필요하면 사용자에게 확인한 뒤 복사합니다.

Claude Code는 `.claude/worktrees/` 아래 worktree 중 `cleanupPeriodDays`(기본 30일)보다 오래되고 남은 작업이 없는 것을 자동으로 지울 수 있습니다. 변경된 파일, 추적하지 않는 파일, push하지 않은 커밋이 있으면 남기지만 gitignore된 파일은 작업으로 치지 않습니다. 그래서 worktree에 복사한 `.env` 같은 파일은 원본을 따로 보관하고, worktree에만 두지 않습니다.

## 상태 기록

상태는 `git config`의 `branch.<이름>.*` 키에 저장합니다. 이 값은 모든 worktree가 공유하는 `.git/config`에 있어서 다른 worktree에서도 보입니다. 로컬에만 있고 push되지 않으며, 브랜치를 삭제하거나 이름을 바꾸면 함께 지워지거나 옮겨집니다.

| 상태 | 의미 | 다른 에이전트가 할 행동 |
| --- | --- | --- |
| `designing` | 요구사항 정리와 설계 중. 코드 변경 없음 | 건드리지 않고 설계 결과만 참고 |
| `ready` | 설계 확정, 구현 대기 | 구현을 가져갈 수 있음 |
| `implementing` | 구현 중 | 같은 파일을 수정하지 않도록 충돌 가능성 확인 |
| `reviewing` | 구현을 마치고 리뷰와 수정 중 | 변경하지 않음 |
| `pr-open` | PR을 열고 머지 대기 | 리베이스 기준으로만 참고 |
| `parked` | 의도적으로 중단. 사유는 `note`에 적음 | 재개 여부를 사용자에게 확인 |

머지된 브랜치는 삭제되면서 기록도 사라지므로 `merged` 상태는 없습니다. 막힌 작업은 상태를 바꾸지 않고 `blocked`에 사유를 적습니다. 막힌 채로도 `designing`이나 `implementing`일 수 있기 때문입니다.

| 키 | 내용 |
| --- | --- |
| `status` | 위 표의 상태 |
| `updated` | 마지막으로 기록한 날짜. 상태가 얼마나 오래됐는지 판단하는 근거 |
| `note` | 지금 하는 일 한 줄 |
| `blocked` | 막힌 사유. 없으면 비워 둠 |
| `design` | 설계 PR의 URL. 머지 전후에 바뀌지 않으므로 경로 대신 URL을 씀 |
| `design-rev` | 구현을 시작할 때 설계 PR의 head 커밋 |

```sh
<skill-dir>/scripts/branch-status.sh list
<skill-dir>/scripts/branch-status.sh set <branch> <status> [--note TEXT] [--design PR_URL] [--blocked TEXT]
<skill-dir>/scripts/branch-status.sh check <branch>
```

- `set`은 상태와 `updated`를 갱신합니다. `--note ""`나 `--blocked ""`는 해당 키를 지웁니다. `--design`은 PR의 현재 head를 `design-rev`에 함께 기록하며 `gh`가 필요합니다.
- `list`는 상태가 기록된 브랜치와 worktree 경로를 보여 줍니다.
- `check`는 설계 PR의 머지 여부와, `design-rev` 이후 설계가 바뀌었는지 조회합니다.

### 에이전트가 지킬 규칙

- 작업을 시작하기 전에 `list`로 다른 브랜치의 상태를 확인합니다. `reviewing`이나 `parked` 브랜치와 겹치는 변경은 사용자에게 먼저 알립니다.
- 상태는 자동으로 갱신되지 않습니다. 단계가 바뀌는 시점(설계 확정, 구현 시작, 리뷰 시작, PR 생성, 중단)에 바로 `set`으로 기록합니다.
- `updated`가 오래된 상태는 그대로 믿지 않고, 커밋 기록과 worktree 변경으로 실제 진행 여부를 확인합니다.
- 설계 PR이 머지되기 전에 구현을 시작할 수 있습니다. 이때 설계가 리뷰에서 바뀌면 구현이 어긋나므로, `reviewing`이나 `pr-open`으로 넘기기 전에 `check`를 실행합니다. 설계가 바뀌었다면 변경분을 구현에 반영하고, 아직 머지되지 않았다면 코드 PR 본문에 설계 PR 미머지 상태로 진행했다고 적습니다.

## 돌아오기

worktree에서 맡은 작업이 끝나면(커밋이나 PR 생성까지 마쳤거나, 사용자가 다른 브랜치의 작업으로 넘어가면) 세션을 처음 시작한 디렉터리로 되돌립니다. Claude Code에서는 `ExitWorktree`를 `action: "keep"`으로 호출합니다. worktree와 브랜치는 그대로 남으므로, 다시 이어서 작업할 때는 같은 경로로 들어갑니다.

## 정리하기

사용자가 요청할 때만 정리합니다. 커밋하지 않은 변경이 있으면 먼저 알리고 확인받습니다.

```sh
git worktree remove <worktree-path>
```

브랜치 삭제는 사용자가 따로 요청한 경우에만 합니다. 브랜치를 삭제하면 상태 기록도 함께 지워집니다.
