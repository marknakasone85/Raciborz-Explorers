extends "res://scripts/puzzle.gd"
## Cooking for your guests (asked), in three steps. Measure: the recipe's for so many people, but you're four (sums); work with your hands: left, right, in the rhythm; the pan: not too hot, not too cold, and turned over in time.
## The hot stove is for a grown-up: Pani Zofia from next door holds the pan, you tell her what to do.

const Dinners := preload("res://scripts/data/dinners.gd")
const BEAT := 0.62
var stage := 0
var dish := {}
var have: Array = []                       # what you've measured out
var clock := 0.0
var strokes := 0
var _last := -1
var _mark := 0.0
var _good := true
var heat := 0.35
var fire := 0
var brown := 0.0
var burnt := 0.0
var turns := 0
var _turn_t := 0.0
var _side := 0.0


func fresh() -> void:
	id = ""
	dish = Dinners.DISHES[level - 1]
	stage = 0
	have = dish["measure"].map(func(_q: Array) -> int: return 0)
	_measure()


func _measure() -> void:
	task = ["The recipe is for %d people. You're %d! Measure it out." % [dish["for"], dish["people"]], "Przepis jest dla %d osób. A was jest czworo! Odmierz składniki." % dish["for"]]


func right_amount(i: int) -> int:
	return int(dish["measure"][i][1]) * int(dish["people"]) / int(dish["for"])


func _next_stage() -> void:
	stage += 1
	clock = 0.0
	Sfx.near("coin")
	if stage == 1:
		strokes = 0
		_last = -1
		task = ["%s: A, D, A, D, in time with the ball!" % dish["work"][0], "%s: A, D, A, D, w rytmie kulki!" % dish["work"][1]]
	elif stage == 2:
		heat = 0.30
		fire = 1
		brown = 0.0
		burnt = 0.0
		turns = 0
		task = ["%s: keep the heat in the green (W, S). Turn over with Space when it's golden!" % dish["fry"][0], "%s: utrzymaj temperaturę na zielonym (W, S). Gdy się zarumieni, obróć spacją!" % dish["fry"][1]]
	else:
		_sheet_done()
	Sfx.read(Words.pick(task))


func _sheet_done() -> void:
	town.party.cooked()
	win(["It smells wonderful!", "Ale pachnie!"], ["Dinner's ready. Pani Zofia tastes it and nods: \"Just like my grandmother's.\"", "Obiad gotowy. Pani Zofia próbuje i kiwa głową: „Zupełnie jak u mojej babci”."])
	var more: Node = _page.find_child("More", true, false)
	if more:
		more.visible = false


func again() -> void:
	if stage == 0:
		have = have.map(func(_q: int) -> int: return 0)
	elif stage < 3:                            # (this step from the beginning: what's measured stays measured)
		stage -= 1
		_next_stage()


func tip() -> void:
	match stage:
		0:
			for i in have.size():
				if have[i] != right_amount(i):
					have[i] = right_amount(i)
					return
		1: task = ["Say it out loud: left, right, left, right.", "Mów na głos: lewa, prawa, lewa, prawa."]
		2: task = ["Turn the flame down a little before it gets into the red.", "Zmniejsz ogień, zanim dojdzie do czerwonego."]


func _plus(i: int, by: int) -> Vector2:
	return Vector2(wide * 0.5 + 150 + (70 if by > 0 else -70), 150 + i * 120)


func click(p: Vector2, _right: bool) -> void:
	if stage == 0:
		for i in have.size():
			for by: int in [1, -1]:
				if _plus(i, by).distance_to(p) < 38.0:
					have[i] = clampi(have[i] + by, 0, 30)
					Sfx.near("tick")
		if Rect2(Vector2(wide * 0.5 - 130, high - 96), Vector2(260, 70)).has_point(p):
			check()
	elif stage == 2:
		flip()


func check() -> void:
	for i in have.size():
		if have[i] != right_amount(i):
			Sfx.near("thunk")
			var q: Array = Dinners.THINGS[dish["measure"][i][0]]["unit"]
			task = ["Not yet: look at the %s again." % q[0], "Jeszcze nie: sprawdź %s." % q[1]]
			return
	_next_stage()


func stroke(side: int) -> void:
	var n := roundi(clock / BEAT)
	if n % 2 == side and n != _last and absf(clock - n * BEAT) < BEAT * 0.36:
		_last = n
		strokes += 1
		_good = true
		_side = 1.0 if side == 1 else -1.0
		Sfx.near("step_grass", -4.0)
	else:
		_good = false
		Sfx.near("thunk", -12.0)
	_mark = 0.3
	if strokes >= 12:
		_next_stage()


