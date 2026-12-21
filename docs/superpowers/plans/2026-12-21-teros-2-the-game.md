# Teros 2: the playable game

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans, task by task.

**Goal:** the whole game is playable from first launch to the end of the trail and day after day, with stand-in art for the birds and no sound yet.

**Architecture:** `src/play/` holds the pure rules (`PlayState`), hints and the store. `src/screen/` has one `App` control that owns the store, the sheets and the back button, and shows one page at a time (`HomePage`, `PlayPage`, `CalendarPage`). Pages emit signals; only `App` writes to the store.

**Spec:** docs/superpowers/specs/2026-12-21-teros-design.md

## Global Constraints

As in plan 1, plus: every text in Spanish (voseo) and English through `src/i18n/strings.csv`; buttons at least 48 dp (96 units) tall; layouts hold at 720×1280, 1080×2400, 960×1280 and 2276×1280; no donation wording in the Play build.

## Review Focus

- A fast drag that skips cells still marks every cell it crossed (Task 2).
- A board opened before midnight and solved after counts for its day; reopened later, it doesn't (Task 3).
- A save with nonsense in it (wrong sizes, cells off the board) opens an empty board (Task 1).
- A hint when a solution cell is ruled out points to that first (Task 1).
- Back during the win sheet, a hint or the calendar always lands somewhere sensible (Task 3).

### Task 1: Rules, hints and the store

`src/play/play_state.gd`: `PlayState.start(b: Board)`, `tap(cell)`, `stroke_begin(cell)`, `stroke_to(cell)`, `undo() -> bool`, `restart()`, `clashes() -> PackedInt32Array`, `is_solved() -> bool`, `hint() -> Hint`, `apply(h: Hint)`, `to_dict()`, `from_dict(b, d)`, `hints_used: bool`.
`src/play/hint.gd`: `kind` (`place`, `rule_out`, `mistake`), `cells`, `because`, `text_key`.
`src/play/game_store.gd`: trail flags, daily flags, progress per board id, `streak(today)`, `first_day`, settings.

- [x] Tests in `tests/play/`, then the code.

### Task 2: The board takes input

`BoardView` signals `tapped(cell)`, `stroke_began(cell)`, `stroke_moved(cell)`; the hint's spotlight; the keyboard cursor; the clash shake.

- [x] Tests in `tests/board/test_board_input.gd`, then the code.

### Task 3: App and pages

- [x] Tests in `tests/screen/` (first launch, lessons, playing to a win, trail unlock, daily, streak, calendar, hint, back, language, layouts, Play build), then the code; screenshots at the four sizes, looked at.
