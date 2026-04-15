# 셀프호스팅 가이드

내가 운영하는 인프라에 Multica 를 몇 분 만에 배포할 수 있습니다. 이 배포판은 한국어 UI, `Asia/Seoul` 시간대, `ko_KR.UTF-8` 로케일을 기본값으로 합니다.

## 아키텍처

| 구성 요소 | 설명 | 기술 스택 |
|-----------|-------------|------------|
| **백엔드** | REST API + WebSocket 서버 | Go (단일 바이너리) |
| **프론트엔드** | 웹 애플리케이션 | Next.js 16 |
| **데이터베이스** | 주 데이터 저장소 | PostgreSQL 17 + pgvector |

로컬에서 AI 에이전트를 실행하려는 사용자는 추가로 **`multica` CLI** 를 설치하고, 본인 기기에서 **에이전트 데몬**을 실행합니다.

## 빠른 설치 (권장)

서버, CLI, 구성까지 두 개의 명령으로 끝내세요:

```bash
# 1. CLI 설치 + 셀프호스트 서버 구성
curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --with-server

# 2. CLI 구성, 인증, 데몬 시작
multica setup self-host
```

이 스크립트는 저장소를 복제하고, Docker Compose 로 모든 서비스를 시작하고, `multica` CLI 를 설치한 뒤 localhost 에 맞게 구성합니다.

http://localhost:3000 을 열고 아무 이메일과 인증 코드 **`888888`** 로 로그인하세요.

> **사전 요구사항:** Docker 와 Docker Compose 가 설치되어 있어야 합니다. 스크립트가 이를 확인하고 누락 시 설치 링크를 안내합니다.
>
> **CLI 만 필요하신가요?** 셀프호스트 서버가 이미 실행 중이고 macOS/Linux 기기에 CLI 만 필요하다면 Homebrew 로 설치하세요:
>
> ```bash
> brew install evelynn/tap/multica-kr
> ```

---

## 단계별 설치 (대안)

각 단계를 수동으로 실행하고 싶다면:

### 1단계 — 서버 시작

**사전 요구사항:** Docker 와 Docker Compose.

```bash
git clone https://github.com/evelynn/multica-kr.git
cd multica-kr
make selfhost
```

`make selfhost` 는 예제로부터 `.env` 를 자동 생성하고, 무작위 `JWT_SECRET` 을 발급한 뒤 Docker Compose 로 모든 서비스를 시작합니다.

준비가 끝나면:

- **프론트엔드:** http://localhost:3000
- **백엔드 API:** http://localhost:8080

