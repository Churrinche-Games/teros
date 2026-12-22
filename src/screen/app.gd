class_name App
extends Control
## The whole game: one page at a time (home, a board, the calendar), the sheets over it, the saves
## and the Android back button. Pages only show things and emit signals; the store changes here.

const PALETTE := {
	"paper": Color("#f1e6d6"),
	"line": Color("#4a3b2e"),
	"accent": Color("#b5532a"),
	"error": Color("#c0392b"),
}
const SLUG := "teros"
const MAX_COLUMN := 720.0
const PAD := 20.0
const MARGIN := 12.0
## The first boards' hints are free next steps.
const FREE_HINTS := 8
const FACTS := 4

## Tests replace these before the app enters the tree.
var store_path := "user://teros.json"
var store_override: StringName = &""
var today_source: Callable = BoardLibrary.today
var quit_handler: Callable
## Tests and screenshots skip the hatching.
var instant_win := false

var sound: KitSound

var _library := BoardLibrary.new()
var _store: GameStore
var _language: String
var _page: Page
## Builds the current page again (another language, a new day).
var _build_page: Callable
var _sheet: KitSheet
## Where Back leads from a board: the calendar it was picked in, or home.
var _leave_board: Callable


func _ready() -> void:
	theme = KitTheme.make(PALETTE)
	if not quit_handler.is_valid():
		quit_handler = get_tree().quit
	var paper := ColorRect.new()
	paper.color = PALETTE.paper
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(paper)
	_store = GameStore.new(store_path)
	_language = KitLanguage.apply(_store.settings().language)
	_store.first_day(today())
	sound = KitSound.new()
	add_child(sound)
	for effect in effects():
		sound.add_effect(effect, load("res://src/sound/%s.wav" % effect))
	sound.set_music(load("res://src/sound/milonga.ogg"))
	_apply_sound()
	if not _store.tutorial_done():
		show_tutorial()
	elif _store.next_board() == 0:
		open_trail(0)
	else:
		show_home()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			_layout()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			# Home shows today's board, and today may have changed.
			if _page is HomePage and _sheet == null:
				show_home()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_on_back()


static func effects() -> Array[StringName]:
	var out: Array[StringName] = [&"nest", &"undo", &"hint", &"win"]
	for i in range(1, PlayPage.STEP_TAKES + 1):
		out.append(StringName("mark_%d" % i))
	for i in range(1, 4):
		out.append(StringName("scream_%d" % i))
	for i in range(1, 11):
		out.append(StringName("chirp_%d" % i))
	return out


func _apply_sound() -> void:
	var s := _store.settings()
	sound.music_on = s.music and not s.muted
	sound.effects_on = s.effects and not s.muted
	if _page:
		_page.show_muted(s.muted)


func toggle_mute() -> void:
	_store.set_setting("muted", not _store.settings().muted)
	_apply_sound()


func _switch(on: bool, setting: String) -> void:
	_store.set_setting(setting, on)
	_apply_sound()


func today() -> int:
	return today_source.call()


func page() -> Page:
	return _page


func play_page() -> PlayPage:
	return _page as PlayPage


func tutorial_page() -> TutorialPage:
	return _page as TutorialPage


func calendar_page() -> CalendarPage:
	return _page as CalendarPage


func sheet() -> KitSheet:
	return _sheet


static func trail_id(index: int) -> String:
	return "t%d" % index


static func day_id(day: int) -> String:
	return "d%d" % day


# --- pages ----------------------------------------------------------------------------------------


func show_home() -> void:
	_show_page(_new_home)


func show_calendar(day: int = today()) -> void:
	_show_page(_new_calendar.bind(day))


## Opens a trail board that is solved or next.
func open_trail(index: int) -> void:
	if index < 0 or index >= _library.trail_count() or index > _store.next_board():
		return
	_leave_board = show_home
	_open_board(
		_library.trail(index),
		trail_id(index),
		func() -> String: return tr("NEST_NUMBER") % (index + 1),
		index < FREE_HINTS,
		_win_trail.bind(index)
	)


## Opens a day's board, from the first launch to today. It counts for the streak if it is opened on
## its own day, even when it is solved after midnight.
func open_day(day: int) -> void:
	var now := today()
	if day > now or day < _store.first_day(now):
		return
	_leave_board = show_home
	if calendar_page():
		_leave_board = show_calendar.bind(calendar_page().first_day_shown())
	_open_board(
		_library.daily(day),
		day_id(day),
		func() -> String: return Dates.short(self, day),
		false,
		_win_day.bind(day, day == now)
	)


func _open_board(b: Board, id: String, title: Callable, free_hints: bool, on_win: Callable) -> void:
	_show_page(
		_new_play.bind(PlayState.from_dict(b, _store.progress(id)), id, title, free_hints, on_win)
	)


