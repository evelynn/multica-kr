# 저장소 가이드라인

이 파일은 AI 에이전트가 이 저장소의 코드를 다룰 때 참고할 가이드입니다.

> **단일 신뢰 소스:** 이 파일은 요약 포인터 문서입니다.
> 아키텍처, 코딩 규칙, 명령, 관례에 대한 권위 있는 내용은 모두 프로젝트 루트의 **CLAUDE.md** 에 있습니다. 해당 파일을 먼저 읽으세요.

## 빠른 레퍼런스

### 아키텍처

Go 백엔드 + 모노레포 프론트엔드 (pnpm workspaces + Turborepo), 공유 패키지 사용.

- `server/` — Go 백엔드 (Chi 라우터, sqlc, gorilla/websocket)
- `apps/web/` — Next.js 프론트엔드 (App Router)
- `apps/desktop/` — Electron 데스크톱 앱
- `packages/core/` — 헤드리스 비즈니스 로직 (Zustand 스토어, React Query 훅, API 클라이언트)
- `packages/ui/` — 원자적 UI 컴포넌트 (shadcn/Base UI, 비즈니스 로직 없음)
- `packages/views/` — 공유 비즈니스 페이지/컴포넌트
- `packages/tsconfig/` — 공유 TypeScript 설정

### 상태 관리 (중요)

- **React Query** 가 모든 서버 상태를 소유 (이슈, 멤버, 에이전트, 인박스, 워크스페이스 목록)
- **Zustand** 가 모든 클라이언트 상태를 소유 (현재 워크스페이스 선택, 뷰 필터, 초안, 모달)
- 모든 Zustand 스토어는 `packages/core/` 에 있어야 함 — `packages/views/` 나 앱 디렉터리 금지
- WS 이벤트는 React Query 를 무효화 — 스토어에 직접 쓰지 말 것

### 패키지 경계 (엄격한 규칙)

- `packages/core/` — react-dom 금지, localStorage 금지, process.env 금지
- `packages/ui/` — `@multica/core` import 금지
- `packages/views/` — `next/*` 금지, `react-router-dom` 금지, 라우팅은 `NavigationAdapter` 사용
- `apps/web/platform/` — Next.js API 를 쓸 수 있는 유일한 장소

### 명령

```bash
make dev              # 자동 셋업 + 모든 서비스 시작
pnpm typecheck        # TypeScript 검사
pnpm test             # TS 유닛 테스트 (Vitest)
make test             # Go 테스트
make check            # 전체 검증 파이프라인
```

전체 명령 레퍼런스는 CLAUDE.md 를 참고하세요.
