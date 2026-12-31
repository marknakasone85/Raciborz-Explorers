extends "res://scripts/pool_game.gd"
## Hopscotch with Zuzia (asked: "a playground"; in Polish: klasy), on the real squares in Park Roth. Throw the stone into a square, then hop to the sky and back: 1 for one foot, 2 for two feet side by side, Space to jump over the square with the stone.
## The clever part: with the stone in one of a pair, the other one's for one foot only. 1: as slowly as you like. 2: to a beat. 3: a quick one. Three mistakes are too many.

const LEVELS := [[], [1, 3, 2], [2, 4, 6, 3], [5, 3, 7, 1, 8]]
const WAIT := [0.0, 0.0, 2.6, 1.5]
var stones: Array = []
var round_ := 0
var lives := 3
var phase := "throw"                      # throw, fly, hop, jump, oops, done
var path: Array = []                      # the rows still to come, -1 is back at the start
var row := -1
var aim := 0.0
var tries := 0
var clock := 0.0
var wait := 0.0
var _t := 0.0
var _me: Node3D
var _stone: Node3D
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _hop := 0.0
var _long := 0.34
var _feet := 2
var _back := false
var _land := -1


func home() -> Node3D:
	return town.playground


func begin() -> void:
	stones = (LEVELS[level] as Array).duplicate()
	_me = town.wardrobe.me()
	put(_me)
	lido.small(_me)
	_me.position = _spot(-1)
	Summer.still(_me)
	_pose(2, 0.0)
	_stone = Node3D.new()
	put(_stone)
	var k := Kit.new()
	k.ball(Vector3(0, 0.03, 0), Vector3(0.075, 0.032, 0.060), Color(0.42, 0.43, 0.46), Kit.BAKED, 14, 0.08)
	k.put(_stone)
	_stone.position = lido.loc(lido.HOP + Vector2(0.55, 0.3))
	leave_way = lido.TURN
	leave = lido.w(lido.HOP + Vector2(0.0, 0.5))
	cam.fov = 52.0
	_eye(0.0)
	_throw()


func target() -> int:
	return stones[mini(round_, stones.size() - 1)]


func _row_of(n: int) -> int:
	for i in lido.ROWS.size():
		if n in lido.ROWS[i]:
			return i
	return 0


## Where you stand in a row: in the middle, or on the one that's free
func _spot(r: int) -> Vector3:
	if r < 0:
		return lido.loc(lido.HOP + Vector2(0, 0.35), 0.0)
	var l: Array = lido.ROWS[r]
	var c := Vector2.ZERO
	var n := 0
	for q: int in l:
		if q != target() or l.size() == 1:
			c += lido.square(q)
			n += 1
	return lido.loc(c / n, 0.016)


func _throw() -> void:
	phase = "throw"
	clock = 0.0
	tries = 0
	row = -1
	_back = false
	Sfx.read(Words.two("The stone goes into square %d." % target(), "Kamyk na pole numer %d." % target()))


## What the next hop has to be: "1", "2" or "over"
func need() -> String:
	var r := _next()
	if r < 0:
		return "2"
	var l: Array = lido.ROWS[r]
	if target() in l:
		return "over" if l.size() == 1 else "1"
	return "2" if l.size() == 2 or l[0] == 0 else "1"


func _next() -> int:
	return row + (-1 if _back else 1)


func press(what: String) -> void:
	if phase != "hop":
		return
	if what != need():
		_wrong(false)
		return
	_from = _me.position
	_land = _next()
	if what == "over":
		_land += -1 if _back else 1
	_to = _spot(_land)
	_feet = 2
	if _land >= 0:
		var l: Array = lido.ROWS[_land]
		_feet = 1 if l.size() == 1 and l[0] != 0 or target() in l else 2
	_long = 0.46 if what == "over" else 0.32
	_hop = 0.0
	phase = "jump"
	Sfx.near("swing", -8.0)


func _wrong(late: bool) -> void:
	lives -= 1
	phase = "oops"
	clock = 0.0
	Sfx.near("thunk")
	if late:
		say("Too slow!", "Za wolno!", 1.4)
	else:
		match need():
			"over": say("The stone's there: jump over it!", "Tam leży kamyk: przeskocz!", 1.8)
			"1": say("One free square: one foot!" if lido.ROWS[_next()].size() == 2 else "One square: one foot!", "Jedno wolne pole: jedna noga!" if lido.ROWS[_next()].size() == 2 else "Jedno pole: jedna noga!", 1.8)
			_: say("Room for two feet!", "Miejsce na dwie nogi!", 1.8)


