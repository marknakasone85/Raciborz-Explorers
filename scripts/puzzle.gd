extends Control
## What the thinking games share (asked: "problem solving, thinking, reaction time"): a board in the middle, what to do in one line over it, begin again, a tip, and the sheet at the end.
## A game extends it: fresh() makes a new puzzle, paint(r) draws it into the board, click(p) is a click there (p from the board's corner), tip() helps. win() when it's solved.
## id: who gets the star ("ewa", or an exhibit "ex:mirrors": sowa.gd counts those together).

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
var hud: CanvasLayer
var town: Node3D
var level := 1
var id := ""
var pays := [0, 6, 8, 10]
var over := false
var board := Rect2()
var wide := 980.0
var high := 600.0
var task: Array = ["", ""]                # what to do, [en, pl]
var t := 0.0
var rng := RandomNumberGenerator.new()
var tips := 0
const TIPS := 3                            # so many are free; after that the star waits (a game that's solved by tips alone isn't won)
var free_tips := false                    # this game's tips only say how, they never do it: they don't count
var _page: Control
var _buttons: HBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	rng.randomize()
	if Settings.has_arg("seed"):
		rng.seed = int(Settings.arg("seed"))
	_buttons = UI.row(14)
	add_child(_buttons)
	for q: Array in [["Again", "Begin again", "Od nowa", _again, UI.SKY], ["Tip", "A tip", "Podpowiedź", _tip, UI.GOLD], ["Leave", "Leave", "Wyjdź", func() -> void: hud.close(), UI.RED]]:
		var b := UI.button(Words.two(q[1], q[2]), q[3], q[4], 24, 60)
		b.name = q[0]
		_buttons.add_child(b)
	fresh()
	Sfx.read(Words.pick(task))


## In another order, all orders as likely
func mix(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var k: Variant = a[i]
		a[i] = a[j]
		a[j] = k
	return a


func fresh() -> void:
	pass


func again() -> void:
	fresh()


func _again() -> void:
	tips = 0
	_tip_left()
	again()


func tip() -> void:
	pass


func _tip() -> void:
	if not over:
		tips += 1
		_tip_left()
		tip()


## Is there a star to lose? (a feast, a dinner and a match with a friend go on whatever happens)
func _counts() -> bool:
	return not free_tips and id != "" and not has_meta("feast") and not id.begins_with("feast:")


## The button says when the next tip would cost the star
func _tip_left() -> void:
	var b: Button = _buttons.get_node("Tip")
	b.text = Words.two("A tip", "Podpowiedź") if not _counts() or tips < TIPS else (Words.two("A tip (then no star)", "Podpowiedź (już bez gwiazdki)") if tips == TIPS else Words.two("A tip (no star)", "Podpowiedź (bez gwiazdki)"))


func paint(_r: Rect2) -> void:
	pass


func click(_p: Vector2, _right: bool) -> void:
	pass


func step(_dt: float) -> void:
	pass


func _process(dt: float) -> void:
	t += dt
	board = Rect2((size.x - wide) * 0.5, (size.y - high) * 0.5 + 10.0, wide, high)
	_buttons.position = Vector2(board.position.x, board.end.y + 14.0)
	_buttons.visible = not over
	if not over:
		step(dt)
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if not over and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and board.has_point(e.position):
		accept_event()
		click(e.position - board.position, e.button_index == MOUSE_BUTTON_RIGHT)


func font() -> Font:
	return get_theme_default_font()


func _draw() -> void:
	if over:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.18, 0.72))
	var s := Words.pick(task)
	draw_style_box(UI.style(UI.PAPER, 18, 0.0, UI.GOLD, 4), Rect2(board.position.x, board.position.y - 78, board.size.x, 64))
	var fs := 27
	while fs > 15 and font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > board.size.x - 50:
		fs -= 1
	draw_string(font(), Vector2(board.position.x + 20, board.position.y - 46 + fs * 0.36), s, HORIZONTAL_ALIGNMENT_CENTER, board.size.x - 40, fs, UI.INK)
	draw_style_box(UI.style(Color("e9dfc8"), 22, 0.0, Color("8a6a43"), 8), board)
	paint(board)


