class_name Dates
extends RefCounted
## Dates and streaks as text, in the language of `on`.


## "lun 21 de diciembre", "Mon, December 21".
static func long(on: Object, day: int) -> String:
	return on.tr("DATE").format(_parts(on, day))


## "21 de diciembre", "December 21".
static func short(on: Object, day: int) -> String:
	return on.tr("DATE_SHORT").format(_parts(on, day))


## "Diciembre 2026".
static func month(on: Object, day: int) -> String:
	var name: String = _parts(on, day).month
	return "%s %d" % [name[0].to_upper() + name.substr(1), BoardLibrary.date_of(day).year]


static func streak(on: Object, days: int) -> String:
	if days == 0:
		return on.tr("STREAK_NONE")
	return on.tr("STREAK_ONE") if days == 1 else on.tr("STREAK_MANY") % days


static func _parts(on: Object, day: int) -> Dictionary:
	var date := BoardLibrary.date_of(day)
	return {
		"weekday": on.tr("WEEKDAYS").split("|")[date.weekday],
		"month": on.tr("MONTHS").split("|")[date.month - 1],
		"day": date.day,
	}
