extends "res://scripts/puzzle.gd"
## Counting birds from the hide over the lakes (asked: "some other stuff with animals"): a flock flies past for a few seconds, then you say how many. 1: all of them. 2: only the swans. 3: quicker, and it asks how many flew which way.

const KINDS := {"swan": [["swans", "łabędzi"], Color(0.97, 0.97, 0.96)], "duck": [["ducks", "kaczek"], Color(0.42, 0.34, 0.26)], "stork": [["storks", "bocianów"], Color(0.93, 0.93, 0.92)]}
var flock: Array = []                      # [kind, start, way (1 right, -1 left), speed, size, beat]
var round_ := 0
var right := 0
var phase := "look"                       # look, ask, told
var clock := 0.0
var secs := 5.0
var question := ["", ""]
var number := 0
var answers: Array = []
var _told_t := 0.0
var _was := -1


func fresh() -> void:
	id = "kasia"
	free_tips = true
	round_ = 0
	right = 0
	_flock()


func _flock() -> void:
	flock.clear()
	phase = "look"
	clock = -1.0
	secs = [0.0, 6.0, 6.0, 4.6][level]
	var n := rng.randi_range([0, 4, 7, 7][level] + round_, [0, 7, 11, 11][level] + round_)
	for i in n:
		var kind: String = "swan" if level == 1 else (["swan", "duck", "stork"][rng.randi() % 3] if level == 2 else "duck")
		var way := 1 if level < 3 else (1 if rng.randf() < 0.5 else -1)
		flock.append([kind, Vector2(rng.randf_range(-0.42, 0.10), 0.12 + 0.62 * (i + rng.randf() * 0.7) / n), way, rng.randf_range(0.92, 1.08), rng.randf_range(0.9, 1.15) * (1.0 if kind != "duck" else 0.72), rng.randf() * TAU])
	var count := func(f: Callable) -> int: return flock.filter(f).size()
	match level:
		1:
			number = n
			question = ["How many birds were there?", "Ile było ptaków?"]
		2:
			number = count.call(func(q: Array) -> bool: return q[0] == "swan")
			question = ["How many swans? (White, with a long neck and no red.)", "Ile było łabędzi? (Białe, z długą szyją, bez czerwonego.)"]
		3:
			var w := 1 if rng.randf() < 0.5 else -1
			number = count.call(func(q: Array) -> bool: return q[2] == w)
			question = ["How many flew to the RIGHT?", "Ile poleciało w PRAWO?"] if w == 1 else ["How many flew to the LEFT?", "Ile poleciało w LEWO?"]
	task = [["", ""], ["Count the birds! They're only here for a moment.", "Policz ptaki! Zaraz odlecą."], ["Count only the SWANS. Not the ducks, not the storks.", "Policz tylko ŁABĘDZIE. Bez kaczek i bez bocianów."], ["Count how many fly left and how many fly right.", "Policz, ile leci w lewo, a ile w prawo."]][level]
	var a := number - rng.randi_range(0, mini(3, number))               # (the right one can be any of the four)
	answers = range(a, a + 4)


func answer(i: int) -> void:
	if phase != "ask" or i < 0 or i >= answers.size():
		return
	_was = i
	var ok: bool = answers[i] == number
	right += int(ok)
	Sfx.near("coin" if ok else "thunk")
	phase = "told"
	_told_t = 1.8


func click(p: Vector2, _right: bool) -> void:
	for i in answers.size():
		if _spot(i).has_point(p):
			answer(i)


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(wide * 0.5 - 330 + i * 170, 330), Vector2(150, 120))


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func tip() -> void:
	task = ["Don't count one by one: see them in groups of two or three.", "Nie licz po jednym: patrz na grupki po dwa albo trzy."]


func step(dt: float) -> void:
	clock += dt
	if phase == "look" and clock > secs:
		phase = "ask"
		task = question
		Sfx.read(Words.pick(question))
	elif phase == "told":
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < 4:
				_flock()
			elif right >= 3:
				win(["%d of 4 right!" % right, "Dobrze: %d z 4!" % right], [["", ""], ["People who study birds count them just like that, every winter, all over Europe on the same weekend.", "Tak właśnie liczy się ptaki wodne: co roku zimą, w całej Europie, w ten sam weekend."], ["A swan can weigh more than ten kilograms. It's one of the heaviest birds that can fly.", "Łabędź może ważyć ponad dziesięć kilogramów. To jeden z najcięższych ptaków, które potrafią latać."], ["Ducks often fly in a line or in the shape of a V: whoever's behind has less wind.", "Kaczki często lecą w rzędzie albo w kluczu: temu z tyłu lżej jest lecieć pod wiatr."]][level])
			else:
				lose(["%d of 4" % right, "Dobrze: %d z 4" % right], ["You need three. Look at the middle, and count in little groups.", "Potrzeba trzech. Patrz na środek i licz małymi grupkami."])


