# 셀프호스팅 설정 (AI 에이전트용)

이 문서는 AI 에이전트가 실행하도록 설계되었습니다. 아래 단계를 정확히 따라 로컬 Multica 인스턴스를 배포하고 연결하세요.

## 사전 요구사항

- Docker 와 Docker Compose 설치됨
- Homebrew 설치됨 (CLI 용)
- PATH 에 하나 이상의 AI 에이전트 CLI: `claude` 또는 `codex`

## 설치

```bash
# CLI 설치 + 셀프호스트 서버 구성
curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --with-server

# CLI 를 localhost 에 맞게 구성하고 인증 후 데몬 시작
multica setup self-host
```

`multica setup self-host` 를 실행하기 전에, 서버 출력 `✓ Multica 서버가 실행 중이며 CLI 준비 완료!` 를 기다리세요.

**기대 결과:**
- 프론트엔드: http://localhost:3000
- 백엔드: http://localhost:8080
- `multica` CLI 가 설치되고 localhost 에 맞게 구성됨

## 대안: 수동 설정

```bash
git clone https://github.com/evelynn/multica-kr.git
cd multica-kr
make selfhost
brew install evelynn/tap/multica-kr
multica setup self-host
```

`multica setup self-host` 명령은 다음을 수행합니다:
1. CLI 를 localhost:8080 / localhost:3000 에 연결하도록 구성
2. 로그인용 브라우저 열기 — 아무 이메일과 인증 코드 `888888` 로 로그인
3. 워크스페이스 자동 탐색
4. 백그라운드에서 데몬 시작

## 확인

```bash
multica daemon status
```

감지된 에이전트와 함께 `running` 상태가 표시되어야 합니다.

## 중지

```bash
# 데몬 중지
multica daemon stop

# 모든 Docker 서비스 중지
cd multica-kr
make selfhost-stop
```

## 커스텀 포트

기본 포트(8080/3000)가 이미 사용 중이라면:

1. `.env` 를 편집해 `PORT` 와 `FRONTEND_PORT` 변경
2. `make selfhost` 실행
3. `multica setup self-host --port <PORT> --frontend-port <FRONTEND_PORT>` 실행

## 문제 해결

- **백엔드가 준비되지 않음:** `docker compose -f docker-compose.selfhost.yml logs backend`
- **프론트엔드가 준비되지 않음:** `docker compose -f docker-compose.selfhost.yml logs frontend`
- **데몬 이슈:** `multica daemon logs`
- **헬스 체크:** `curl http://localhost:8080/health`
