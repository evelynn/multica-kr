<div align="center">

# Multica — Korean Distribution

This repository (`evelynn/multica-kr`) is a Korean-localized fork of
[`multica-ai/multica`](https://github.com/multica-ai/multica). All documentation,
install scripts, and the web/desktop UI default to Korean, and the shipped
timezone/locale defaults target `Asia/Seoul` and `ko_KR.UTF-8`.

**[한국어 README](README.md)**

</div>

## Quick Links (English)

- **Install (macOS/Linux)**: `brew install evelynn/tap/multica-kr`
- **Install (shell script)**: `curl -fsSL https://raw.githubusercontent.com/evelynn/multica-kr/main/scripts/install.sh | bash`
- **Self-host**: see [SELF_HOSTING.md](SELF_HOSTING.md)
- **CLI reference**: see [CLI_AND_DAEMON.md](CLI_AND_DAEMON.md)
- **Upstream project** (English documentation and issue tracker): https://github.com/multica-ai/multica

## Switching the UI language

The UI defaults to Korean. Open **Settings → Language** to switch to English;
the choice is persisted in a `multica_locale` cookie and in localStorage.

AI agent responses follow the UI locale by default (`match`), but can be pinned
to Korean or English independently under the same Settings tab.

## Why a separate fork?

- Korean-first documentation, install scripts, and onboarding.
- Korean UI set as the default locale on first install.
- Timezone (`Asia/Seoul`) and locale (`ko_KR.UTF-8`) defaults in `.env.example`
  and `docker-compose.selfhost.yml` so self-hosted deployments work out of the
  box for Korean users.
- Release artifacts (`multica-kr` Homebrew formula, Windows installer, Electron
  app bundle) published from this fork.

For non-Korean use, upstream `multica-ai/multica` is the canonical source.
