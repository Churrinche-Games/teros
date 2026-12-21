class_name LogicStep
extends RefCounted
## One step a person could take: why, and which cells get a nest or are ruled out.

## 1 one cell left, 2 confined to a line, 3 leaves something without room, 4 groups.
var technique: int
## True to place a nest in `cells`, false to rule them out.
var place: bool
var cells: PackedInt32Array
## The cells that explain the step.
var because: PackedInt32Array
## What the explanation is about: row, column or territory.
var unit: StringName
