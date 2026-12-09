# directing-stickman-videos — attribution

This skill is the **Stickman Video Director** skill by **Gourishankar /
Actionary AI**, released under the **MIT licence**.

- Upstream repo: https://github.com/kaomei/stickman-video-director
- Upstream skill folder: `skills/directing-stickman-videos/`
- Licence: MIT (see the `LICENSE` file in the upstream repo)

This marketplace plugin is a wrapper/packaging of that upstream work — the
skill itself is not ours. No upstream content has been modified.

## Status: skill vendored

`SKILL.md` and the upstream `LICENSE` (MIT) are vendored in this folder,
copied verbatim from https://github.com/kaomei/stickman-video-director
(`skills/directing-stickman-videos/SKILL.md`, upstream `main`) on 2026-12-09
with the author's go-ahead. No upstream content has been modified.

Only the skill file and licence are vendored — the upstream skill folder is
about 590 MB (mostly video/audio reference assets), so `references/`,
`scripts/` and `assets/` are not included here. Style reference links inside
`SKILL.md` resolve against the upstream repo, not this plugin.

To get the full skill with all references instead, install it directly:

```sh
npx skills add kaomei/stickman-video-director --skill directing-stickman-videos
```

(Set `SKILLS_CLONE_TIMEOUT_MS=1200000` first if the clone times out:
PowerShell — `$env:SKILLS_CLONE_TIMEOUT_MS = "1200000"`.)
