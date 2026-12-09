#!/usr/bin/env bash
# Stickman 1-click setup — macOS / Linux
#
# Installs what the Stickman Video Director skill needs, then installs the skill:
#   1. Node.js (LTS) and Git — installs whichever is missing
#   2. Claude Code CLI — installs it if missing (official npm package)
#   3. The skill: directing-stickman-videos (kaomei/stickman-video-director, MIT)
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.sh | bash
#
# Safe by design: fails fast, echoes every major step, never deletes anything,
# and only uses sudo after asking you first. You need a laptop and a Claude
# Code Pro plan (or higher) — the skill does not run on a phone or on
# claude.ai in the browser.
set -euo pipefail

SKILL_REPO="kaomei/stickman-video-director"
SKILL_NAME="directing-stickman-videos"

# The skill's own guide warns the clone can time out otherwise.
export SKILLS_CLONE_TIMEOUT_MS="1200000"

say()  { printf '\n==> %s\n' "$*"; }
die()  { printf '\nERROR: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Ask before any sudo use. Returns 0 only on an explicit yes.
# Reads from /dev/tty (not stdin) so the prompt still works when this
# script is piped in via `curl ... | bash`.
ask_sudo() {
  printf 'This step needs sudo (%s).\n' "$1"
  printf 'Allow it? [y/N] '
  if [ -e /dev/tty ]; then read -r answer < /dev/tty; else read -r answer; fi
  case "$answer" in
    y|Y|yes|YES) return 0 ;;
    *) die "Stopped. Install it manually, then run this script again." ;;
  esac
}

OS="$(uname -s)"
case "$OS" in
  Darwin) PLATFORM="macOS" ;;
  Linux)  PLATFORM="Linux" ;;
  *)      die "Unsupported OS: $OS. This script supports macOS and Linux." ;;
esac
say "Stickman setup on $PLATFORM"

# --- 1. Node.js (LTS) -------------------------------------------------------
if have node; then
  say "Node.js already installed: $(node --version)"
else
  say "Node.js not found — installing it."
  if [ "$PLATFORM" = "macOS" ]; then
    have brew || die "Homebrew is not installed. Install it from https://brew.sh, then run: brew install node"
    brew install node
  elif have apt-get; then
    ask_sudo "apt-get install nodejs npm"
    sudo apt-get update && sudo apt-get install -y nodejs npm
  elif have dnf; then
    ask_sudo "dnf install nodejs npm"
    sudo dnf install -y nodejs npm
  else
    die "No supported package manager found. Install Node.js LTS manually from https://nodejs.org, then run this script again."
  fi
  have node || die "Node.js install did not complete. Install Node.js LTS from https://nodejs.org and try again."
  say "Node.js installed: $(node --version)"
fi

# --- 2. Git -----------------------------------------------------------------
if have git; then
  say "Git already installed: $(git --version)"
else
  say "Git not found — installing it."
  if [ "$PLATFORM" = "macOS" ]; then
    have brew || die "Homebrew is not installed. Install it from https://brew.sh, then run: brew install git"
    brew install git
  elif have apt-get; then
    ask_sudo "apt-get install git"
    sudo apt-get install -y git
  elif have dnf; then
    ask_sudo "dnf install git"
    sudo dnf install -y git
  else
    die "No supported package manager found. Install Git manually from https://git-scm.com, then run this script again."
  fi
  have git || die "Git install did not complete. Install Git from https://git-scm.com and try again."
  say "Git installed: $(git --version)"
fi

# --- 3. Claude Code CLI ------------------------------------------------------
if have claude; then
  say "Claude Code already installed: $(claude --version 2>/dev/null || echo ok)"
else
  say "Claude Code not found — installing the official npm package."
  if ! npm install -g @anthropic-ai/claude-code; then
    die "Could not install Claude Code. Install it manually (https://code.claude.com/docs/en/setup.md), then run this script again."
  fi
  have claude || die "Claude Code install did not complete. See https://code.claude.com/docs/en/setup.md"
  say "Claude Code installed."
fi

# --- 4. The Stickman Video Director skill ------------------------------------
# First try the upstream install. The upstream repo is ~590 MB and its clone
# is slow or can stall entirely on a slow connection — if it fails, fall back
# to the Stickman marketplace plugin, which ships the same skill as a small
# download instead of a full repo clone.
say "Installing the Stickman Video Director skill ($SKILL_NAME)."
if npx skills add "$SKILL_REPO" --skill "$SKILL_NAME"; then
  say "Skill installed from upstream."
else
  say "Direct install failed (the upstream repo is large and slow to clone)."
  say "Falling back to the Stickman marketplace plugin — same skill, small download."
  CLAUDE_BIN="$(command -v claude || true)"
  if [ -z "$CLAUDE_BIN" ] && [ -x "$HOME/.npm-global/bin/claude" ]; then
    CLAUDE_BIN="$HOME/.npm-global/bin/claude"
  fi
  [ -n "$CLAUDE_BIN" ] || die "Claude Code CLI not found on PATH. Reopen your terminal and run this script again — or install the plugin yourself: claude plugin marketplace add kaprafoods-sketch/stickman-marketplace && claude plugin install stickman-video-director@stickman-marketplace"
  "$CLAUDE_BIN" plugin marketplace add kaprafoods-sketch/stickman-marketplace
  "$CLAUDE_BIN" plugin install stickman-video-director@stickman-marketplace
  say "Skill installed via the marketplace plugin."
fi

# --- 5. Verify ---------------------------------------------------------------
# The skill lands in one of two places: ~/.claude/skills (direct upstream
# install) or the plugin cache (marketplace fallback). Accept either.
SKILL_FILE="$HOME/.claude/skills/$SKILL_NAME/SKILL.md"
PLUGIN_SKILL=""
PLUGIN_CACHE="$HOME/.claude/plugins/cache/stickman-marketplace"
if [ -d "$PLUGIN_CACHE" ]; then
  PLUGIN_SKILL="$(find "$PLUGIN_CACHE" -name SKILL.md -path "*$SKILL_NAME*" 2>/dev/null | head -n 1)"
fi
if [ -f "$SKILL_FILE" ]; then
  say "Verified: skill installed at $SKILL_FILE"
elif [ -n "$PLUGIN_SKILL" ] && [ -f "$PLUGIN_SKILL" ]; then
  say "Verified: skill installed via the marketplace plugin at $PLUGIN_SKILL"
else
  printf '\nWARNING: could not find the installed skill.\n'
  printf 'Check where the skill landed with: ls ~/.claude/skills\n'
  printf 'If it is missing, try the marketplace route yourself:\n'
  printf '  claude plugin marketplace add kaprafoods-sketch/stickman-marketplace\n'
  printf '  claude plugin install stickman-video-director@stickman-marketplace\n'
  exit 1
fi

# --- Done --------------------------------------------------------------------
printf '\nDone. Next steps:\n'
printf '  1. Open Claude Code (sign in with your Pro plan if asked).\n'
printf '  2. Try the Engine B 30-second Shorts test: ask Claude to make a\n'
printf '     30-second stickman Short from one idea, style B1 Minimal Line Art.\n'
printf '  3. When the preview looks right, approve it and go long.\n'