> **참고:** Docker Compose 단계를 수동으로 실행하고 싶다면 아래 [수동 Docker Compose 설정](#수동-docker-compose-설정)을 참고하세요.

### 2단계 — 로그인

브라우저에서 http://localhost:3000 을 열고, 아무 이메일 주소를 입력한 뒤 인증 코드 **`888888`** 로 로그인합니다.

> 이 마스터 코드는 프로덕션이 아닌 환경(즉, `APP_ENV` 가 `production` 이 아닌 경우)에서만 동작합니다. 프로덕션에서는 이메일 공급자를 구성하세요 — [고급 설정](SELF_HOSTING_ADVANCED.md#email-required-for-authentication) 참고.

### 3단계 — CLI 설치 및 데몬 시작

데몬은 내 로컬 머신(도커 내부가 아님)에서 실행됩니다. 설치된 AI 에이전트 CLI 를 감지해 서버에 등록하고, 에이전트에게 작업이 할당되면 이를 실행합니다.

AI 에이전트를 로컬에서 실행하려는 팀원은 다음을 수행해야 합니다:

### a) CLI 와 AI 에이전트 설치

```bash
brew install evelynn/tap/multica-kr
```

최소 하나 이상의 AI 에이전트 CLI 도 설치해야 합니다:
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (`claude` 명령이 PATH 에 있어야 함)
- [Codex](https://github.com/openai/codex) (`codex` 명령이 PATH 에 있어야 함)
- [OpenClaw](https://github.com/openclaw/openclaw) (`openclaw` 명령이 PATH 에 있어야 함)
- [OpenCode](https://github.com/anomalyco/opencode) (`opencode` 명령이 PATH 에 있어야 함)
- [Hermes](https://github.com/NousResearch/hermes) (`hermes` 명령이 PATH 에 있어야 함)

### b) 원클릭 셋업

```bash
multica setup self-host
```

이 명령이 자동으로:
1. CLI 를 `localhost` (포트 8080/3000) 에 연결하도록 구성
2. 인증을 위해 브라우저를 엽니다
3. 워크스페이스를 탐색합니다
4. 백그라운드에서 데몬을 시작합니다

커스텀 도메인을 사용하는 온프레미스 배포라면:

```bash
multica setup self-host --server-url https://api.example.com --app-url https://app.example.com
```

데몬이 실행 중인지 확인하려면:

```bash
multica daemon status
```

> **대안:** 수동 단계를 선호한다면 아래 [수동 CLI 구성](#수동-cli-구성)을 참고하세요.

### 4단계 — 확인 및 사용 시작

1. http://localhost:3000 에서 워크스페이스를 엽니다
2. **설정 → 런타임** 으로 이동하면 내 기기가 나열된 것을 볼 수 있어야 합니다
3. **설정 → 에이전트** 로 이동해 새 에이전트를 생성합니다
4. 이슈를 생성해 에이전트에 할당하면 — 에이전트가 자동으로 작업을 가져갑니다

## 서비스 중지

설치 스크립트로 설치했다면:

```bash
curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --stop
```

저장소를 수동으로 복제했다면:

```bash
# Docker Compose 서비스 중지 (백엔드, 프론트엔드, 데이터베이스)
make selfhost-stop

# 로컬 데몬 중지
multica daemon stop
```

## Multica Cloud 로 전환

셀프호스팅을 사용하다가 CLI 를 [Multica Cloud](https://multica.ai) 로 전환하려면:

```bash
multica setup
```

이 명령은 CLI 를 multica.ai 에 맞게 재구성하고, 재인증하며, 데몬을 재시작합니다. 기존 구성을 덮어쓰기 전에 확인 프롬프트가 표시됩니다.

> 로컬 Docker 서비스는 영향을 받지 않습니다. 더 이상 필요하지 않다면 별도로 중지하세요.

## 업데이트 후 재빌드

```bash
git pull
make selfhost
```

마이그레이션은 백엔드 시작 시 자동으로 실행됩니다.

---

## 수동 Docker Compose 설정

`make selfhost` 대신 Docker Compose 단계를 직접 실행하고 싶다면:

```bash
git clone https://github.com/evelynn/multica-kr.git
cd multica-kr
cp .env.example .env
```

`.env` 를 편집하세요 — 최소한 `JWT_SECRET` 은 변경해야 합니다:

```bash
JWT_SECRET=$(openssl rand -hex 32)
```

그 후 모든 서비스를 시작합니다:

```bash
docker compose -f docker-compose.selfhost.yml up -d
```

## 수동 CLI 구성

`multica setup` 대신 CLI 를 단계별로 구성하고 싶다면:

```bash
# CLI 가 로컬 서버를 바라보도록 설정
multica config set server_url http://localhost:8080
multica config set app_url http://localhost:3000

# 로그인 (브라우저가 열림)
multica login

# 데몬 시작
multica daemon start
```

TLS 가 적용된 프로덕션 배포의 경우:

```bash
multica config set app_url https://app.example.com
multica config set server_url https://api.example.com
multica login
multica daemon start
```

## 고급 설정

환경 변수, 수동 셋업(Docker 없이), 리버스 프록시 구성, 데이터베이스 셋업 등에 대한 자세한 내용은 [고급 설정 가이드](SELF_HOSTING_ADVANCED.md) 를 참고하세요.