func flip() -> void:
	if _turn_t > 0.0:
		return
	if brown >= 0.75:
		turns += 1
		brown = 0.0
		_turn_t = 0.6
		Sfx.near("coin")
		if turns >= 3:
			_next_stage()
	else:
		Sfx.near("thunk", -8.0)


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k: int = e.physical_keycode
	if stage == 1 and k in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]:
		get_viewport().set_input_as_handled()
		stroke(0 if k in [KEY_A, KEY_LEFT] else 1)
	elif stage == 2 and k in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]:
		get_viewport().set_input_as_handled()
		fire = clampi(fire + (1 if k in [KEY_W, KEY_UP] else -1), 0, 3)
		Sfx.near("tick")
	elif stage == 2 and k == KEY_SPACE:
		get_viewport().set_input_as_handled()
		flip()


func step(dt: float) -> void:
	clock += dt
	_mark = maxf(0.0, _mark - dt)
	_turn_t = maxf(0.0, _turn_t - dt)
	if stage == 2:
		var to: float = [0.10, 0.42, 0.66, 1.0][fire] + 0.10 * sin(clock * 0.9)
		heat = lerpf(heat, to, minf(1.0, dt * 0.9))
		if heat > 0.40 and heat < 0.78:
			brown = minf(1.3, brown + dt * 0.24)
		elif heat >= 0.78:
			brown = minf(1.3, brown + dt * 0.4)
			burnt += dt
			if burnt > 3.5:
				burnt = 0.0
				brown = 0.0
				task = ["A bit black, that one! Once more, with less fire.", "Oj, trochę przypalone! Jeszcze raz, na mniejszym ogniu."]
		if brown >= 1.25:
			brown = 0.0
			task = ["Too long on one side! Turn it when it's golden.", "Za długo z jednej strony! Obróć, gdy będzie złote."]


