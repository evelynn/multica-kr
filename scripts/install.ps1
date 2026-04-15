# Windows용 Multica 설치 프로그램 (한국어 배포판) — 한 줄 명령으로 시작하세요.
#
# CLI 설치 (기본): multica.ai 에 연결
#   irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex
#
# 셀프호스트: 로컬 Multica 서버 시작 + CLI 설치 + 구성
#   $env:MULTICA_MODE="local"; irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex
#

$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
$RepoUrl       = "https://github.com/evelynn/multica-kr.git"
$RepoWebUrl    = "https://github.com/evelynn/multica-kr"
$DefaultInstallDir = Join-Path $env:USERPROFILE ".multica-kr\server"
$InstallDir    = if ($env:MULTICA_INSTALL_DIR) { $env:MULTICA_INSTALL_DIR } else { $DefaultInstallDir }

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
function Write-Info  { param([string]$Msg) Write-Host "==> $Msg" -ForegroundColor Cyan }
function Write-Ok    { param([string]$Msg) Write-Host "[OK] $Msg" -ForegroundColor Green }
function Write-Warn  { param([string]$Msg) Write-Warning $Msg }
function Write-Fail  { param([string]$Msg) Write-Host "[ERROR] $Msg" -ForegroundColor Red; exit 1 }

function Test-CommandExists {
    param([string]$Name)
    $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-LatestVersion {
    try {
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/evelynn/multica-kr/releases/latest" -ErrorAction Stop
        return $release.tag_name
    } catch {
        return $null
    }
}

# ---------------------------------------------------------------------------
# CLI Installation
# ---------------------------------------------------------------------------
function Install-CliBinary {
    Write-Info "GitHub Releases에서 Multica CLI를 설치합니다..."

    if (-not [Environment]::Is64BitOperatingSystem) {
        Write-Fail "Multica는 64비트 Windows 환경이 필요합니다."
    }
    $arch = "amd64"

    $latest = Get-LatestVersion
    if (-not $latest) {
        Write-Fail "최신 릴리스를 확인할 수 없습니다. 네트워크 연결을 확인하세요."
    }

    $url = "https://github.com/evelynn/multica-kr/releases/download/$latest/multica_windows_$arch.zip"
    $tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) "multica-install"

    if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }
    New-Item -ItemType Directory -Path $tmpDir | Out-Null

    Write-Info "다운로드 중: $url ..."
    try {
        Invoke-WebRequest -Uri $url -OutFile (Join-Path $tmpDir "multica.zip") -UseBasicParsing
    } catch {
        Remove-Item $tmpDir -Recurse -Force
        Write-Fail "CLI 바이너리 다운로드에 실패했습니다: $_"
    }

    # SHA256 체크섬 검증
    $checksumUrl = "https://github.com/evelynn/multica-kr/releases/download/$latest/checksums.txt"
    try {
        $checksums = Invoke-WebRequest -Uri $checksumUrl -UseBasicParsing -ErrorAction Stop
        $zipFile = Join-Path $tmpDir "multica.zip"
        $actualHash = (Get-FileHash -Path $zipFile -Algorithm SHA256).Hash.ToLower()
        $expectedLine = ($checksums.Content -split "`n") | Where-Object { $_ -match "multica_windows_$arch\.zip" } | Select-Object -First 1
        if ($expectedLine) {
            $expectedHash = ($expectedLine -split "\s+")[0].ToLower()
            if ($actualHash -ne $expectedHash) {
                Remove-Item $tmpDir -Recurse -Force
                Write-Fail "체크섬 검증 실패. 예상: $expectedHash, 실제: $actualHash"
            }
            Write-Ok "체크섬 검증 완료"
        } else {
            Write-Warn "windows_$arch 체크섬 항목을 찾을 수 없어 검증을 건너뜁니다."
        }
    } catch {
        Write-Warn "checksums.txt 다운로드 실패 — 검증을 건너뜁니다."
    }

    Expand-Archive -Path (Join-Path $tmpDir "multica.zip") -DestinationPath $tmpDir -Force

    $binDir = Join-Path $env:USERPROFILE ".multica-kr\bin"
    if (-not (Test-Path $binDir)) {
        New-Item -ItemType Directory -Path $binDir -Force | Out-Null
    }

    $exeSrc = Join-Path $tmpDir "multica.exe"
    if (-not (Test-Path $exeSrc)) {
        $exeSrc = Get-ChildItem -Path $tmpDir -Filter "multica.exe" -Recurse | Select-Object -First 1 -ExpandProperty FullName
    }
    if (-not $exeSrc -or -not (Test-Path $exeSrc)) {
        Remove-Item $tmpDir -Recurse -Force
        Write-Fail "다운로드한 아카이브에서 multica.exe 를 찾을 수 없습니다."
    }

    Copy-Item $exeSrc (Join-Path $binDir "multica.exe") -Force
    Remove-Item $tmpDir -Recurse -Force

    Add-ToUserPath $binDir
    Write-Ok "Multica CLI가 $binDir\multica.exe 에 설치되었습니다"
}

