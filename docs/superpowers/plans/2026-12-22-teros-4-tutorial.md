# Teros 4: tutorial, next step and automatic footprints

**Spec:** docs/superpowers/specs/2026-12-21-teros-design.md, "Tutorial and automatic footprints".

1. `PlayState.seen()` and the tap rule for automatic footprints; `BoardView.auto_ruled` drawn fainter. Tests first.
2. `PlayState.hint(costs)`; `PlayPage` "Próximo paso" on trail boards 1–8. Tests first.
3. `src/tutorial/lesson.gd` (pure: the scripted steps, then the solver's) and `TutorialPage`; `GameStore` tutorial flag; first launch and Settings open it. Tests first: the lesson solves its board, every scripted step is true on the board, taps outside the step do nothing.
4. Screenshots and the clip still work; `tools/check.sh`.
