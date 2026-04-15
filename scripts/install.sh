#!/usr/bin/env bash
# Multica 설치 프로그램 (한국어 배포판) — CLI를 설치하고 선택적으로 셀프호스트 서버를 구성합니다.
#
# CLI 설치 / 업그레이드만 수행:
#   curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash
#
# CLI 설치 + 셀프호스트 서버 구성:
#   curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --with-server
#
# 설치가 끝나면 `multica setup` 명령으로 환경을 구성하세요.
#
set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
REPO_URL="https://github.com/evelynn/multica-kr.git"
REPO_WEB_URL="https://github.com/evelynn/multica-kr"  # without .git, for GitHub web APIs
INSTALL_DIR="${MULTICA_INSTALL_DIR:-$HOME/.multica-kr/server}"
BREW_PACKAGE="evelynn/tap/multica-kr"
# 기본 로케일/시간대 (한국어 배포판)
export LANG="${LANG:-ko_KR.UTF-8}"
export TZ="${TZ:-Asia/Seoul}"

# Colors (disabled when not a terminal)
if [ -t 1 ] || [ -t 2 ]; then
  BOLD='\033[1m'
  GREEN='\033[0;32m'
  YELLOW='\033[0;33m'
  RED='\033[0;31m'
  CYAN='\033[0;36m'
  RESET='\033[0m'
else
  BOLD='' GREEN='' YELLOW='' RED='' CYAN='' RESET=''
fi

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
info()  { printf "${BOLD}${CYAN}==> %s${RESET}\n" "$*"; }
ok()    { printf "${BOLD}${GREEN}✓ %s${RESET}\n" "$*"; }
warn()  { printf "${BOLD}${YELLOW}⚠ %s${RESET}\n" "$*" >&2; }
fail()  { printf "${BOLD}${RED}✗ %s${RESET}\n" "$*" >&2; exit 1; }

command_exists() { command -v "$1" >/dev/null 2>&1; }

detect_os() {
  case "$(uname -s)" in
    Darwin) OS="darwin" ;;
    Linux)  OS="linux" ;;
    MINGW*|MSYS*|CYGWIN*)
            fail "이 스크립트는 Windows를 지원하지 않습니다. PowerShell 설치 프로그램을 사용하세요:
  irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex" ;;
    *)      fail "지원하지 않는 운영체제입니다: $(uname -s). Multica는 macOS, Linux, Windows를 지원합니다." ;;
  esac

  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)  ARCH="amd64" ;;
    aarch64) ARCH="arm64" ;;
    arm64)   ARCH="arm64" ;;
    *)       fail "지원하지 않는 아키텍처입니다: $ARCH" ;;
  esac
}

# ---------------------------------------------------------------------------
# CLI Installation
# ---------------------------------------------------------------------------
install_cli_brew() {
  info "Homebrew를 통해 Multica CLI를 설치합니다..."
  if ! brew tap evelynn/tap 2>/dev/null; then
    fail "Homebrew tap 추가에 실패했습니다. 네트워크 연결을 확인하세요."
  fi
  # brew install exits non-zero if already installed on older Homebrew versions
  if ! brew install "$BREW_PACKAGE" 2>/dev/null; then
    if brew list "$BREW_PACKAGE" >/dev/null 2>&1; then
      ok "Multica CLI가 이미 Homebrew로 설치되어 있습니다"
    else
      fail "Homebrew를 통한 multica 설치에 실패했습니다."
    fi
  else
    ok "Homebrew를 통해 Multica CLI를 설치했습니다"
  fi
}