func label(at: Vector2, s: String, fs := 24, col := UI.INK, wide_ := 300.0) -> void:
	draw_string(font(), at - Vector2(wide_ * 0.5, -fs * 0.35), s, HORIZONTAL_ALIGNMENT_CENTER, wide_, fs, col)


## Solved. fact: one thing worth knowing about it
func win(title: Array, fact: Array) -> void:
	_sheet(title, fact, true)


func lose(title: Array, line: Array) -> void:
	_sheet(title, line, false)


func _sheet(title: Array, line: Array, good: bool) -> void:
	if over:
		return
	over = true
	var life: Node = town.life
	var got := 0
	var helped := good and _counts() and tips > TIPS                  # (too much of it was the tips' work: a little money, and the star another time)
	if helped:
		var whose: String = {"ex": "iga", "mus": "klara", "street": "", "jerzy_sky": "sky"}.get(id.get_slice(":", 0), id)
		if whose != "":
			got = life.won(whose, int(life.stars.get(whose, 0)), 3)
	elif has_meta("feast"):                                             # (played for a feast: feasts.gd says what it's worth)
		if good:
			town.feasts.game_won()
	elif id.begins_with("ex:"):
		got = town.sowa.solved(id.substr(3), level) if good else 0
	elif id.begins_with("feast:"):
		if good:
			town.feasts.game_won()
	elif id == "jerzy_sky":
		var had_ := int(life.stars.get("sky", 0))
		got = life.won("sky", maxi(had_, level) if good else had_, pays[level] if good else 2)
	elif id.begins_with("street:"):
		if good:
			town.wanderers.beaten(id.substr(7), level)
	elif id.begins_with("mus:"):
		got = town.museum.solved(id.substr(4), level) if good else 0
	elif id != "":
		var had := int(life.stars.get(id, 0))
		got = life.won(id, maxi(had, level) if good else had, pays[level] if good else 3)
	Sfx.near("clap" if good else "coin")
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	_page = c
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 30.0, UI.GOLD, 6))
	p.custom_minimum_size.x = 780
	c.add_child(p)
	var v := UI.column(14)
	p.add_child(v)
	v.add_child(UI.text(Words.pick(title), 40, UI.GREEN if good else UI.SKY))
	v.add_child(UI.text(Words.pick(line), 25, UI.INK, 720))
	v.add_child(UI.text(Words.other(line), 16, Color(UI.INK, 0.5), 720))
	if helped:
		v.add_child(UI.text(Words.two("There were a lot of tips this time, so the star waits for you. Three are always all right. Once more?", "Tym razem było dużo podpowiedzi, więc gwiazdka jeszcze poczeka. Trzy zawsze wolno wziąć. Jeszcze raz?") if not id.begins_with("street:") else Words.two("There were a lot of tips this time, so the heart waits for you. Three are always all right. Once more?", "Tym razem było dużo podpowiedzi, więc serduszko jeszcze poczeka. Trzy zawsze wolno wziąć. Jeszcze raz?"), 23, UI.SKY, 720))
	if got > 0:
		v.add_child(UI.text("+ %d zł" % got, 32, UI.GREEN))
	var r := UI.row(14)
	v.add_child(r)
	var more := level < 3 and good and not helped
	var b := UI.button(Words.two("Harder!", "Trudniejsze!") if more else Words.two("Once more", "Jeszcze raz"), _go_on.bind(level + int(more)), UI.SKY, 28, 68)
	b.name = "More"
	b.visible = not (good and (has_meta("feast") or id.begins_with("feast:")))          # (a feast has one of each: nothing harder comes after it)
	r.add_child(UI.stretch(b))
	var bye := UI.button(Words.two("All right!", "Dobrze!"), func() -> void: hud.close(), UI.GREEN, 28, 68)
	bye.name = "Bye"
	r.add_child(UI.stretch(bye))
	Sfx.read(Words.pick(title) + " " + Words.pick(line))


func _go_on(lv: int) -> void:
	level = lv
	over = false
	tips = 0
	_tip_left()
	if _page:
		_page.queue_free()
		_page = null
	fresh()
	Sfx.read(Words.pick(task))
