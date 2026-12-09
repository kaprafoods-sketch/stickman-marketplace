# stickman-marketplace

A Claude Code plugin marketplace for **Stickman** — turn an idea, article or
link into a faceless stickman video.

## Install in Claude Code

```text
/plugin marketplace add kaprafoods-sketch/stickman-marketplace
/plugin install stickman-video-director@stickman-marketplace
```

Then ask Claude Code to make a stickman video. Start with the Engine B
30-second Shorts test before going long.

## What's in this repo

- `plugins/stickman-video-director/` — the plugin. Its skill is the upstream
  **Stickman Video Director** skill (see the attribution note in
  `plugins/stickman-video-director/skills/directing-stickman-videos/ATTRIBUTION.md`).
- `install/` — the Stickman 1-click setup scripts:
  - `install.sh` — macOS / Linux: `curl -fsSL https://nirmaanco.in/stickman/install.sh | bash`
  - `install.ps1` — Windows PowerShell: `irm https://nirmaanco.in/stickman/install.ps1 | iex`

  They check for Node.js (LTS), Git and Claude Code, install whichever is
  missing (asking before any `sudo` on Linux), then install the skill and
  verify it landed. Raw fallback URLs (work right now, no hosting needed):
  - https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.sh
  - https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.ps1

## Credit — the skill is not ours

The Stickman Video Director skill is open-source work by **Gourishankar /
Actionary AI** (MIT licence): https://github.com/kaomei/stickman-video-director.
This repo only packages it as a Claude Code plugin and ships the installer
scripts. The upstream skill's own `npx skills add` command remains the
supported way to get the full skill (including its reference assets).

## Requirements

Laptop with Claude Code (Pro plan or higher), Node.js LTS, Git. The skill
does not run on a phone or on claude.ai in the browser.
