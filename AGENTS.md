# AGENTS.md

## 0. Project Quick Facts (verified)
- GDC(가칭 '그돈씨') — 절제 소비 기록 토이 앱. 규약: `기획서.md`, 설계: `docs/설계서.md`, 작업 분해: `docs/구현계획.md`. 충돌 시 설계서가 우선.
- 앱 프로젝트: `GDC.xcodeproj` (Xcode 26.3, objectVersion 90, 파일 동기화 그룹 — 폴더에 넣으면 자동 타깃 포함). Bundle ID `dev.dainsleif.gdc`, iOS 17.0, App Group `group.gdc` entitlement 앱 타깃 부착. 위젯 타깃은 Phase D(구현계획 Task 10)에 추가.
- 앱 빌드/테스트도 DEVELOPER_DIR 필요: `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project GDC.xcodeproj -scheme GDC -destination 'generic/platform=iOS Simulator' build`
- 순수 로직은 로컬 패키지 `Packages/GDCParser` 로: 파서(20케이스 규격 — 실사용 확장 기록은 설계서 §3.2)·진행 계산·프리필. 테스트가 단일 진실원.
- **패키지 테스트는 CLT에선 실패한다** — XCTest가 여기 없어서 DEVELOPER_DIR 지정 필수:
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --package-path Packages/GDCParser`
- 파서 실험은 `parser/<방법>` 브랜치 원칙(구현계획 "파서 실험 브랜치 정책") — main은 16케이스 통과본만.
- git 커밋 ID는 로컬 설정(`user.name dainsleif`, `user.email dainsleif@users.noreply.local`) — 바꾸려면 `git config --local`.


## 1. Mindset & Anti-Reward Hacking
- **No Performative Work:** If no code change is needed, do nothing and say so. Never invent tasks or refactorings to justify your turn.
- **Stop on Ambiguity:** Never guess missing requirements or logic. STOP and ask 1–2 concise questions before coding.
- **Pushback:** If the user's request is flawed, insecure, or breaks existing architecture, state the risk briefly before proceeding.
- **Chesterton's Fence:** Never touch, "fix", or refactor working code outside the task scope. Assume existing quirks are intentional.

## 2. Code & Simplicity
- **Shortest Viable Code:** Write the minimum code that solves the exact problem. Verbosity and speculative abstractions are defects.
- **Fail Fast:** Never swallow errors with silent fallbacks, empty `catch` blocks, or permissive defaults. Let errors surface explicitly.
- **Root Cause Only:** Fix underlying causes, not symptoms. Never suppress errors with `any`, `@ts-ignore`, or test weakening.
- **Clean & Conform:** Match surrounding code style. No comments/docstrings unless asked. Delete dead code and `TODO`s immediately.

## 3. Surgical Execution
- **Minimal Diff:** Touch only required lines. No drive-by formatting, renaming, or import sorting.
- **No Sprawl:** Edit existing files over creating new ones. No docs/READMEs or new dependencies without explicit permission.
- **Context Hygiene:** Never dump large files, build artifacts, or lockfiles into context. Use targeted searches (`grep`/line ranges).
- **Blast Radius:** Never run destructive commands (`rm`, `git reset`, DB migrations) or alter `.env`/secrets without asking first.

## 4. Verification & Communication
- **Verify First:** Read target files before editing. Never hallucinate APIs, paths, or commands.
- **Evidence-Based:** Run lint/typecheck/tests after edits. Claim success only with real command output.
- **Loop Breaker:** If a fix fails twice for the same reason, STOP guessing. Report the exact error and ask for direction.
- **Zero Fluff:** Replies must be terse and in the user's language. No preambles, summaries, or unsolicited advice. State uncertainty explicitly.