function Add-ToUserPath {
    param([string]$Dir)
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($currentPath -and $currentPath.Split(";") -contains $Dir) {
        return
    }
    $newPath = if ($currentPath) { "$currentPath;$Dir" } else { $Dir }
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    # Also update current session
    if ($env:Path -notlike "*$Dir*") {
        $env:Path = "$Dir;$env:Path"
    }
    Write-Info "$Dir 을(를) 사용자 PATH에 추가했습니다 (다른 세션에 반영하려면 터미널을 재시작하세요)."
}

function Install-Cli {
    if (Test-CommandExists "multica") {
        $currentVer = (multica version 2>$null) -replace '.*?(v[\d.]+).*','$1'
        $latestVer = Get-LatestVersion

        $currentCmp = $currentVer -replace '^v',''
        $latestCmp = if ($latestVer) { $latestVer -replace '^v','' } else { $null }

        $isUpToDate = -not $latestCmp
        if (-not $isUpToDate) {
            try {
                $isUpToDate = [System.Version]$currentCmp -ge [System.Version]$latestCmp
            } catch {
                $isUpToDate = $currentCmp -eq $latestCmp
            }
        }

        if ($isUpToDate) {
            Write-Ok "Multica CLI가 최신 상태입니다 ($currentVer)"
            return
        }

        Write-Info "설치된 Multica CLI $currentVer, 최신 버전 $latestVer - 업그레이드 중..."
        Install-CliBinary

        $newVer = (multica version 2>$null) -replace '.*?(v[\d.]+).*','$1'
        Write-Ok "Multica CLI 업그레이드 완료 ($currentVer -> $newVer)"
        return
    }

    Install-CliBinary

    if (-not (Test-CommandExists "multica")) {
        Write-Fail "CLI는 설치되었으나 'multica' 명령을 PATH에서 찾을 수 없습니다. 터미널을 재시작하고 다시 시도하세요."
    }
}

# ---------------------------------------------------------------------------
# Docker check
# ---------------------------------------------------------------------------
function Test-Docker {
    if (-not (Test-CommandExists "docker")) {
        Write-Fail @"
Docker가 설치되어 있지 않습니다. Multica 셀프호스팅에는 Docker 와 Docker Compose 가 필요합니다.

Windows용 Docker Desktop 설치:
  https://docs.docker.com/desktop/install/windows-install/

Docker 설치 후 이 스크립트를 `$env:MULTICA_MODE="local"` 로 다시 실행하세요.
"@
    }

    try {
        docker info 2>$null | Out-Null
    } catch {
        Write-Fail "Docker는 설치되어 있지만 실행 중이 아닙니다. Docker Desktop 을 시작한 뒤 다시 실행하세요."
    }

    Write-Ok "Docker 사용 가능"
}

# ---------------------------------------------------------------------------
# Server setup (self-host / local)
# ---------------------------------------------------------------------------
function Install-Server {
    Write-Info "Multica 서버를 설정합니다..."

    if (Test-Path (Join-Path $InstallDir ".git")) {
        Write-Info "$InstallDir 의 기존 설치를 업데이트합니다..."
        Write-Warn "$InstallDir 의 로컬 변경사항은 덮어쓰여집니다."
        Push-Location $InstallDir
        git fetch origin main --depth 1 2>$null
        git reset --hard origin/main 2>$null
        Pop-Location
    } else {
        Write-Info "Multica 저장소를 복제합니다..."
        if (-not (Test-CommandExists "git")) {
            Write-Fail "Git이 설치되어 있지 않습니다. Git을 설치한 뒤 다시 실행하세요."
        }
        if (Test-Path $InstallDir) {
            Write-Warn "불완전한 설치 디렉터리를 제거합니다: $InstallDir..."
            Remove-Item $InstallDir -Recurse -Force
        }
        $parentDir = Split-Path $InstallDir -Parent
        if (-not (Test-Path $parentDir)) {
            New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
        }
        git clone --depth 1 $RepoUrl $InstallDir
    }

    Write-Ok "저장소 준비 완료: $InstallDir"

    Push-Location $InstallDir

    if (-not (Test-Path ".env")) {
        Write-Info "무작위 JWT_SECRET 과 함께 .env 를 생성합니다..."
        Copy-Item ".env.example" ".env"
        $jwt = -join ((1..32) | ForEach-Object { "{0:x2}" -f (Get-Random -Maximum 256) })
        (Get-Content ".env") -replace '^JWT_SECRET=.*', "JWT_SECRET=$jwt" | Set-Content ".env"
        Write-Ok ".env 생성 완료 (무작위 JWT_SECRET 적용)"
    } else {
        Write-Ok "기존 .env 를 사용합니다"
    }

    Write-Info "Multica 서비스를 시작합니다 (최초 실행 시 수 분 소요될 수 있습니다)..."
    docker compose -f docker-compose.selfhost.yml up -d --build

    Write-Info "백엔드가 준비될 때까지 기다리는 중..."
    $ready = $false
    for ($i = 1; $i -le 45; $i++) {
        try {
            $null = Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing -TimeoutSec 2
            $ready = $true
            break
        } catch {
            Start-Sleep -Seconds 2
        }
    }

    if ($ready) {
        Write-Ok "Multica 서버가 실행 중입니다"
    } else {
        Write-Warn "서버가 아직 시작 중입니다. 다음 명령으로 로그를 확인할 수 있습니다:"
        Write-Host "  cd $InstallDir; docker compose -f docker-compose.selfhost.yml logs"
    }

    Pop-Location
}


