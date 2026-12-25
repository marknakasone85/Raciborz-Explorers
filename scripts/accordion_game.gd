extends Control
## Learning the accordion with Pan Walenty (asked): coloured balls come down to the buttons, and you press the button's number (or click it) as each one lands. Every right press plays that note of a real old tune, so
## it's really you who's playing. The first tune waits for you; the others don't. Nothing's ever wrong enough to stop. Figa dances the better it goes.
## All three tunes are traditional. (Karolinka, which Silesia sings, is wanted too: its notes couldn't be checked anywhere yet. PLAN.md)

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Music := preload("res://scripts/audio/music.gd")
## notes: [MIDI number, how many beats]; bpm; waits: the ball stops until you've pressed
const TUNES := [
	{"name": ["The Kitten on the Fence", "Wlazł kotek na płotek"], "bpm": 84.0, "waits": true, "pay": 4, "notes": [[67, 1], [64, 1], [64, 1], [65, 1], [62, 1], [62, 1], [60, 0.5], [64, 0.5], [67, 2],
		[67, 1], [64, 1], [64, 1], [65, 1], [62, 1], [62, 1], [60, 0.5], [64, 0.5], [60, 2]]},
	{"name": ["Silent Night", "Cicha noc"], "bpm": 66.0, "waits": false, "pay": 6, "notes": [[67, 1.5], [69, 0.5], [67, 1], [64, 3], [67, 1.5], [69, 0.5], [67, 1], [64, 3], [74, 2], [74, 1], [71, 3], [72, 2], [72, 1], [67, 3]]},
	{"name": ["Brother John", "Panie Janie"], "bpm": 88.0, "waits": false, "pay": 8, "notes": [[60, 1], [62, 1], [64, 1], [60, 1], [60, 1], [62, 1], [64, 1], [60, 1], [64, 1], [65, 1], [67, 2], [64, 1], [65, 1], [67, 2],
		[67, 0.5], [69, 0.5], [67, 0.5], [65, 0.5], [64, 1], [60, 1], [67, 0.5], [69, 0.5], [67, 0.5], [65, 0.5], [64, 1], [60, 1], [60, 1], [55, 1], [60, 2], [60, 1], [55, 1], [60, 2]]},
]
const COLS := [Color("e2453c"), Color("f08a24"), Color("f5c531"), Color("45a951"), Color("36a3c4"), Color("4668c9"), Color("9a54b8")]
const DO := {55: "sol", 60: "do", 62: "re", 64: "mi", 65: "fa", 67: "sol", 69: "la", 71: "si", 72: "do", 74: "re"}
const AHEAD := 2.6                       # how long a ball takes to come down
const EASY := 0.30                       # so far off the beat is still right (seconds)
var hud: CanvasLayer
var town: Node3D
var tune := -1
var lanes: Array = []                    # the tune's notes, low to high: one button each
var balls: Array = []                    # [when, lane, how long, what became of it: 0 coming, 1 played, 2 gone by]
var now := 0.0
var row := 0                             # how many right in a row
var good := 0
var _sounds := {}
var _player: Array[AudioStreamPlayer] = []
var _glow: Array = []
var _was := []
var _over := false
var _sheet: Control
var _still := 0.0                        # the first tune: how long it's been waiting for you


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "World"
		add_child(p)
		_player.append(p)
	var w: CharacterBody3D = town.walker                # in front of him, so that you see him play and her dance
	_was = [w.global_position, w.rotation.y]
	var f: Node3D = town.life.folk["walenty"]
	var out := Vector3(-sin(f.get_meta("way")), 0, -cos(f.get_meta("way")))
	var eye: Vector3 = f.global_position + out * 2.7 + out.cross(Vector3.UP) * 0.22 + Vector3.UP * 1.42
	w.look_from(eye, atan2(out.x, out.z) - 0.40, -0.17)
	_choose()


func _exit_tree() -> void:
	var w: CharacterBody3D = town.walker
	w.frozen = false
	w.place(_was[0], _was[1])
	town.life.figa.dance(0.12)
	town.life.folk["walenty"].squeeze = 0.4
	Sfx.quiet_tunes(false)


func _choose() -> void:
	tune = -1
	var v := _paper(Words.two("Which tune shall we play?", "Co dziś zagramy?"))
	for i in TUNES.size():
		var done: bool = int(town.life.stars.get("walenty", 0)) > i
		var b := UI.button(("★  " if done else "☆  ") + Words.pick(TUNES[i]["name"]), begin.bind(i), UI.SKY, 27, 70)
		b.name = "Tune%d" % (i + 1)
		v.add_child(b)
	v.add_child(UI.text(Words.two("The first one waits for you. The others keep time!", "Pierwsza czeka na ciebie. Następne grają do taktu!"), 20, Color(UI.INK, 0.7), 560))
	var b := UI.button(Words.two("Goodbye, Pan Walenty", "Do widzenia, panie Walenty"), hud.close, UI.RED, 22, 54)
	b.name = "Bye"
	v.add_child(b)
	Sfx.read(Words.two("Which tune shall we play?", "Co dziś zagramy?"))


