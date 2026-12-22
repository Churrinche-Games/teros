# Teros

A small, free, open-source, Argentine-themed game by Churrinche Games, made with Godot for Android (Google Play) and the web (itch.io).

**Start here:** read [docs/superpowers/specs/2026-12-21-teros-design.md](docs/superpowers/specs/2026-12-21-teros-design.md), the game's design. The portfolio's design (brand, art direction, release process) is in the kit: `~/src/game-kit/docs/superpowers/specs/2026-11-21-portfolio-design.md`.

## Repo

- Local git only, no remote. Pushing anywhere happens only when Juan says so. The future home is `github.com/churrinche-games/teros` (public).
- Created from Churrinche kit `v0.8.1`. The kit is vendored: `addons/churrinche_kit`, `addons/gut` and the skills listed in `.claude/skills/.kit-skills` are **never edited here**. Fix things in `~/src/game-kit`, tag a kit release, then run `~/src/game-kit/tools/sync-kit.sh <tag> .` here and commit.
- Android package: `com.churrinche.teros`. It is permanent once the game is on Google Play.

## Environment

- Godot 4.7.2 at `/Applications/Godot.app/Contents/MacOS/Godot` (scripts read `$GODOT`).
- gdtoolkit (`gdlint`, `gdformat`), JDK 17 and the Android SDK are installed (see the kit's CLAUDE.md).

## Commands

```sh
tools/check.sh   # everything: import, GUT tests, shell tests, lint, format. Must pass before work is done.
node tools/art/build.mjs   # rebuild the board's art into src/board/art
$GODOT --headless --path . -s tools/boards/build_boards.gd   # rebuild the shipped boards
~/src/payada-sound-engine/bin/payada.mjs listen   # hear, balance and approve the sounds (Node 26)
~/src/payada-sound-engine/bin/payada.mjs build    # rebuild the sounds into src/sound
tools/store.sh   # store graphics and screenshots into build/store, then checks them (opens a window)
tools/clip.sh    # the gameplay clip, both languages, into build/store (opens a window; run it after store.sh)
tools/export.sh web|aab|aab-release   # builds into build/; releases go through the kit's publish tool (release-game skill)
```

GUT exits 0 when a test script fails to parse, so use `tools/check.sh`, not bare GUT, to call something done.

## Architecture

```
project.godot          portrait 720x1280, mobile renderer; main scene src/screen/app.tscn
src/engine/            pure logic: board.gd, solver.gd (one solution?), logic.gd (explained steps: grades
                       and hints), generator.gd, rng.gd (Mulberry32)
src/boards/            boards.json (generated, committed; published boards never change) and
                       board_library.gd (trail, daily boards, day numbers)
src/board/             board_view.gd (draws a board), grounds.gd (each territory's ground), art/ (generated)
src/play/              the rules: play_state.gd (taps, strokes, undo, clashes, hints), hint.gd,
                       game_store.gd (solved boards, days, streak, half-done boards, settings)
src/screen/            app.gd (the only one that writes the store: pages, sheets, Back) and its pages:
                       home_page.gd + trail_view.gd, play_page.gd, calendar_page.gd + month_view.gd
src/i18n/strings.csv   the game's text, es and en; KIT_* strings come from the kit
tools/shots/           screenshots.gd: every screen, any size and language
src/birds/             birds.gd and art/ (generated): the tero, its chick, the mburucuyá
sound/                 the sound recipes, volumes and credits, for Payada Sound Engine (`~/src/payada-sound-engine`)
src/sound/             effects (WAV) and music (OGG), generated from sound/
src/brand/             icons, feature graphic, the mute button's speakers (generated: tools/art/brand.mjs)
tools/clip/            the gameplay clip's script (clip_plan.gd, tested) and its runner
docs/store/, docs/privacy-policy.md, docs/release-checklist.md   listing texts, policy, the release steps
tools/boards/          build_boards.gd: rebuilds boards.json, the same on every run (about a minute)
tools/art/             grounds.mjs, marks.mjs, birds.mjs, trace.mjs (outlines from photo points), build.mjs (SVGs), brand.mjs, render_store.gd; board_sheet.gd (review sheet PNG)
tests/                 GUT tests mirroring src/
addons/churrinche_kit/ the kit (vendored, see Repo)
addons/gut/            GUT (vendored with the kit)
export_presets.cfg     Android (Gradle AAB for Play) and Web; tests, GUT, docs, tools and build are excluded
docs/superpowers/      specs/ and plans/
```

## Conventions

- Code, comments, commit messages and docs in English. Interface text in rioplatense Spanish (voseo) and English.
- **TDD is the rule:** write a failing test first, watch it fail, then write the minimal code to pass.
- Feature folders in `src/`; tests in `tests/` mirroring them. Pure logic in plain `RefCounted` scripts, out of nodes and scenes.
- Static typing in GDScript everywhere.
- Art and sound are generated: change the scripts and rebuild, never edit the outputs; the shell tests fail when they disagree.
- The scream answers only to visible rules, never to the solution; keep it that way.
- Art is made with the kit's art engine: before making or changing a drawing, read `~/src/game-kit/.claude/skills/game-art/SKILL.md`. The adult teros are traced from CC0 photos (reference `~/src/game-kit/tools/art/traced-study.html`); the chick and the flower keep the rounder earlier look, on purpose (design doc, Art).
- Pin new dependencies to existing major versions; don't add a dependency when a few lines will do.
- Keystores and passwords never enter the repo.
- Never add co-author or AI attribution to commits or PRs.
- Commit to `main`; push only when asked.
