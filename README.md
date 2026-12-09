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

- `plugins/stickman-video-director/` — the plugin, including the
  `directing-stickman-videos` skill.
- `install/` — the Stickman 1-click setup scripts:
  - `install.sh` — macOS / Linux: `curl -fsSL https://nirmaanco.in/stickman/install.sh | bash`
  - `install.ps1` — Windows PowerShell: `irm https://nirmaanco.in/stickman/install.ps1 | iex`

  They check for Node.js (LTS), Git and Claude Code, install whichever is
  missing (asking before any `sudo` on Linux), then install the skill and
  verify it landed. Raw fallback URLs (work right now, no hosting needed):
  - https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.sh
  - https://raw.githubusercontent.com/kaprafoods-sketch/stickman-marketplace/main/install/install.ps1


## Requirements

Laptop with Claude Code (Pro plan or higher), Node.js LTS, Git. The skill
does not run on a phone or on claude.ai in the browser.