func paint(r: Rect2) -> void:
	var a := r.position
	var v := Rect2(a + Vector2(12, 12), Vector2(wide - 24, high - 24))
	draw_rect(v, Color("a9d4ee"))
	draw_rect(Rect2(v.position.x, v.end.y - 130, v.size.x, 130), Color("5f9ec4"))
	for i in 24:                                                     # reeds along the water
		var x := v.position.x + 10 + i * v.size.x / 24.0 + 7 * sin(i * 3.0)
		draw_line(Vector2(x, v.end.y), Vector2(x + 6 * sin(t + i), v.end.y - 70 - 26 * fposmod(i * 0.37, 1.0)), Color("6d8a3c"), 4.0)
	for i in 4:
		draw_circle(v.position + Vector2(120 + i * 230, 60 + 20 * sin(i * 2.0)), 34, Color(1, 1, 1, 0.65))
		draw_circle(v.position + Vector2(156 + i * 230, 66 + 20 * sin(i * 2.0)), 26, Color(1, 1, 1, 0.65))
	if phase == "look":
		if clock < 0.0:
			label(v.get_center(), Words.two("Look!", "Patrz!"), 70, UI.GOLD, 400)
		for q: Array in flock:
			var k := clock / secs * 1.55 * float(q[3])
			var x: float = q[1].x + k
			if q[2] < 0:
				x = 1.0 - x
			if x > 0.05 and x < 0.95:
				_bird(Vector2(v.position.x + v.size.x * x, v.position.y + 20 + (v.size.y - 170) * q[1].y + 5.0 * sin(t * 3.0 + q[5])), q[0], q[4] * 1.25, q[2], sin(t * (9.0 if q[0] == "duck" else 5.0) + q[5]))
	else:
		label(a + Vector2(wide * 0.5, 210), Words.pick(question), 34, UI.INK, wide - 80)
		for i in answers.size():
			var q := _spot(i)
			q.position += a
			var col := UI.SKY
			if phase == "told":
				col = UI.GREEN if answers[i] == number else (UI.RED if i == _was else Color(0.6, 0.62, 0.66))
			draw_style_box(UI.style(col, 20, 0.0, Color.WHITE, 4), q)
			label(q.get_center(), str(answers[i]), 56, Color.WHITE, 140)
	label(a + Vector2(130, 44), Words.two("Round %d of 4" % (mini(round_, 3) + 1), "Runda %d z 4" % (mini(round_, 3) + 1)), 24, UI.INK, 240)
	label(a + Vector2(wide - 110, 44), "✓ %d" % right, 28, UI.GREEN, 160)


## A bird from the side, flying: flap from -1 to 1
func _bird(c: Vector2, kind: String, s: float, way: int, flap: float) -> void:
	var col: Color = KINDS[kind][1]
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x * way, y) * s
	var line := Color(0.18, 0.20, 0.25, 0.55)
	var body := PackedVector2Array()
	for i in 16:
		var g := TAU * i / 16.0
		body.append(P.call(cos(g) * 26.0, sin(g) * 9.5))
	draw_colored_polygon(body, col)
	draw_colored_polygon(PackedVector2Array([P.call(-22, -4), P.call(-40, 0), P.call(-22, 5)]), Color(0.1, 0.1, 0.12) if kind == "stork" else col.darkened(0.12))
	var long: float = {"swan": 40.0, "duck": 15.0, "stork": 30.0}[kind]
	draw_line(P.call(20, -2), P.call(24 + long, -5), col, 6.5 * s, true)
	draw_circle(P.call(26 + long, -6), 6.5 * s, col if kind != "duck" else Color(0.10, 0.40, 0.24))
	draw_line(P.call(30 + long, -5), P.call((40 if kind != "stork" else 52) + long, -3), Color(0.94, 0.50, 0.12) if kind != "stork" else Color(0.86, 0.18, 0.12), 4.0 * s, true)
	draw_circle(P.call(28 + long, -8), 1.6 * s, Color(0.05, 0.05, 0.08))
	if kind == "stork":
		draw_line(P.call(-20, 3), P.call(-58, 7), Color(0.86, 0.18, 0.12), 3.0 * s, true)
	var up := -flap * 40.0
	if absf(up) < 9.0:                                              # (edge on: nothing but a line)
		draw_line(P.call(12, -4), P.call(-20, up * 0.7 - 3), col.darkened(0.12), 6.0 * s, true)
		return
	var wing := PackedVector2Array([P.call(12, -4), P.call(4, up * 0.7 - 6), P.call(-14, up - 4), P.call(-20, up * 0.7), P.call(-12, -2)])
	draw_colored_polygon(wing, col.darkened(0.10))
	if kind == "stork":
		draw_colored_polygon(PackedVector2Array([P.call(-4, up * 0.85 - 5), P.call(-14, up - 4), P.call(-20, up * 0.7), P.call(-12, up * 0.35)]), Color(0.1, 0.1, 0.12))
	wing.append(wing[0])
	draw_polyline(wing, line, 1.5, true)