func _paper(title: String) -> VBoxContainer:
	if _sheet:
		_sheet.queue_free()
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_right", 90)
	add_child(m)
	_sheet = m
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 28.0, UI.GOLD, 6))
	p.size_flags_horizontal = SIZE_SHRINK_END
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	m.add_child(p)
	var v := UI.column(14)
	p.add_child(v)
	v.add_child(UI.text(title, 34))
	return v


func begin(i: int) -> void:
	tune = i
	_sheet.queue_free()
	_sheet = null
	Sfx.quiet_tunes(true)
	var t: Dictionary = TUNES[i]
	lanes.clear()
	balls.clear()
	for n: Array in t["notes"]:
		if not n[0] in lanes:
			lanes.append(n[0])
	lanes.sort()
	_glow.resize(lanes.size())
	_glow.fill(0.0)
	var beat := 60.0 / float(t["bpm"])
	var at := 0.0
	for n: Array in t["notes"]:
		balls.append([at, lanes.find(n[0]), float(n[1]) * beat, 0])
		at += float(n[1]) * beat
		var key := "%d %.2f" % [n[0], float(n[1]) * beat]
		if Sfx.on and not _sounds.has(key):
			_sounds[key] = Music.accordion(n[0], minf(1.7, float(n[1]) * beat * 0.95))
	now = -AHEAD - 0.4
	row = 0
	good = 0
	_over = false


func _next() -> int:                                    # the first ball still to come
	for i in balls.size():
		if balls[i][3] == 0:
			return i
	return -1


func press(lane: int) -> void:
	if tune < 0 or _over or lane < 0 or lane >= lanes.size():
		return
	_glow[lane] = 1.0
	var waits: bool = TUNES[tune]["waits"]
	var hit := -1
	for i in balls.size():
		if balls[i][3] == 0 and balls[i][1] == lane and (absf(balls[i][0] - now) < EASY or (waits and i == _next() and now > balls[i][0] - 0.9)):
			hit = i
			break
	if hit >= 0:
		balls[hit][3] = 1
		row += 1
		good += 1
		_still = 0.0
		if waits and now < balls[hit][0]:
			now = balls[hit][0]
		_sound(lanes[lane], balls[hit][2])
	else:
		row = maxi(0, row - 2)
		town.life.figa.sad()
		_sound(lanes[lane], 0.3, -9.0)
	town.life.folk["walenty"].squeeze = 0.15 if town.life.folk["walenty"].squeeze > 0.5 else 0.95


func _sound(midi: int, secs: float, db := 0.0) -> void:
	if not Sfx.on:
		return
	var key := "%d %.2f" % [midi, secs]
	if not _sounds.has(key):
		_sounds[key] = Music.accordion(midi, secs)
	for p in _player:
		if not p.playing:
			p.stream = _sounds[key]
			p.volume_db = db
			p.play()
			return


func _process(dt: float) -> void:
	queue_redraw()
	var f: Node3D = town.life.folk["walenty"]
	town.life.box.open = lerpf(town.life.box.open, f.squeeze, minf(1.0, dt * 5.0))
	if tune < 0 or _over:
		return
	var waits: bool = TUNES[tune]["waits"]
	var i := _next()
	if waits and i >= 0 and now >= balls[i][0]:              # it waits
		now = balls[i][0]
		_still += dt
	else:
		now += dt
	if not waits:
		for q: Array in balls:
			if q[3] == 0 and now > q[0] + EASY:
				q[3] = 2
				row = 0
	for k in _glow.size():
		_glow[k] = maxf(0.0, _glow[k] - dt * 4.0)
	town.life.figa.dance(0.12 + minf(1.0, row / 7.0) * 0.9)
	if i < 0 and now > balls[-1][0] + balls[-1][2] + 0.5:
		_over = true
		_end()


func _end() -> void:
	var share := float(good) / balls.size()
	Sfx.near("clap")
	Sfx.near("chitter")
	town.life.figa.dance(1.0)
	var star: int = maxi(int(town.life.stars.get("walenty", 0)), tune + 1) if share >= 0.5 else int(town.life.stars.get("walenty", 0))
	var pay: int = town.life.won("walenty", star, int(TUNES[tune]["pay"]) if share >= 0.5 else 2)
	var v := _paper(Words.two("Bravo!", "Brawo!") if share >= 0.5 else Words.two("A good start!", "Dobry początek!"))
	v.add_child(UI.text(Words.two("You played %d notes out of %d." % [good, balls.size()], "Zagrane nuty: %d z %d." % [good, balls.size()]), 26))
	v.add_child(UI.text(Words.two("People threw coins into Figa's hat: +%d zł" % pay, "Ludzie wrzucili Fidze do kapelusza monety: +%d zł" % pay), 26, UI.GREEN, 560))
	var b := UI.button(Words.two("Once more", "Jeszcze raz"), begin.bind(tune), UI.GOLD, 26, 66)
	b.name = "Again"
	v.add_child(b)
	b = UI.button(Words.two("Another tune", "Inna melodia"), _choose, UI.SKY, 26, 66)
	b.name = "Other"
	v.add_child(b)
	b = UI.button(Words.two("Goodbye, Pan Walenty", "Do widzenia, panie Walenty"), hud.close, UI.RED, 22, 54)
	b.name = "Bye"
	v.add_child(b)
	Sfx.read(Words.two("Bravo!", "Brawo!"))


