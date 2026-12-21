# Teros 1: engine, boards and the board's look

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans, task by task. Steps use checkbox syntax.

**Goal:** every shipped board exists, proven fair, and Juan can judge the board's look at phone size.

**Architecture:** pure `RefCounted` engine in `src/engine/`. One logic solver grades boards at build time and gives hints in the game. A headless Godot tool writes `src/boards/boards.json`; `BoardLibrary` reads it. Grounds and nests are SVGs from Node scripts; `BoardView` draws a board.

**Tech Stack:** Godot 4.7 (GDScript, GUT), Node 26 for art, kit v0.8.1.

**Spec:** docs/superpowers/specs/2026-12-21-teros-design.md

**Later plans:** 2 the game (rules, saves, screens, daily); 3 characters, sound and the release candidate.

## Global Constraints

- Static typing; tests first; `tools/check.sh` passes at every commit; no AI attribution; no push.
- N nests: one per row, column and territory, none touching, diagonals included. One solution, no guessing.
- Trail: 8, 17, 25, 30, 25, 15 boards of 5×5 to 10×10. Daily: 728 boards from Monday 2027-01-04; Mon 6, Tue–Wed 7, Thu–Fri 8, Sat–Sun 9; Sunday hard.
- Grades: easy = techniques 1–2, medium = 3, hard = 4.
- Paper `#f1e6d6`; engraving style; outline first, pattern second, tone third.

## Review Focus

- A date before 2027-01-04 gives a valid board of that weekday's size (Task 4).
- A hint asked with a nest already placed must respect it, marks or no marks (Task 2).
- A hint asked with nothing ruled out must never rule out a solution cell (Task 2).
- Two boards that are rotations or mirrors count as repeated (Task 3).
- Neighbouring territories never get the two most similar grounds (Task 5).

### Task 1: Board and solution counting

**Files:** Create `src/engine/rng.gd` (Bichoku's `Mulberry32`), `src/engine/board.gd`, `src/engine/solver.gd`; test `tests/engine/test_board.gd`, `tests/engine/test_solver.gd`.

**Produces:** `Board.create(n: int, territories: PackedInt32Array, solution: PackedInt32Array) -> Board` (`solution[row]` = column); `Board.parse(text: String, solution: PackedInt32Array) -> Board` (rows joined by `/`, letters are territories); `text() -> String`; `sees(a: int, b: int) -> bool`; `units() -> Array[PackedInt32Array]` (rows, columns, territories, N each); `territories_connected() -> bool`; `canonical() -> String`; `Solver.other_solution(b: Board) -> PackedInt32Array` (empty when the solution is unique).

- [x] Tests: `AABBC/BBBCC/DDDCC/DDDEC/DDEEE` with solution `[0,2,4,1,3]` is connected and unique; `AABBC/ABBCC/ADDCC/DDDEC/DDEEE` returns `[2,0,3,1,4]`; `sees` for row, column, territory, diagonal and not itself; `canonical` equal for a rotated, mirrored and relabelled copy.
- [x] Fail, implement (row by row backtracking), pass, commit.

### Task 2: Logic solver

**Files:** Create `src/engine/logic.gd`, `src/engine/logic_step.gd`; test `tests/engine/test_logic.gd`.

**Produces:** `LogicStep` with `technique: int`, `place: bool`, `cells: PackedInt32Array` (to place or rule out), `because: PackedInt32Array` (to light up), `unit: StringName` (`row`, `column`, `territory`); `Logic.next_step(b: Board, nests: PackedInt32Array, ruled_out: PackedByteArray) -> LogicStep` (null when stuck or done); `Logic.hardest(b: Board) -> int` (1–4, 0 when logic is not enough); `Logic.grade(technique: int) -> StringName`.

- [x] Tests: the easy board above gives a technique 2 or lower step first and solves; for 40 generated boards no step ever rules out a solution cell or places a wrong nest; a nest's row, column, territory and neighbours are never offered; done board gives null.
- [x] Fail, implement (techniques in order, smallest group first), pass, commit.

### Task 3: Generator

**Files:** Create `src/engine/generator.gd`; test `tests/engine/test_generator.gd`.

**Produces:** `Generator.generate(n: int, rng: Mulberry32) -> Board`.

- [x] Tests: sizes 5 to 10 give connected, unique boards with a valid solution; the same seed gives the same board; at most one one-cell territory.
- [x] Fail, implement (random placement, weighted growth, then repair: hand a cell of the other solution to a neighbouring territory until unique), pass, commit.

### Task 4: Shipped boards

**Files:** Create `tools/boards/build_boards.gd`, `src/boards/boards.json`, `src/boards/board_library.gd`; test `tests/boards/test_board_library.gd`.

**Produces:** `BoardLibrary.trail_count() -> int`, `trail(index: int) -> Board`, `trail_grade(index: int) -> StringName`, `daily(day: int) -> Board`, `daily_grade(day: int) -> StringName`, `static day_number(year: int, month: int, day: int) -> int` (0 = 2027-01-04).

- [x] Tests: counts and sizes per the constraints; every board connected, unique, solved by logic, grade as stored; no canonical form repeated; board 0 needs technique 1 only; no two hard boards in a row on the trail; Sundays hard; day −16 (2026-12-19) is a 9×9 and day 728 equals day 0.
- [x] Fail, write the tool, build, pass, commit.

### Task 5: Grounds, nest and board view

**Files:** Create `tools/art/grounds.mjs`, `tools/art/marks.mjs`, `tools/art/build.mjs`, `src/board/art/*.svg`, `src/board/grounds.gd`, `src/board/board_view.gd`, `tools/art/board_sheet.gd`; test `tests/board/test_grounds.gd`, `tests/board/test_board_view.gd`, `tests/tools/test_art.sh`.

**Produces:** `Grounds.assign(b: Board) -> PackedInt32Array` (a different ground per territory); `BoardView` with `board`, `nests`, `ruled_out`, `clashes`, `cell_at(local: Vector2) -> int`.

- [x] Tests: grounds distinct, neighbours never a pair listed in `Grounds.SIMILAR`; `cell_at` at corners and outside; rebuilt SVGs identical to the committed ones.
- [x] Fail, implement, pass; render 10×10 and 7×7 at 1080 px wide, plus greyscale; look at them and fix; commit.
- [x] **Stop: art checkpoint 1 with Juan.** Approved 2026-12-21.
