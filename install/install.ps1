# Stickman 1-click setup — Windows (PowerShell)
#
# Installs what the Stickman Video Director skill needs, then installs the skill:
#   1. Node.js (LTS) and Git — installs whichever is missing (via winget)
#   2. Claude Code CLI — installs it if missing (official npm package)
#   3. The skill: directing-stickman-videos (kaomei/stickman-video-director, MIT)
#
# Usage (PowerShell):
#   irm https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.ps1 | iex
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
# First try the upstream install. The upstream repo is ~590 MB and its clone
# is slow or can stall entirely on a slow connection — if it fails, fall back
# to the Stickman marketplace plugin, which ships the same skill as a small
# download instead of a full repo clone.
Say "Installing the Stickman Video Director skill ($SkillName)."
npx skills add $SkillRepo --skill $SkillName
if ($LASTEXITCODE -ne 0) {
    Say 'Direct install failed (the upstream repo is large and slow to clone).'
    Say 'Falling back to the Stickman marketplace plugin — same skill, small download.'
    if (-not (Have 'claude')) { Refresh-Path }
    if (-not (Have 'claude')) {
        Die 'Claude Code CLI not found. Reopen PowerShell and run this script again — or install the plugin yourself: claude plugin marketplace add kaprafoods-sketch/stickman-marketplace; claude plugin install stickman-video-director@stickman-marketplace'
    }
    claude plugin marketplace add kaprafoods-sketch/stickman-marketplace
    if ($LASTEXITCODE -ne 0) {
        Die 'Marketplace add failed. Check the error above.'
    }
    claude plugin install stickman-video-director@stickman-marketplace
    if ($LASTEXITCODE -ne 0) {
        Die 'Plugin install failed. Check the error above.'
    }
    Say 'Skill installed via the marketplace plugin.'
}
else {
    Say 'Skill installed from upstream.'
}

# --- 5. Verify ---------------------------------------------------------------
# The skill lands in one of two places: ~/.claude/skills (direct upstream
# install) or the plugin cache (marketplace fallback). Accept either.
$skillFile = "$env:USERPROFILE\.claude\skills\$SkillName\SKILL.md"
$pluginSkill = Get-ChildItem "$env:USERPROFILE\.claude\plugins\cache\stickman-marketplace" -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -like "*$SkillName*" } | Select-Object -First 1
if (Test-Path $skillFile) {
    Say "Verified: skill installed at $skillFile"
}
elseif ($pluginSkill) {
    Say "Verified: skill installed via the marketplace plugin at $($pluginSkill.FullName)"
}
else {
    Write-Host "`nWARNING: could not find the installed skill." -ForegroundColor Yellow
    Write-Host 'Check where the skill landed with: Get-ChildItem ~/.claude/skills'
    Write-Host 'If it is missing, try the marketplace route yourself:'
    Write-Host '  claude plugin marketplace add kaprafoods-sketch/stickman-marketplace'
    Write-Host '  claude plugin install stickman-video-director@stickman-marketplace'
    exit 1
}

# --- Done --------------------------------------------------------------------
Write-Host "`nDone. Next steps:"
Write-Host '  1. Open Claude Code (sign in with your Pro plan if asked).'
Write-Host '  2. Try the Engine B 30-second Shorts test: ask Claude to make a'
Write-Host '     30-second stickman Short from one idea, style B1 Minimal Line Art.'
Write-Host '  3. When the preview looks right, approve it and go long.'