func shoot() -> void:
	if phase != "throw" or clock < 0.3:
		return
	tries += 1
	var z := aim
	var r := clampi(int((z - 0.0) / lido.STEP), 0, lido.ROWS.size() - 1)
	var good: bool = target() in lido.ROWS[r]
	if not good and tries >= 3:                                         # (the third time Zuzia lends a hand)
		good = true
		r = _row_of(target())
		say("Zuzia gives it a little kick. In!", "Zuzia leciutko go trąca. Jest!", 1.6)
	elif not good:
		say("Not in square %d. Once more!" % target(), "To nie pole %d. Jeszcze raz!" % target(), 1.5)
	var c: Vector2 = lido.square(target()) if good else lido.HOP + Vector2(0.12, -z)
	_from = _me.position + Vector3(0.2, 0.8, 0)
	_to = lido.loc(c + (Vector2(0.18, 0.14) if good else Vector2.ZERO), 0.016)
	_land = 1 if good else 0
	_hop = 0.0
	phase = "fly"


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	if over:
		return
	clock += dt
	match phase:
		"throw":
			aim = (0.5 - 0.5 * cos(clock * [0.0, 1.05, 1.35, 1.7][level])) * lido.STEP * 6.0
		"fly":
			_hop += dt / 0.55
			_stone.position = _from.lerp(_to, minf(1.0, _hop)) + Vector3.UP * 1.1 * sin(PI * minf(1.0, _hop))
			if _hop >= 1.0:
				Sfx.near("tick")
				if _land == 1:
					phase = "hop"
					row = -1
					wait = 0.0
				else:
					phase = "throw"
					clock = 0.0
		"hop":
			wait += dt
			if level > 1 and row >= 0 and wait > WAIT[level] and _hop >= 1.0:          # (the first one's yours to begin)
				_wrong(true)
		"jump":
			_hop += dt / _long
			var k := minf(1.0, _hop)
			_me.position = _from.lerp(_to, k) + Vector3.UP * (0.50 if _long > 0.4 else 0.30) * sin(PI * k)
			_pose(_feet, sin(PI * k))
			if _hop >= 1.0:
				_arrive()
		"oops":
			_me.rotation.z = 0.16 * sin(clock * 16.0) * maxf(0.0, 1.0 - clock)
			if clock > 1.1:
				_me.rotation.z = 0.0
				wait = 0.0
				phase = "hop"
				if lives <= 0:
					finish(["Oops, three times!", "Trzy razy hop i bęc!"], ["Zuzia: \"It took me the whole summer!\" Look at the next squares while you're still in the air.", "Zuzia: „Ja uczyłam się całe wakacje!” Patrz na następne pola, zanim wylądujesz."], false, "zuzia", 3)
					return
		"done":
			_pose(2, absf(sin(clock * 6.0)))
			_me.position = _spot(-1) + Vector3.UP * 0.16 * absf(sin(clock * 6.0))
			if clock > 1.2:
				round_ += 1
				if round_ >= stones.size():
					finish(["To the sky and back!", "Do nieba i z powrotem!"], [["", ""], ["In Polish the game's called \"klasy\". Your great-grandmother drew it on the pavement with a piece of brick!", "Czasem rysowało się je kawałkiem cegły. Zapytaj babcię, jak grała w klasy!"],
						["A pair with a stone in it has room for one foot only: that's what makes your head work as hard as your legs.", "Para z kamykiem ma miejsce tylko na jedną nogę. Tu głowa pracuje tak samo jak nogi!"], ["Zuzia: \"Nobody's ever done that round without falling over. Except me. And now you!\"", "Zuzia: „Tej rundy nikt jeszcze nie przeszedł bez wywrotki. Tylko ja. A teraz ty!”"]][level], true, "zuzia", [0, 6, 8, 10][level])
					return
				_throw()
	_me.rotation.y = lerp_angle(_me.rotation.y, PI if _back else 0.0, minf(1.0, dt * 9.0))
	_eye(dt)
	queue_redraw()


func _arrive() -> void:
	row = _land
	_me.position = _to
	_pose(_feet, 0.0)
	wait = 0.0
	Sfx.near("step_grass")
	phase = "hop"
	if row < 0:
		phase = "done"
		clock = 0.0
		Sfx.near("clap", -4.0)
		_back = false
	elif row == lido.ROWS.size() - 1:
		_back = true
		say("The sky! And back again.", "Niebo! I z powrotem.", 1.0)


## One leg up or both down; air: 0 on the ground, 1 at the top of the hop
func _pose(feet: int, air: float) -> void:
	for i in 2:
		var up := feet == 1 and i == 1
		_me._leg[i].rotation = Vector3(0.35 + 0.35 * air if not up else 0.55, 0, 0)
		_me._shin[i].rotation = Vector3(-0.55 * air - 0.42 if not up else -1.75, 0, 0)
		_me._foot[i].rotation = Vector3(0.10 - 0.4 * air, 0, 0)
		if not up:
			_me._leg[i].rotation.x = 0.10 + 0.45 * air
			_me._shin[i].rotation.x = -0.14 - 0.75 * air
		Summer.arm(_me, i, 0.5 + 0.9 * air)          # (this bends the knees as well)