install_cli_binary() {
  info "GitHub Releases에서 Multica CLI를 설치합니다..."

  # 최신 릴리스 태그 가져오기
  local latest
  latest=$(curl -sI "$REPO_WEB_URL/releases/latest" 2>/dev/null | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n' || true)
  if [ -z "$latest" ]; then
    fail "최신 릴리스를 확인할 수 없습니다. 네트워크 연결을 확인하세요."
  fi

  local url="https://github.com/evelynn/multica-kr/releases/download/${latest}/multica_${OS}_${ARCH}.tar.gz"
  local tmp_dir
  tmp_dir=$(mktemp -d)

  info "다운로드 중: $url ..."
  if ! curl -fsSL "$url" -o "$tmp_dir/multica.tar.gz"; then
    rm -rf "$tmp_dir"
    fail "CLI 바이너리 다운로드에 실패했습니다."
  fi

  tar -xzf "$tmp_dir/multica.tar.gz" -C "$tmp_dir" multica

  # Try /usr/local/bin first, fall back to ~/.local/bin
  local bin_dir="/usr/local/bin"
  if [ -w "$bin_dir" ]; then
    mv "$tmp_dir/multica" "$bin_dir/multica"
  elif command_exists sudo; then
    sudo mv "$tmp_dir/multica" "$bin_dir/multica"
  else
    bin_dir="$HOME/.local/bin"
    mkdir -p "$bin_dir"
    mv "$tmp_dir/multica" "$bin_dir/multica"
    chmod +x "$bin_dir/multica"
    # Add to PATH if not already there
    if ! echo "$PATH" | tr ':' '\n' | grep -q "^$bin_dir$"; then
      export PATH="$bin_dir:$PATH"
      add_to_path "$bin_dir"
    fi
  fi

  rm -rf "$tmp_dir"
  ok "Multica CLI가 $bin_dir/multica 에 설치되었습니다"
}

add_to_path() {
  local dir="$1"
  local line="export PATH=\"$dir:\$PATH\""
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [ -f "$rc" ] && ! grep -qF "$dir" "$rc"; then
      printf '\n# Multica 설치 프로그램이 추가함\n%s\n' "$line" >> "$rc"
    fi
  done
}

get_latest_version() {
  # grep exits 1 when no match; use `|| true` to avoid triggering pipefail
  curl -sI "$REPO_WEB_URL/releases/latest" 2>/dev/null | grep -i '^location:' | sed 's/.*tag\///' | tr -d '\r\n' || true
}

upgrade_cli_brew() {
  info "Homebrew를 통해 Multica CLI를 업그레이드합니다..."
  brew update 2>/dev/null || true
  if brew upgrade "$BREW_PACKAGE" 2>/dev/null; then
    ok "Homebrew를 통해 Multica CLI를 업그레이드했습니다"
  else
    # brew upgrade exits non-zero if already up to date
    ok "Multica CLI가 이미 최신 버전입니다"
  fi
}

install_cli() {
  if command_exists multica; then
    local current_ver
    # `multica version` 출력 예: "multica v0.1.13 (commit: abc1234)" — 버전만 추출
    current_ver=$(multica version 2>/dev/null | awk '{print $2}' || echo "unknown")

    local latest_ver
    latest_ver=$(get_latest_version)

    # 정규화: 비교를 위해 앞의 'v' 제거
    local current_cmp="${current_ver#v}"
    local latest_cmp="${latest_ver#v}"

    if [ -z "$latest_ver" ] || [ "$current_cmp" = "$latest_cmp" ]; then
      ok "Multica CLI가 최신 상태입니다 ($current_ver)"
      return 0
    fi

    info "설치된 Multica CLI $current_ver, 최신 버전 $latest_ver — 업그레이드 중..."
    if command_exists brew && brew list "$BREW_PACKAGE" >/dev/null 2>&1; then
      upgrade_cli_brew
    else
      install_cli_binary
    fi

    local new_ver
    new_ver=$(multica version 2>/dev/null | awk '{print $2}' || echo "unknown")
    ok "Multica CLI 업그레이드 완료 ($current_ver → $new_ver)"
    return 0
  fi

  if command_exists brew; then
    install_cli_brew
  else
    install_cli_binary
  fi

  # 검증
  if ! command_exists multica; then
    fail "CLI는 설치되었으나 'multica' 명령을 PATH에서 찾을 수 없습니다. 셸을 다시 시작해 보세요."
  fi
}

# ---------------------------------------------------------------------------
# Docker check
# ---------------------------------------------------------------------------
check_docker() {
  if ! command_exists docker; then
    printf "\n"
    fail "Docker가 설치되어 있지 않습니다. Multica 셀프호스팅에는 Docker와 Docker Compose가 필요합니다.

Docker 설치:
  macOS:  https://docs.docker.com/desktop/install/mac-install/
  Linux:  https://docs.docker.com/engine/install/

Docker 설치 후 이 스크립트를 --with-server 옵션으로 다시 실행하세요."
  fi

  if ! docker info >/dev/null 2>&1; then
    fail "Docker는 설치되어 있지만 실행 중이 아닙니다. Docker를 실행한 뒤 스크립트를 다시 실행하세요."
  fi

  ok "Docker 사용 가능"
}

# ---------------------------------------------------------------------------
# Server setup (self-host / --with-server)
# ---------------------------------------------------------------------------
setup_server() {
  info "Multica 서버를 설정합니다..."

  if [ -d "$INSTALL_DIR/.git" ]; then
    info "$INSTALL_DIR 의 기존 설치를 업데이트합니다..."
    cd "$INSTALL_DIR"
    git fetch origin main --depth 1 2>/dev/null || true
    git reset --hard origin/main 2>/dev/null || true
  else
    info "Multica 저장소를 복제합니다..."
    if ! command_exists git; then
      fail "Git이 설치되어 있지 않습니다. Git을 설치한 뒤 다시 실행하세요."
    fi
    # 이전에 중단된 clone 의 잔여 디렉터리를 제거
    if [ -d "$INSTALL_DIR" ]; then
      warn "불완전한 설치 디렉터리를 제거합니다: $INSTALL_DIR..."
      rm -rf "$INSTALL_DIR"
    fi
    mkdir -p "$(dirname "$INSTALL_DIR")"
    git clone --depth 1 "$REPO_URL" "$INSTALL_DIR"
    cd "$INSTALL_DIR"
  fi

  ok "저장소 준비 완료: $INSTALL_DIR"

  # 필요 시 .env 생성
  if [ ! -f .env ]; then
    info "무작위 JWT_SECRET 과 함께 .env 를 생성합니다..."
    cp .env.example .env
    local jwt
    jwt=$(openssl rand -hex 32)
    if [ "$(uname -s)" = "Darwin" ]; then
      sed -i '' "s/^JWT_SECRET=.*/JWT_SECRET=$jwt/" .env
    else
      sed -i "s/^JWT_SECRET=.*/JWT_SECRET=$jwt/" .env
    fi
    ok ".env 생성 완료 (무작위 JWT_SECRET 적용)"
  else
    ok "기존 .env 를 사용합니다"
  fi

  # Docker Compose 시작
  info "Multica 서비스를 시작합니다 (최초 실행 시 수 분 소요될 수 있습니다)..."
  docker compose -f docker-compose.selfhost.yml up -d --build

  # 헬스 체크 대기
  info "백엔드가 준비될 때까지 기다리는 중..."
  local ready=false
  for i in $(seq 1 45); do
    if curl -sf http://localhost:8080/health >/dev/null 2>&1; then
      ready=true
      break
    fi
    sleep 2
  done

  if [ "$ready" = true ]; then
    ok "Multica 서버가 실행 중입니다"
  else
    warn "서버가 아직 시작 중입니다. 다음 명령으로 로그를 확인할 수 있습니다:"
    echo "  cd $INSTALL_DIR && docker compose -f docker-compose.selfhost.yml logs"
    echo ""
  fi
}


# ---------------------------------------------------------------------------
# Main: Default mode (install / upgrade CLI only)
# ---------------------------------------------------------------------------
run_default() {
  printf "\n"
  printf "${BOLD}  Multica — 설치 프로그램 (한국어 배포판)${RESET}\n"
  printf "\n"

  detect_os
  install_cli

  printf "\n"
  printf "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
  printf "${BOLD}${GREEN}  ✓ Multica CLI 준비 완료!${RESET}\n"
  printf "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
  printf "\n"
  printf "  ${BOLD}다음 단계: 환경을 구성하세요${RESET}\n"
  printf "\n"
  printf "     ${CYAN}multica setup${RESET}                # Multica Cloud (multica.ai) 에 연결\n"
  printf "     ${CYAN}multica setup self-host${RESET}       # 셀프호스트 서버에 연결\n"
  printf "\n"
  printf "  ${BOLD}셀프호스팅이 필요하신가요?${RESET} 먼저 서버를 설치하세요:\n"
  printf "     curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --with-server\n"
  printf "\n"
}

# ---------------------------------------------------------------------------
# Main: With-server mode (provision self-host infrastructure + install CLI)
# ---------------------------------------------------------------------------
run_with_server() {
  printf "\n"
  printf "${BOLD}  Multica — 셀프호스트 설치 프로그램 (한국어 배포판)${RESET}\n"
  printf "  서버 인프라 구성 + CLI 설치\n"
  printf "\n"

  detect_os
  check_docker
  setup_server
  install_cli

  printf "\n"
  printf "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
  printf "${BOLD}${GREEN}  ✓ Multica 서버가 실행 중이며 CLI 준비 완료!${RESET}\n"
  printf "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
  printf "\n"
  printf "  ${BOLD}프론트엔드:${RESET}  http://localhost:3000\n"
  printf "  ${BOLD}백엔드:${RESET}     http://localhost:8080\n"
  printf "  ${BOLD}서버 경로:${RESET}   %s\n" "$INSTALL_DIR"
  printf "\n"
  printf "  ${BOLD}다음 단계: CLI를 서버에 연결하도록 구성${RESET}\n"
  printf "\n"
  printf "     ${CYAN}multica setup self-host${RESET}   # 구성 + 인증 + 데몬 시작\n"
  printf "\n"
  printf "  기본 인증 코드: ${BOLD}888888${RESET}\n"
  printf "\n"
  printf "  ${BOLD}모든 서비스를 중지하려면:${RESET}\n"
  printf "     curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash -s -- --stop\n"
  printf "\n"
}

# ---------------------------------------------------------------------------
# Stop: shut down a self-hosted installation
# ---------------------------------------------------------------------------
run_stop() {
  printf "\n"
  info "Multica 서비스를 중지합니다..."

  if [ -d "$INSTALL_DIR" ]; then
    cd "$INSTALL_DIR"
    if [ -f docker-compose.selfhost.yml ]; then
      docker compose -f docker-compose.selfhost.yml down
      ok "Docker 서비스 중지 완료"
    else
      warn "$INSTALL_DIR 에 docker-compose.selfhost.yml 파일이 없습니다"
    fi
  else
    warn "$INSTALL_DIR 에 Multica 설치본을 찾을 수 없습니다"
  fi

  if command_exists multica; then
    multica daemon stop 2>/dev/null && ok "데몬 중지 완료" || true
  fi

  printf "\n"
}

# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------
main() {
  local mode="default"

  while [ $# -gt 0 ]; do
    case "$1" in
      --with-server) mode="with-server" ;;
      --local)       mode="with-server" ;;  # backwards compat alias
      --stop)        mode="stop" ;;
      --help|-h)
        echo "사용법: install.sh [--with-server | --stop]"
        echo ""
        echo "  (기본)          Multica CLI 설치 / 업그레이드"
        echo "  --with-server   CLI 설치 + 셀프호스트 서버 구성 (Docker)"
        echo "  --stop          셀프호스트 설치본 중지"
        echo ""
        echo "설치 후 'multica setup' 명령으로 환경을 구성하세요."
        exit 0
        ;;
      *) warn "알 수 없는 옵션: $1" ;;
    esac
    shift
  done

  case "$mode" in
    default)     run_default ;;
    with-server) run_with_server ;;
    stop)        run_stop ;;
  esac
}

main "$@"
