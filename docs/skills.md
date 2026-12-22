# 스킬 목록

## 구성

스킬의 규칙은 각 `SKILL.md`에 있고, 이 문서에는 스킬을 고르는 데 필요한 정보만 적는다. 스킬 하나가 표의 행 하나에 대응한다.

- **호출**: `자동`은 에이전트가 설명의 트리거를 보고 고른다. `직접`은 사용자가 `/이름`으로 호출할 때만 쓴다.
- **연결**: `SKILL.md`가 직접 참조하거나 워크플로에서 함께 쓰는 스킬이다.
- 스킬을 추가하거나 삭제하면 이 문서의 행도 함께 갱신한다.

## 개발 워크플로

| 스킬 | 역할 | 호출 | 연결 | 출처 |
| --- | --- | --- | --- | --- |
| [pr](../codex/.codex/skills/pr/SKILL.md) | PR 본문에 요약, before와 after 증거, 머지 위험(one-way 또는 two-way door)을 적는다 | 자동 | 없음 | [mattpocock/skills](https://github.com/mattpocock/skills/tree/main/skills/engineering/pr)를 한국어로 옮김. 원 출처는 Dex Horthy의 [show-me](https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md), [MIT](../codex/.codex/skills/pr/LICENSE) |
| [diagnosing-bugs](../codex/.codex/skills/diagnosing-bugs/SKILL.md) | 빨간불이 켜지는 피드백 루프를 먼저 만들고 가설, 계측, 수정, 회귀 테스트로 진행한다 | 자동 | 없음 | [mattpocock/skills](https://github.com/mattpocock/skills/tree/main/skills/engineering/diagnosing-bugs)를 한국어로 옮김, [MIT](../codex/.codex/skills/diagnosing-bugs/LICENSE) |
| [workspace](../codex/.codex/skills/workspace/SKILL.md) | 저장소 루트의 `.claude/worktrees/<브랜치>`에 git worktree를 만들고, 브랜치별 작업 상태를 git config에 기록해 다른 브랜치의 진행 상황을 읽는다 | 자동 | pr | 직접 작성, `.claude/worktrees/<브랜치>` 규칙, 생성 스크립트, 상태 기록 스크립트 |

## 학습

| 스킬 | 역할 | 호출 | 연결 | 출처 |
| --- | --- | --- | --- | --- |
| [teach](../codex/.codex/skills/teach/SKILL.md) | 여러 세션에 걸쳐 개념을 배우도록 `~/teach/<주제>/` 워크스페이스에서 가르친다 | 직접 | korean-expression | [mattpocock/skills](https://github.com/mattpocock/skills/tree/main/skills/productivity/teach)를 한국어로 옮기고, 원리 사슬과 자료 조사 기준을 더함, [MIT](../codex/.codex/skills/teach/LICENSE) |

## 한국어 글쓰기

| 스킬 | 역할 | 호출 | 연결 | 출처 |
| --- | --- | --- | --- | --- |
| [korean-expression](../codex/.codex/skills/korean-expression/SKILL.md) | 의미가 분명하고 자연스러운 한국어로 답변과 문서를 쓴다. 한국어 답변의 기본 기준이다 | 자동 | humanize-korean | Billit의 [한국어 표현 가이드](https://github.com/JECT-Study/Billit-5th-Docs/blob/main/guide/한국어%20표현%20가이드.md)를 바탕으로 작성, 원 출처는 [snflkd/fluent-korean](https://github.com/snflkd/fluent-korean). ASD-STE100, EARS, ISO/IEC/IEEE 29148과 [토스 테크니컬 라이팅 가이드](https://technical-writing.dev/sentence/index.html) 참고. K16은 [blader/humanizer](https://github.com/blader/humanizer)에서 골라 옮김 |
| [humanize-korean](../codex/.codex/skills/humanize-korean/SKILL.md) | AI가 쓴 한국어 글의 번역투와 기계적 표현을 내용 변경 없이 윤문한다 | 자동 | korean-expression | [epoko77-ai/im-not-ai](https://github.com/epoko77-ai/im-not-ai/tree/14aeb52d13e737beb4e999cb7cb92275d0969689), [MIT](../codex/.codex/skills/humanize-korean/LICENSE) |
| [cv-writing](../codex/.codex/skills/cv-writing/SKILL.md) | 개발자 이력서, 경력기술서, 포트폴리오의 경험 선별과 성과 표현을 다듬는다 | 자동 | 없음 | 개인 이력서 개정 과정에서 정리한 [작성 가이드](../codex/.codex/skills/cv-writing/references/cv-style-guide.md) |
