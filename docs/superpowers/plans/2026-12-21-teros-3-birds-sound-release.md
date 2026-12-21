# Teros 3: the birds, sound and the release candidate

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans, task by task.

**Goal:** everything that is left before publishing. Juan (2026-12-21) asked for the drawings and everything else before he checks, so art checkpoint 2 happens on the finished game.

**Spec:** docs/superpowers/specs/2026-12-21-teros-design.md. Constraints as in plans 1 and 2.

### Task 1: The birds in the game

`tools/art/birds.mjs` → `src/birds/art/`; `Birds.texture(id, simple)`; `BoardView.scream(cells)`, `BoardView.hatch()`, `finish_hatching()`, signals `chirped(index)` and `hatched`; chicks and flowers on the trail and in the calendar; the tero on Home and in the win sheet with one of four checked facts.

- [x] Tests (the scream only on a visible clash, the hatching ends within 2.5 s and can be skipped, the win waits for it), then the code.

### Task 2: Sound

`tools/sound/build.mjs` → `src/sound/`; music and effects switches, a mute button on every page.

- [x] Tests (`tests/tools/test_sound.sh`, `tests/screen/test_sounds.gd`), then the code.

### Task 3: Brand, store and builds

Icon set, feature graphics, cover, screenshots, clip, listings, privacy policy, itch.io page text, release checklist, web build and unsigned AAB.

- [x] `tools/store.sh`, `tools/clip.sh`, `tools/export.sh web`, `tools/export.sh aab` run clean; every image looked at.