func _eye(dt: float) -> void:
	var z: float = _me.position.z
	var to := Transform3D(Basis(), Vector3(lido.HOP.x + 1.0, 3.7, clampf(z + 4.6, lido.HOP.y + 0.6, 1e9)))
	to = lido.global_transform * to.looking_at(Vector3(lido.HOP.x, 0.1, z - 1.7))
	cam.global_transform = to if dt == 0.0 else cam.global_transform.interpolate_with(to, minf(1.0, dt * 4.0))


func _input(e: InputEvent) -> void:
	if over:
		return
	var what := ""
	if pressed(e, [KEY_1, KEY_KP_1]):
		what = "1"
	elif pressed(e, [KEY_2, KEY_KP_2]):
		what = "2"
	elif pressed(e, [KEY_SPACE]):
		what = "over"
	if what == "":
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			if phase == "throw":
				shoot()
			else:
				for i in 3:
					if _button(i).has_point(e.position):
						press(["1", "2", "over"][i])
		return
	get_viewport().set_input_as_handled()
	if phase == "throw":
		shoot()
	else:
		press(what)


func _button(i: int) -> Rect2:
	return Rect2(size.x * 0.5 - 330 + i * 225, size.y - 172, 210, 100)


func _draw() -> void:
	if over:
		return
	big(Words.two("Stone %d of %d: square %d" % [mini(round_ + 1, stones.size()), stones.size(), target()], "Kamyk %d z %d: pole %d" % [mini(round_ + 1, stones.size()), stones.size(), target()]), 60, 36)
	for i in 3:
		big_heart(Vector2(size.x * 0.5 - 46 + i * 46, 92), i < lives)
	if phase in ["throw", "fly"]:
		if phase == "throw":
			var p: Vector3 = lido.loc(lido.HOP + Vector2(0, -aim), 0.03)       # the mark that glides over the squares
			if not cam.is_position_behind(p):
				var s := cam.unproject_position(p)
				draw_arc(s, 30, 0, TAU, 32, UI.INK, 9, true)
				draw_arc(s, 30, 0, TAU, 32, UI.GOLD, 5, true)
				draw_circle(s, 6, UI.GOLD)
		keys_line([[["Space"], Words.two("Throw, when the ring's on square %d" % target(), "Rzuć, gdy kółko jest na polu %d" % target())], [["Esc"], Words.two("Leave", "Wyjdź")]])
	else:
		for i in 3:
			var r := _button(i)
			draw_style_box(UI.style(Color(UI.PAPER, 0.94), 18, 0.0, UI.GOLD, 4), r)
			Keys.paint(self, get_theme_default_font(), r.position + Vector2(12, 12), [["1", "2", "Space"][i]], 30.0)
			var f := get_theme_default_font()
			draw_string(f, r.position + Vector2(0, 88), Words.two(["one foot", "two feet", "over the stone"][i], ["jedna noga", "dwie nogi", "nad kamykiem"][i]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 19, UI.INK)
			var c := r.position + Vector2(138 if i < 2 else 158, 42)
			if i < 2:
				for j in i + 1:
					_print(c + Vector2((j - 0.5 * i) * 34, 0))
			else:
				draw_arc(c + Vector2(0, 16), 30, PI * 1.08, PI * 1.92, 16, UI.INK, 4, true)
				draw_circle(c + Vector2(0, 16), 8, Color(0.45, 0.46, 0.5))
		if level > 1 and phase == "hop" and row >= 0:
			var k := clampf(1.0 - wait / float(WAIT[level]), 0.0, 1.0)
			draw_style_box(UI.style(Color(UI.INK, 0.6), 8, 0.0), Rect2(size.x * 0.5 - 330, size.y - 194, 660, 12))
			draw_style_box(UI.style(UI.GREEN if k > 0.4 else UI.RED, 8, 0.0), Rect2(size.x * 0.5 - 330, size.y - 194, 660 * k, 12))
	_draw_say(get_process_delta_time())


func _print(c: Vector2) -> void:                                       # the sole of a shoe
	draw_circle(c + Vector2(0, -9), 11, UI.INK)
	draw_circle(c + Vector2(0, 14), 8, UI.INK)
	draw_rect(Rect2(c + Vector2(-7, -8), Vector2(14, 20)), UI.INK)


func big_heart(c: Vector2, full: bool) -> void:
	var col := UI.RED if full else Color(0.2, 0.22, 0.3, 0.6)
	draw_circle(c + Vector2(-7, -5), 9, col)
	draw_circle(c + Vector2(7, -5), 9, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-15, -1), c + Vector2(15, -1), c + Vector2(0, 16)]), col)