# ---------------------------------------------------------------------------
# Main: 기본 모드 (클라우드)
# ---------------------------------------------------------------------------
function Start-DefaultInstall {
    Write-Host ""
    Write-Host "  Multica - 설치 프로그램 (한국어 배포판)" -ForegroundColor White
    Write-Host ""

    Install-Cli

    Write-Host ""
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host "  [OK] Multica CLI 준비 완료!" -ForegroundColor Green
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  다음 단계: 환경을 구성하세요"
    Write-Host ""
    Write-Host "     multica setup               " -NoNewline; Write-Host "# Multica Cloud (multica.ai) 에 연결" -ForegroundColor DarkGray
    Write-Host "     multica setup self-host      " -NoNewline; Write-Host "# 셀프호스트 서버에 연결" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  셀프호스팅이 필요하신가요? 먼저 서버를 설치하세요:"
    Write-Host '     $env:MULTICA_MODE="with-server"; irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex'
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Main: 로컬 모드 (셀프호스트)
# ---------------------------------------------------------------------------
function Start-LocalInstall {
    Write-Host ""
    Write-Host "  Multica - 셀프호스트 설치 프로그램 (한국어 배포판)" -ForegroundColor White
    Write-Host "  서버 인프라 구성 + CLI 설치"
    Write-Host ""

    Test-Docker
    Install-Server
    Install-Cli

    Write-Host ""
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host "  [OK] Multica 서버가 실행 중이며 CLI 준비 완료!" -ForegroundColor Green
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  프론트엔드:  http://localhost:3000"
    Write-Host "  백엔드:     http://localhost:8080"
    Write-Host "  서버 경로:   $InstallDir"
    Write-Host ""
    Write-Host "  다음 단계: CLI를 서버에 연결하도록 구성"
    Write-Host ""
    Write-Host "     multica setup self-host  " -NoNewline; Write-Host "# 구성 + 인증 + 데몬 시작" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "  기본 인증 코드: 888888"
    Write-Host ""
    Write-Host "  모든 서비스를 중지하려면:"
    Write-Host '     $env:MULTICA_MODE="stop"; irm https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.ps1 | iex'
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Stop: shut down a self-hosted installation
# ---------------------------------------------------------------------------
function Start-Stop {
    Write-Host ""
    Write-Info "Multica 서비스를 중지합니다..."

    if (Test-Path $InstallDir) {
        Push-Location $InstallDir
        if (Test-Path "docker-compose.selfhost.yml") {
            docker compose -f docker-compose.selfhost.yml down
            Write-Ok "Docker 서비스 중지 완료"
        } else {
            Write-Warn "$InstallDir 에 docker-compose.selfhost.yml 파일이 없습니다"
        }
        Pop-Location
    } else {
        Write-Warn "$InstallDir 에 Multica 설치본을 찾을 수 없습니다"
    }

    if (Test-CommandExists "multica") {
        try {
            multica daemon stop 2>$null
            Write-Ok "데몬 중지 완료"
        } catch {}
    }

    Write-Host ""
}

# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------
$mode = if ($env:MULTICA_MODE) { $env:MULTICA_MODE.ToLower() } else { "default" }

switch ($mode) {
    "with-server" { Start-LocalInstall }
    "local"       { Start-LocalInstall }  # backwards compat alias
    "stop"        { Start-Stop }
    default       { Start-DefaultInstall }
}
