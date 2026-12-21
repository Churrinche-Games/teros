class_name Hint
extends RefCounted
## What the hint button shows: a reason, the cells that explain it and the cells it acts on.

## place, rule_out or mistake (undo what the cell holds).
var kind: StringName
var cells: PackedInt32Array
var because: PackedInt32Array
var text_key: String


static func from_step(step: LogicStep) -> Hint:
	var h := Hint.new()
	h.kind = &"place" if step.place else &"rule_out"
	h.cells = step.cells
	h.because = step.because
	var why: String = ["ONLY", "FITS", "ROOM", "GROUP"][step.technique - 1]
	h.text_key = "HINT_%s_%s" % [why, String(step.unit).to_upper()]
	return h


static func mistake(cell: int, is_nest: bool) -> Hint:
	var h := Hint.new()
	h.kind = &"mistake"
	h.cells = PackedInt32Array([cell])
	h.text_key = "HINT_WRONG_NEST" if is_nest else "HINT_WRONG_MARK"
	return h