## The tutorial, from the start each time. Back leaves it for home; Skip and the end go on to the
## trail.
func show_tutorial() -> void:
	_leave_board = show_home
	var lesson := Lesson.tutorial()
	_show_page(func() -> Page: return _new_tutorial(lesson))


func _new_tutorial(lesson: Lesson) -> Page:
	var page := TutorialPage.new()
	page.instant = instant_win
	page.setup(lesson)
	page.sounded.connect(sound.play)
	page.skipped.connect(_ask_skip.bind(page))
	page.finished.connect(_show_tutorial_done.bind(page))
	return page


## Only the first time: a tutorial opened again is left at once.
func _ask_skip(page: TutorialPage) -> void:
	# The finish sheet is on its way.
	if page.board_view().is_hatching():
		return
	if _store.tutorial_done():
		_end_tutorial()
		return
	var ask := _open_sheet()
	ask.add_title(tr("SKIP_TITLE"))
	ask.add_text(tr("SKIP_TEXT"))
	ask.add_button(tr("SKIP"), _end_tutorial)
	ask.add_button(tr("KIT_CANCEL"))


func _end_tutorial() -> void:
	_store.set_tutorial_done(true)
	open_trail(_store.next_board() if _store.next_board() < _library.trail_count() else 0)


func _show_tutorial_done(page: TutorialPage) -> void:
	if _page != page:
		return
	_store.set_tutorial_done(true)
	sound.play(&"win")
	var done := _open_sheet()
	done.add_title(tr("WIN_TITLE"))
	done.add_image(Birds.texture(&"tero-calm", false), 210)
	done.add_text(tr("TUTORIAL_DONE"))
	if not DisplayServer.is_touchscreen_available():
		done.add_text(tr("HELP_KEYS"))
	var next := _store.next_board()
	if next < _library.trail_count():
		done.add_button(tr("NEXT_NEST") % (next + 1), open_trail.bind(next))
	done.add_button(tr("WIN_HOME"), show_home)


func _new_home() -> Page:
	var home := HomePage.new()
	home.setup(_store, today(), _library.daily(today()).n, _library.trail_count())
	home.today_pressed.connect(func() -> void: open_day(today()))
	home.calendar_pressed.connect(func() -> void: show_calendar())
	home.board_picked.connect(open_trail)
	return home


func _new_calendar(day: int) -> Page:
	var calendar := CalendarPage.new()
	calendar.setup(_store, today(), day)
	calendar.day_picked.connect(open_day)
	return calendar


func _new_play(
	state: PlayState, id: String, title: Callable, free_hints: bool, on_win: Callable
) -> Page:
	var play := PlayPage.new()
	play.setup(state, title.call(), free_hints)
	play.changed.connect(_save_board.bind(state, id))
	play.solved.connect(_on_solved.bind(play, on_win))
	play.sounded.connect(sound.play)
	play.restart_pressed.connect(_ask_restart.bind(play))
	return play


func _show_page(build: Callable) -> void:
	_close_sheet()
	if _page:
		remove_child(_page)
		_page.queue_free()
	_build_page = build
	_page = build.call()
	_page.back_pressed.connect(_on_back)
	_page.settings_pressed.connect(show_settings)
	_page.mute_pressed.connect(toggle_mute)
	add_child(_page)
	_apply_sound()
	_layout()


func _layout() -> void:
	if _page == null:
		return
	var area := KitMobile.current_safe_rect(get_viewport()).intersection(Rect2(Vector2.ZERO, size))
	if _sheet:
		_sheet.area_rect = area
	var column := minf(area.size.x, MAX_COLUMN)
	var left := area.position.x + (area.size.x - column) / 2.0
	_page.position = Vector2(left + PAD, area.position.y + MARGIN)
	var room := Vector2(column - PAD * 2, area.size.y - MARGIN * 2)
	_page.fit(room)
	_page.size = room


# --- playing --------------------------------------------------------------------------------------


func _save_board(state: PlayState, id: String) -> void:
	if state.is_solved() or (state.is_empty() and not state.hints_used):
		_store.clear_progress(id)
	else:
		_store.save_progress(id, state.to_dict())


func _ask_restart(play: PlayPage) -> void:
	if play.state().is_empty() or play.state().is_solved():
		return
	var ask := _open_sheet()
	ask.add_title(tr("RESTART_TITLE"))
	ask.add_text(tr("RESTART_TEXT"))
	ask.add_button(tr("RESTART"), play.restart)
	ask.add_button(tr("KIT_CANCEL"))


## The win is saved at once; its sheet waits for the chicks.
func _on_solved(play: PlayPage, on_win: Callable) -> void:
	var fill: Callable = on_win.call(not play.state().hints_used)
	play.celebrated.connect(_show_win.bind(play, fill))
	play.celebrate(instant_win)


func _show_win(play: PlayPage, fill: Callable) -> void:
	if _page != play:
		return
	sound.play(&"win")
	var win := _open_sheet()
	win.add_title(tr("WIN_TITLE"))
	win.add_image(Birds.texture(&"tero-calm", false), 210)
	fill.call(win)
	win.closed.connect(_after_win.bind(play))