func paint(r: Rect2) -> void:
	var a := r.position
	draw_rect(Rect2(a + Vector2(14, 14), Vector2(wide - 28, high - 28)), Color("f3e6cc"))
	for i in 12:                                                     # tiles
		for j in 7:
			if (i + j) % 2 == 0:
				draw_rect(Rect2(a + Vector2(14 + i * 79.3, 14 + j * 81.7), Vector2(79.3, 81.7)), Color("ecdcbb"))
	label(a + Vector2(wide * 0.5, 44), Words.pick(dish["name"]), 32, UI.RED, 700)
	match stage:
		0:
			for i in have.size():
				var y := a.y + 150 + i * 120
				var q: Array = dish["measure"][i]
				var u: Array = Dinners.THINGS[q[0]]["unit"]
				draw_style_box(UI.style(Color.WHITE, 16, 0.0, Color("c9a35c"), 3), Rect2(a.x + 60, y - 46, wide - 120, 92))
				draw_string(font(), Vector2(a.x + 90, y - 6), Words.pick(u).capitalize() if Words.lang() == "en" else Words.pick(u).substr(0, 1).to_upper() + Words.pick(u).substr(1), HORIZONTAL_ALIGNMENT_LEFT, 420, 26, UI.INK)
				draw_string(font(), Vector2(a.x + 90, y + 26), Words.two("for %d people: %d" % [dish["for"], q[1]], "na %d osób: %d" % [dish["for"], q[1]]), HORIZONTAL_ALIGNMENT_LEFT, 420, 22, UI.SKY)
				for by: int in [1, -1]:
					var c := a + _plus(i, by)
					draw_circle(c, 32, UI.GREEN if by > 0 else UI.RED)
					label(c, "+" if by > 0 else "–", 40, Color.WHITE, 60)
				label(a + (_plus(i, 1) + _plus(i, -1)) * 0.5, str(have[i]), 44, UI.INK, 100)
				for k in mini(have[i], 12):
					draw_circle(a + Vector2(wide * 0.5 + 285 + (k % 6) * 22, 150 + i * 120 - 12 + 24 * (k / 6)), 9, Color("c08a4a"))
			draw_style_box(UI.style(UI.GREEN, 18, 0.0), Rect2(a + Vector2(wide * 0.5 - 130, high - 96), Vector2(260, 70)))
			label(a + Vector2(wide * 0.5, high - 61), Words.two("Into the bowl!", "Do miski!"), 30, Color.WHITE, 260)
		1:
			var c := a + Vector2(wide * 0.5, 270)
			draw_circle(c, 150, Color("d8b27a"))
			draw_circle(c, 132, Color("efe0bd"))
			var k := strokes / 12.0
			for i in 9:                                                # what's in the bowl gets smoother
				var g := i * 2.4 + clock * 0.2
				draw_circle(c + Vector2(cos(g), sin(g) * 0.8) * (74.0 - 46.0 * k), lerpf(20.0, 58.0, k), Color("e8c88c").lerp(Color("f6e3b4"), k))
			for s: float in [-1.0, 1.0]:                                # two hands
				var h := c + Vector2(s * 92 - _side * 34.0 * _mark / 0.3 * float(s == _side), -20 + 46.0 * _mark / 0.3 * float(s == _side))
				draw_circle(h, 34, Color("e0ac86"))
				for f in 4:
					draw_line(h, h + Vector2((f - 1.5) * 15.0, 48), Color("e0ac86"), 15.0, true)
				draw_line(h, h + Vector2(s * 90, -120), Color("3a5a8c"), 44.0, true)
			var b := a + Vector2(wide * 0.5, high - 96)
			draw_style_box(UI.style(Color(UI.INK, 0.85), 36, 0.0), Rect2(b - Vector2(270, 36), Vector2(540, 72)))
			var t_ := clock / BEAT
			for s: float in [-1.0, 1.0]:
				var hot := absf(t_ - roundf(t_)) < 0.3 and (int(roundf(t_)) % 2 == 0) == (s < 0.0)
				draw_circle(b + Vector2(s * 225, 0), 32, Color("5fe08a") if hot else Color(1, 1, 1, 0.25))
				label(b + Vector2(s * 225, 0), "A" if s < 0.0 else "D", 30, UI.INK if hot else Color.WHITE, 60)
			draw_circle(b + Vector2(-225 * cos(t_ * PI), 0), 18, UI.GOLD)
			label(a + Vector2(wide - 120, 100), "%d / 12" % strokes, 36, UI.GREEN, 200)
		_:
			var c := a + Vector2(wide * 0.42, 300)
			for i in 9:                                                # the flame
				var x := c.x - 110 + i * 27
				var h := (14.0 + 26.0 * fire) * (0.8 + 0.25 * sin(clock * 11.0 + i * 1.7))
				if fire > 0:
					draw_colored_polygon(PackedVector2Array([Vector2(x - 9, c.y + 128), Vector2(x + 9, c.y + 128), Vector2(x, c.y + 128 - h)]), Color("3e8fe0") if fire < 3 else Color("f39c12"))
			draw_style_box(UI.style(Color("3a3f4a"), 26, 0.0), Rect2(c.x - 170, c.y + 40, 340, 56))
			draw_line(Vector2(c.x + 160, c.y + 60), Vector2(c.x + 330, c.y + 44), Color("6b4a2f"), 24.0, true)
			var up := sin(clampf(_turn_t / 0.6, 0.0, 1.0) * PI) * 130.0
			var tone := Color("f6e6b8").lerp(Color("d9962e"), minf(1.0, brown)).lerp(Color("4a2a14"), clampf((brown - 1.0) * 2.5, 0.0, 1.0))
			for i in 3:
				draw_style_box(UI.style(tone, 16, 0.0, tone.darkened(0.25), 4), Rect2(c.x - 150 + i * 102, c.y + 14 - up, 92, 30))
			if brown >= 0.75 and _turn_t <= 0.0:
				label(Vector2(c.x, c.y - 60), Words.two("Turn it! Space", "Obróć! Spacja"), 38, UI.GREEN, 400)
			for i in 5:
				draw_circle(Vector2(c.x - 90 + i * 45, c.y - 20 - fposmod(clock * 40.0 + i * 31.0, 110.0)), 9, Color(1, 1, 1, 0.35 * heat))
			var m := Rect2(a + Vector2(wide - 150, 110), Vector2(46, 370))      # how hot
			draw_style_box(UI.style(Color("8fb7d9"), 20, 0.0, UI.INK, 3), m)
			draw_rect(Rect2(m.position.x, m.end.y - m.size.y * 0.78, m.size.x, m.size.y * 0.38), Color("5fc47a"))
			draw_rect(Rect2(m.position.x, m.position.y + 12, m.size.x, m.size.y * 0.22 - 12), Color("e2574c"))
			var y := m.end.y - m.size.y * clampf(heat, 0.02, 0.98)
			draw_colored_polygon(PackedVector2Array([Vector2(m.position.x - 6, y), Vector2(m.position.x - 34, y - 16), Vector2(m.position.x - 34, y + 16)]), UI.INK)
			label(Vector2(m.get_center().x, m.end.y + 26), Words.two("Flame: %d" % fire, "Ogień: %d" % fire), 24, UI.INK, 200)
			label(a + Vector2(120, 110), "%d / 3" % turns, 36, UI.GREEN, 200)
			label(a + Vector2(wide * 0.42, high - 50), Words.two("Pani Zofia holds the hot pan. You tell her what to do!", "Gorącą patelnię trzyma pani Zofia. Ty mówisz, co robić!"), 22, UI.INK, 640)
