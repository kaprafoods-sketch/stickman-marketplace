# Stickman 1-click setup — Windows (PowerShell)
#
# Installs what the Stickman Video Director skill needs, then installs the skill:
#   1. Node.js (LTS) and Git — installs whichever is missing (via winget)
#   2. Claude Code CLI — installs it if missing (official npm package)
#   3. The skill: directing-stickman-videos (kaomei/stickman-video-director, MIT)
#
# Usage (PowerShell):
#   irm https://nirmaanco.in/stickman/install.ps1 | iex
#
# Safe by design: stops on the first error, echoes every major step, never
# deletes anything, and never runs anything as admin by itself. You need a
# laptop and a Claude Code Pro plan (or higher) — the skill does not run on
# a phone or on claude.ai in the browser.

$ErrorActionPreference = 'Stop'

$SkillRepo = 'kaomei/stickman-video-director'
$SkillName = 'directing-stickman-videos'

# The skill's own guide warns the clone can time out otherwise.
$env:SKILLS_CLONE_TIMEOUT_MS = '1200000'

function Say  { param([string]$Message) Write-Host "`n==> $Message" }
function Die  { param([string]$Message) Write-Host "`nERROR: $Message" -ForegroundColor Red; exit 1 }
function Have { param([string]$Command) return [bool](Get-Command $Command -ErrorAction SilentlyContinue) }

# After a winget install, the new tool may not be on PATH yet in this session.
# Add the usual install folders so the checks below can see it.
function Refresh-Path {
    $candidates = @(
        "$env:ProgramFiles\nodejs",
        "$env:ProgramFiles\Git\bin",
        "$env:ProgramFiles\Git\cmd",
        "$env:LOCALAPPDATA\Programs\Git\bin",
        "$env:APPDATA\npm"
    )
    foreach ($dir in $candidates) {
        if ((Test-Path $dir) -and ($env:Path -notlike "*$dir*")) {
            $env:Path = "$env:Path;$dir"
        }
    }
}

Say 'Stickman setup on Windows'

# --- 1. Node.js (LTS) -------------------------------------------------------
if (Have 'node') {
    Say "Node.js already installed: $(node --version)"
}
else {
    Say 'Node.js not found — installing it with winget.'
    if (-not (Have 'winget')) {
        Die 'winget is not available. Install Node.js LTS manually from https://nodejs.org, then run this script again.'
    }
    winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
    Refresh-Path
    if (-not (Have 'node')) {
        Die 'Node.js install did not complete, or this terminal needs reopening. Close PowerShell, open a fresh one, and run this script again.'
    }
    Say "Node.js installed: $(node --version)"
}

# --- 2. Git -----------------------------------------------------------------
if (Have 'git') {
    Say "Git already installed: $(git --version)"
}
else {
    Say 'Git not found — installing it with winget.'
    if (-not (Have 'winget')) {
        Die 'winget is not available. Install Git manually from https://git-scm.com, then run this script again.'
    }
    winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
    Refresh-Path
    if (-not (Have 'git')) {
        Die 'Git install did not complete, or this terminal needs reopening. Close PowerShell, open a fresh one, and run this script again.'
    }
    Say "Git installed: $(git --version)"
}

# --- 3. Claude Code CLI ------------------------------------------------------
if (Have 'claude') {
    Say 'Claude Code already installed.'
}
else {
    Say 'Claude Code not found — installing the official npm package.'
    npm install -g @anthropic-ai/claude-code
    # Native commands do not throw on a non-zero exit, so check it directly.
    if ($LASTEXITCODE -ne 0) {
        Die 'Could not install Claude Code. Install it manually (https://code.claude.com/docs/en/setup.md), then run this script again.'
    }
    Refresh-Path
    if (-not (Have 'claude')) {
        Die 'Claude Code install did not complete. See https://code.claude.com/docs/en/setup.md'
    }
    Say 'Claude Code installed.'
}

# --- 4. The Stickman Video Director skill ------------------------------------
Say "Installing the Stickman Video Director skill ($SkillName)."
npx skills add $SkillRepo --skill $SkillName
if ($LASTEXITCODE -ne 0) {
    Die "The skill install failed (npx exit code $LASTEXITCODE). Check the error above, then run this yourself: npx skills add $SkillRepo --skill $SkillName"
}

# --- 5. Verify ---------------------------------------------------------------
$skillFile = "$env:USERPROFILE\.claude\skills\$SkillName\SKILL.md"
if (Test-Path $skillFile) {
    Say "Verified: skill installed at $skillFile"
}
else {
    Write-Host "`nWARNING: could not find $skillFile" -ForegroundColor Yellow
    Write-Host 'Check where the skill landed with: Get-ChildItem ~/.claude/skills'
    Write-Host 'If it is missing, run this yourself:'
    Write-Host "  npx skills add $SkillRepo --skill $SkillName"
    exit 1
}

# --- Done --------------------------------------------------------------------
Write-Host "`nDone. Next steps:"
Write-Host '  1. Open Claude Code (sign in with your Pro plan if asked).'
Write-Host '  2. Try the Engine B 30-second Shorts test: ask Claude to make a'
Write-Host '     30-second stickman Short from one idea, style B1 Minimal Line Art.'
Write-Host '  3. When the preview looks right, approve it and go long.'