# ------------------------------------------------------------------ how it looks
const WIDE := 104.0
func _x(lane: int) -> float:
	return size.x * 0.5 + (lane - (lanes.size() - 1) * 0.5) * WIDE + size.x * 0.47 - lanes.size() * WIDE * 0.5


func _line() -> float:
	return size.y - 118.0


func _draw() -> void:
	if tune < 0 or lanes.is_empty():
		return
	var f := get_theme_default_font()
	var top := 90.0
	var y1 := _line()
	draw_style_box(UI.style(Color(UI.INK, 0.62), 26, 0.0), Rect2(_x(0) - WIDE * 0.5 - 14, top - 20, lanes.size() * WIDE + 28, size.y - top - 6))
	draw_string(f, Vector2(_x(0) - WIDE * 0.5, 54), Words.pick(TUNES[tune]["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	for i in lanes.size():
		var c: Color = COLS[i]
		draw_line(Vector2(_x(i), top), Vector2(_x(i), y1), Color(c, 0.35), 5.0)
		var r: float = 42.0 + 6.0 * float(_glow[i])
		draw_circle(Vector2(_x(i), y1 + 3), r + 3.0, Color(0, 0, 0, 0.35))
		draw_circle(Vector2(_x(i), y1), r, c.lerp(Color.WHITE, 0.55 * _glow[i]))
		draw_arc(Vector2(_x(i), y1), r, 0, TAU, 40, Color.WHITE, 5.0, true)
		draw_string(f, Vector2(_x(i) - 40, y1 + 15), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 80, 42, Color.WHITE)
		draw_string(f, Vector2(_x(i) - 40, y1 + 74), DO[lanes[i]], HORIZONTAL_ALIGNMENT_CENTER, 80, 22, Color(1, 1, 1, 0.9))
	var next_ := _next()
	for i in balls.size():
		var q: Array = balls[i]
		var y: float = y1 - (float(q[0]) - now) / AHEAD * (y1 - top)
		if y < top or q[3] == 1 or y > y1 + 60:
			continue
		var c: Color = COLS[q[1]]
		var p := Vector2(_x(q[1]), y)
		var tail: float = maxf(0.0, (float(q[2]) * 0.8) / AHEAD * (y1 - top) - 20.0)
		draw_line(p, Vector2(p.x, maxf(top, y - tail)), Color(c, 0.75), 16.0)
		draw_circle(p, 30.0, Color(0.1, 0.1, 0.2, 0.5 if q[3] == 0 else 0.2))
		draw_circle(p, 27.0, c if q[3] == 0 else Color(0.5, 0.5, 0.5, 0.5))
		draw_circle(p + Vector2(-8, -9), 7.0, Color(1, 1, 1, 0.55))
		if i == next_ and TUNES[tune]["waits"] and _still > 0.6:                              # "this one!"
			draw_arc(p, 38.0 + 6.0 * sin(Time.get_ticks_msec() * 0.008), 0, TAU, 40, Color.WHITE, 5.0, true)
	draw_string_outline(f, Vector2(60, size.y - 60), Words.two("Press the numbers 1 to %d, or click the buttons" % lanes.size(), "Naciskaj cyfry od 1 do %d albo klikaj guziki" % lanes.size()), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, UI.INK)
	draw_string(f, Vector2(60, size.y - 60), Words.two("Press the numbers 1 to %d, or click the buttons" % lanes.size(), "Naciskaj cyfry od 1 do %d albo klikaj guziki" % lanes.size()), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	if row >= 4:
		draw_string_outline(f, Vector2(60, 120), Words.two("%d in a row!" % row, "%d pod rząd!" % row), HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 12, UI.INK)
		draw_string(f, Vector2(60, 120), Words.two("%d in a row!" % row, "%d pod rząd!" % row), HORIZONTAL_ALIGNMENT_LEFT, -1, 44, UI.GOLD)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9:
		press(e.physical_keycode - KEY_1)
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and tune >= 0 and not _over:
		for i in lanes.size():
			if absf(e.position.x - _x(i)) < WIDE * 0.5 and e.position.y > _line() - 70.0:
				press(i)
