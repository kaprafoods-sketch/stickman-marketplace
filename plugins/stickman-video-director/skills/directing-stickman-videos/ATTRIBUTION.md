# directing-stickman-videos — attribution

This skill is the **Stickman Video Director** skill by **Gourishankar /
Actionary AI**, released under the **MIT licence**.

- Upstream repo: https://github.com/kaomei/stickman-video-director
- Upstream skill folder: `skills/directing-stickman-videos/`
- Licence: MIT (see the `LICENSE` file in the upstream repo)

This marketplace plugin is a wrapper/packaging of that upstream work — the
skill itself is not ours. No upstream content has been modified.

## Status: skill file pending

`SKILL.md` is not vendored in this plugin yet. The upstream skill folder is
about 590 MB (mostly video/audio reference assets), so it cannot be copied
in wholesale, and the copy step is held pending a go-ahead after a safety
check on the upstream content.

Until `SKILL.md` lands here, install the full skill directly — this is the
same command the Stickman 1-click installer runs:

```sh
npx skills add kaomei/stickman-video-director --skill directing-stickman-videos
```

(Set `SKILLS_CLONE_TIMEOUT_MS=1200000` first if the clone times out:
PowerShell — `$env:SKILLS_CLONE_TIMEOUT_MS = "1200000"`.)
