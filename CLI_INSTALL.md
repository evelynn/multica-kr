# Multica CLI — AI 에이전트용 설치 가이드

> **대상 독자:** 이 문서는 AI 에이전트(Claude Code, Codex 등)가 읽고 단계별로 실행하도록 설계되었습니다. 각 단계는 실행할 정확한 셸 명령, 기대 결과, 오류 처리 방법을 포함합니다.

## 사용자에게 전달할 한 줄 지시문

AI 에이전트에게 다음 지시문을 주세요:

```
https://github.com/evelynn/multica-kr/blob/main/CLI_INSTALL.md 를 가져와서 지시에 따라 Multica CLI 를 이 기기에 설치하고, 로그인한 뒤, 데몬을 시작해 주세요.
```

---

## 1단계: Multica CLI 가 이미 설치되어 있는지 확인

실행:

```bash
multica version
```

- **버전 문자열이 출력되면** (예: `multica v0.x.x`): **3단계** 로 건너뜁니다.
- **명령을 찾을 수 없으면**: **2단계** 로 진행합니다.

---

## 2단계: Multica CLI 설치

> **Windows 사용자:** 아래 [옵션 C: Windows (PowerShell)](#옵션-c-windows-powershell) 로 건너뛰세요.

### 옵션 A: Homebrew (권장 — macOS/Linux)

Homebrew 가 사용 가능한지 확인:

```bash
which brew
```

`brew` 가 있다면 Homebrew 로 설치:

```bash
brew install evelynn/tap/multica-kr
```

확인:

```bash
multica version
```

버전이 정상 출력되면 **3단계** 로 건너뜁니다.

이후 업그레이드하려면:

```bash
brew upgrade evelynn/tap/multica-kr
```

### 옵션 B: GitHub Releases 에서 직접 다운로드 (macOS/Linux, Homebrew 없음)

Homebrew 를 사용할 수 없다면 바이너리를 직접 다운로드합니다.

OS 와 아키텍처를 감지한 뒤 올바른 아카이브를 다운로드:

```bash
OS=$(uname -s | tr '[:upper:]' '[:lower:]')   # "darwin" 또는 "linux"
ARCH=$(uname -m)                                # "x86_64" 또는 "arm64"

# 아키텍처 이름 정규화
if [ "$ARCH" = "x86_64" ]; then
  ARCH="amd64"
fi

# GitHub 에서 최신 릴리스 태그 가져오기
LATEST=$(curl -sI https://github.com/evelynn/multica-kr/releases/latest | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n')

# 다운로드 및 압축 해제
curl -sL "https://github.com/evelynn/multica-kr/releases/download/${LATEST}/multica_${OS}_${ARCH}.tar.gz" -o /tmp/multica.tar.gz
tar -xzf /tmp/multica.tar.gz -C /tmp multica
sudo mv /tmp/multica /usr/local/bin/multica
rm /tmp/multica.tar.gz
```

확인:

```bash
multica version
```

**실패할 경우:**
- `/usr/local/bin` 이 `$PATH` 에 포함되어 있는지 확인하세요.
- Linux 에서는 `chmod +x /usr/local/bin/multica` 가 필요할 수 있습니다.
- `sudo` 를 사용할 수 없다면 사용자가 쓸 수 있는 디렉터리에 설치하세요: `mv /tmp/multica ~/.local/bin/multica` 후 `~/.local/bin` 이 `$PATH` 에 있는지 확인.

### 옵션 C: Windows (PowerShell)

관리자 권한 없이 PowerShell 에서 실행:

```powershell
irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex
```

이 명령은 GitHub Releases 에서 최신 Windows 바이너리를 다운로드하여 `%USERPROFILE%\.multica-kr\bin\` 에 설치하고 사용자 PATH 에 추가합니다.

확인:

```powershell
multica version
```

**실패할 경우:**
- 변경된 PATH 가 적용되도록 터미널을 재시작하세요.
- Scoop 을 사용한다면 설치 프로그램이 자동으로 이를 사용합니다: `scoop bucket add multica https://github.com/evelynn/scoop-bucket.git && scoop install multica`
- 실행 정책이 스크립트를 차단한다면: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` 후 재실행.

---

## 3단계: 로그인

실행:

```bash
multica login
```

**중요:** 이 명령은 OAuth 인증을 위해 브라우저 창을 엽니다. 사용자에게 다음처럼 안내하세요:

> "Multica 로그인을 위한 브라우저 창이 열립니다. 브라우저에서 인증을 완료한 뒤 여기로 돌아와 주세요."

명령이 완료될 때까지 기다립니다. 사용자가 속한 모든 워크스페이스를 자동으로 탐색하고 추적합니다.

확인:

```bash
multica auth status
```

인증된 사용자와 서버 URL 이 표시되어야 합니다.

**로그인 실패 시:**
- 헤드리스 환경처럼 브라우저를 사용할 수 없다면, `https://app.multica.ai/settings` 에서 개인 액세스 토큰을 발급한 뒤 `multica login --token` 실행.
- 서버 URL 을 사용자 지정해야 한다면: 로그인 전에 `multica config set server_url <url>` 실행.

---

## 4단계: 데몬 시작

먼저 데몬이 이미 실행 중인지 확인:

```bash
multica daemon status
```

- **상태가 "running" 이면**: **5단계** 로 건너뜁니다.
- **상태가 "stopped" 이면** 시작:

```bash
multica daemon start
```

3초 대기 후 확인:

```bash
multica daemon status
```

`running` 상태와 감지된 에이전트(`claude`, `codex`, `opencode`, `openclaw`, `hermes` 등)가 표시되어야 합니다.

**데몬이 시작되지 않을 경우:**
- 로그 확인: `multica daemon logs`
- 포트 충돌이 발생하면 다른 프로파일로 이미 실행 중일 수 있습니다.
- 에이전트가 하나도 감지되지 않으면, 최소 하나의 AI CLI (`claude`, `codex`, `opencode`, `openclaw`, `hermes`) 가 설치되어 있고 `$PATH` 에 있는지 확인하세요.

---

## 5단계: 정상 동작 확인

실행:

```bash
multica daemon status
```

다음을 확인:
1. 상태가 `running`
2. 최소 하나의 에이전트가 나열됨 (`claude`, `codex`, `opencode`, `openclaw`, `hermes` 등)
3. 최소 하나의 워크스페이스가 추적되고 있음

에이전트 목록이 비어 있다면 사용자에게 다음과 같이 안내:

> "Multica 데몬은 실행 중이지만, AI 에이전트 CLI 가 하나도 감지되지 않았습니다. 지원되는 CLI(`claude`, `codex`, `opencode`, `openclaw`, `hermes`) 중 하나 이상을 설치한 뒤, `multica daemon stop && multica daemon start` 로 데몬을 재시작해 주세요."

---

## 요약

모든 단계가 완료되면 사용자에게 알려주세요:

> "Multica CLI 설치와 데몬 실행이 완료되었습니다. 이제 워크스페이스의 에이전트들이 이 기기에서 작업을 실행할 수 있습니다. `multica workspace list` 로 워크스페이스를 관리하고, `multica daemon logs -f` 로 데몬 로그를 확인하실 수 있습니다."