## Closing the win sheet any way but its buttons (Back) leaves the board.
func _after_win(play: PlayPage) -> void:
	if _page == play and play.state().is_solved():
		_leave_board.call()


func _win_trail(flower: bool, index: int) -> Callable:
	_store.solve_trail(index, flower)
	return func(win: KitSheet) -> void:
		win.add_text(tr("WIN_TRAIL") % (index + 1))
		_add_flower(win, flower)
		win.add_text(tr("FACT_%d" % (index % FACTS + 1)))
		if index + 1 < _library.trail_count():
			win.add_button(tr("WIN_NEXT"), open_trail.bind(index + 1))
		else:
			win.add_text(tr("WIN_ALL"))
		win.add_button(tr("WIN_HOME"), show_home)


func _win_day(flower: bool, day: int, on_time: bool) -> Callable:
	_store.solve_day(day, flower, on_time)
	return func(win: KitSheet) -> void:
		win.add_text(tr("WIN_DAY") % Dates.short(self, day))
		_add_flower(win, flower)
		if on_time:
			win.add_text(Dates.streak(self, _store.streak(day)))
		win.add_text(tr("FACT_%d" % (posmod(day, FACTS) + 1)))
		win.add_button(tr("CALENDAR"), show_calendar.bind(day))
		win.add_button(tr("WIN_HOME"), show_home)


func _add_flower(win: KitSheet, flower: bool) -> void:
	if flower:
		win.add_text(tr("WIN_FLOWER"))


# --- sheets ---------------------------------------------------------------------------------------


func _open_sheet() -> KitSheet:
	_close_sheet()
	_sheet = KitSheet.new()
	var opened := _sheet
	_sheet.closed.connect(
		func() -> void:
			if _sheet == opened:
				_sheet = null
	)
	add_child(_sheet)
	_layout()
	return _sheet


func _close_sheet() -> void:
	if _sheet:
		var old := _sheet
		_sheet = null
		old.close()


func _on_back() -> void:
	if _sheet:
		_sheet.close()
	elif play_page():
		if not play_page().close_hint():
			_leave_board.call()
	elif calendar_page() or tutorial_page():
		show_home()
	else:
		_ask_leave()


func _ask_leave() -> void:
	var ask := _open_sheet()
	ask.add_title(tr("KIT_LEAVE_TITLE") % tr("TITLE"))
	ask.add_text(tr("KIT_LEAVE_TEXT"))
	ask.add_button(tr("KIT_LEAVE_YES"), quit_handler)
	ask.add_button(tr("KIT_CANCEL"))


func show_settings() -> void:
	# The win sheet is on its way.
	if play_page() and play_page().board_view().is_hatching():
		return
	if tutorial_page() and tutorial_page().board_view().is_hatching():
		return
	var s := _open_sheet()
	s.add_title(tr("SETTINGS_TITLE"))
	s.add_check(tr("KIT_MUSIC"), _store.settings().music, _switch.bind("music"))
	s.add_check(tr("KIT_EFFECTS"), _store.settings().effects, _switch.bind("effects"))
	s.add_text(tr("KIT_LANGUAGE"))
	var languages: Array[Dictionary] = []
	for code: String in KitLanguage.SUPPORTED:
		languages.append({"text": KitLanguage.display_name(code), "value": code})
	s.add_choice(languages, _language, _pick_language)
	s.add_button(tr("HOW_TO_PLAY"), show_tutorial)
	var info := KitGameInfo.from_file()
	var build := store_override if store_override else KitGameInfo.store()
	s.add_button(tr("KIT_ABOUT"), _show_about.bind(info))
	if KitPages.has_more_games(SLUG, build):
		s.add_button(tr("KIT_MORE_GAMES"), _fill_sheet.bind(KitPages.more_games.bind(SLUG, build)))
	if KitPages.has_feedback(info):
		s.add_button(tr("KIT_FEEDBACK"), _fill_sheet.bind(KitPages.feedback.bind(info)))
	if KitPages.has_support(info, build):
		s.add_button(tr("KIT_SUPPORT"), _fill_sheet.bind(KitPages.support.bind(info, build)))
	s.add_button(tr("KIT_CLOSE"))


func _pick_language(code: String) -> void:
	if code != _language:
		change_language(code)
		show_settings()


func change_language(code: String) -> void:
	_store.set_setting("language", code)
	_language = KitLanguage.apply(code)
	_show_page(_build_page)


func _show_about(info: KitGameInfo) -> void:
	KitPages.about(_open_sheet(), info, _fill_sheet.bind(KitPages.licenses))


## Opens a sheet and lets fill(sheet) put a kit page in it.
func _fill_sheet(fill: Callable) -> void:
	fill.call(_open_sheet())
