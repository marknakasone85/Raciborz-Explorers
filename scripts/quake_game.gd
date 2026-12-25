extends "res://scripts/puzzle.gd"
## Reading the seismograph, in the observatory (asked). 1: what made this wiggle? An earthquake, a lorry, a jolt in a mine, or the waves of the Baltic? 2: how far away was it: the seconds between the first small tremor and the great one, times
## eight, are kilometres. 3: where was it? Three stations know how far off it was; a click says how far your guess is from each.

const KINDS := [["An earthquake far away", "Dalekie trzęsienie ziemi"], ["A lorry in the street", "Ciężarówka na ulicy"], ["A jolt in a coal mine", "Wstrząs w kopalni"], ["The waves of the Baltic", "Fale Bałtyku"]]
const LOOKS := [["small first, then big, then a long tail", "najpierw słabo, potem mocno i długi ogon"], ["grows, then fades, quick and even", "narasta i cichnie, szybko i równo"], ["one sudden jerk, soon over", "jedno nagłe szarpnięcie i koniec"], ["slow, gentle, always the same", "powoli, łagodnie, ciągle tak samo"]]
var kind := 0
var round_ := 0
var right := 0
var trace: PackedFloat32Array = []
var draw_t := 0.0
var answers: Array = []
var picked := -1
var _told_t := 0.0
var gap := 5                              # seconds between the two waves
var first := 6.0
var stations: Array = []                  # [name, where on the board, how far (km)]
var spot := Vector2()
var guesses: Array = []
const KM := 0.5                           # kilometres in a point of the board
const TRIES := 9


func fresh() -> void:
	id = "jerzy"
	round_ = 0
	right = 0
	_next()


func rounds() -> int:
	return 4 if level < 3 else 3


func _next() -> void:
	picked = -1
	draw_t = 0.0
	match level:
		1:
			task = ["Watch the needle: what was that?", "Patrz na igłę: co to było?"]
			var was := kind
			while kind == was:
				kind = rng.randi() % 4
			answers = range(4)
		2:
			gap = rng.randi_range(4, 15)
			first = float(rng.randi_range(4, 9))
			kind = 0
			task = ["How many seconds between the first tremor and the great one? Times 8, that's kilometres.", "Ile sekund minęło od pierwszego drżenia do wielkiego? Razy 8 i masz kilometry."]
			answers = [gap * 8]
			for d: int in [8, -8, 16, -16, 24]:
				if answers.size() < 4 and gap * 8 + d > 0 and rng.randf() < 0.75 or answers.size() < 4 and d == 24:
					answers.append(gap * 8 + d)
			answers.sort()
		3:
			task = ["Where was it? Click the map: the numbers must fit at all three stations.", "Gdzie to było? Klikaj mapę: liczby muszą się zgadzać na wszystkich trzech stacjach."]
			spot = Vector2(rng.randf_range(180, 640), rng.randf_range(110, 470))
			stations = [["Racibórz", Vector2(rng.randf_range(100, 260), rng.randf_range(300, 480)), 0], ["Ojców", Vector2(rng.randf_range(520, 700), rng.randf_range(330, 500)), 0], ["Książ", Vector2(rng.randf_range(160, 460), rng.randf_range(70, 180)), 0]]
			for s: Array in stations:
				s[2] = roundi(s[1].distance_to(spot) * KM)
			guesses.clear()
	_trace()


func _trace() -> void:
	trace.resize(420)
	for i in 420:
		var s := i / 420.0 * 30.0                                     # seconds
		var v := rng.randf_range(-0.02, 0.02)
		match kind:
			0:
				var b := first + gap if level == 2 else 14.0
				var a := first if level == 2 else 7.0
				if s > a:
					v += 0.20 * sin(s * 13.0) * exp(-(s - a) * 0.10) * (0.7 + 0.5 * rng.randf())
				if s > b:
					v += 0.95 * sin(s * 6.5) * exp(-(s - b) * 0.17) * (0.7 + 0.4 * rng.randf())
			1: v += 0.42 * exp(-pow((s - 15.0) / 5.5, 2.0)) * sin(s * 21.0) * (0.8 + 0.3 * rng.randf())
			2:
				if s > 11.0:
					v += 1.0 * exp(-(s - 11.0) * 0.95) * cos((s - 11.0) * 9.0)
			3: v += 0.24 * sin(s * 1.7) + 0.08 * sin(s * 2.3 + 1.0)
		trace[i] = clampf(v, -1.0, 1.0)


func answer(i: int) -> void:
	if picked >= 0 or i < 0 or i >= answers.size() or level == 3:
		return
	picked = i
	var ok: bool = answers[i] == (kind if level == 1 else gap * 8)
	right += int(ok)
	Sfx.near("coin" if ok else "thunk")
	_told_t = 1.7


func guess(p: Vector2) -> void:
	if picked >= 0:
		return
	guesses.append(p)
	Sfx.near("tick")
	if p.distance_to(spot) < 26.0 or stations.all(func(s: Array) -> bool: return _fits(s, p)):          # (all three green: that's what the card promises)
		picked = 1
		right += 1
		Sfx.near("coin")
		_told_t = 1.8
	elif guesses.size() >= TRIES:
		picked = 0
		Sfx.near("thunk")
		_told_t = 2.4


## Is this place as far from the station as it says? (written in green then)
func _fits(s: Array, p: Vector2) -> bool:
	return absi(roundi(p.distance_to(s[1]) * KM) - int(s[2])) <= 8


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(40 + (i % 2) * ((wide - 80) * 0.5 + 6), 366 + (i / 2) * 108), Vector2((wide - 80) * 0.5 - 6, 96)) if level == 1 else Rect2(Vector2(60 + i * 220, 410), Vector2(200, 110))


func click(p: Vector2, _right: bool) -> void:
	if level == 3:
		if Rect2(30, 24, 720, high - 48).has_point(p):
			guess(p)
		return
	for i in answers.size():
		if _spot(i).has_point(p):
			answer(i)


func _input(e: InputEvent) -> void:
	if not over and level < 3 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func tip() -> void:
	match level:
		1: task = ["This one: %s." % LOOKS[kind][0], "Ten zapis: %s." % LOOKS[kind][1]]
		2: task = ["Count the seconds between the two lines: %d. Now times 8!" % gap, "Policz sekundy między kreskami: %d. Teraz razy 8!" % gap]
		3: task = ["Too far from one station? Move towards it, and keep the others the same.", "Za daleko od jednej stacji? Przesuń się w jej stronę, a od innych trzymaj tę samą odległość."]


func step(dt: float) -> void:
	draw_t += dt
	if picked >= 0:
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < rounds():
				_next()
			elif right >= rounds() - 1:
				win(["%d of %d!" % [right, rounds()], "%d z %d!" % [right, rounds()]], [["", ""], ["The observatory in Racibórz has been listening to the Earth since 1929. The first machines drew their lines on smoked paper.", "Obserwatorium w Raciborzu słucha Ziemi od 1929 roku. Pierwsze aparaty rysowały linie na okopconym papierze."], ["The quick waves arrive first and do little harm. The strong ones come later: the further away, the later.", "Szybkie fale przychodzą pierwsze i są słabe. Te mocne docierają później: im dalej, tym później."], ["One station knows only how far away it was. With three there's just one place left: that's how earthquakes are found all over the world.", "Jedna stacja wie tylko, jak daleko to było. Przy trzech zostaje jedno miejsce: tak znajduje się trzęsienia na całym świecie."]][level])
			else:
				lose(["%d of %d" % [right, rounds()], "%d z %d" % [right, rounds()]], ["You need %d. \"A tip\" tells you what to look for." % (rounds() - 1), "Potrzeba %d. „Podpowiedź” powie ci, na co patrzeć." % (rounds() - 1)])


func paint(r: Rect2) -> void:
	var a := r.position
	label(a + Vector2(wide - 110, 34), "✓ %d   %d / %d" % [right, mini(round_ + 1, rounds()), rounds()], 22, UI.GREEN, 200)
	if level == 3:
		_map(a)
		return
	var f := Rect2(a + Vector2(30, 56), Vector2(wide - 60, 290))
	draw_style_box(UI.style(Color("fffdf4"), 8, 0.0, Color("8a6a43"), 4), f)
	for i in 31:
		var x := f.position.x + f.size.x * i / 30.0
		draw_line(Vector2(x, f.position.y + 4), Vector2(x, f.end.y - 4), Color(0.85, 0.45, 0.4, 0.45 if i % 5 == 0 else 0.18), 2.0 if i % 5 == 0 else 1.0)
		if i % 5 == 0 and i > 0 and i < 30:
			label(Vector2(x, f.end.y - 14), "%d s" % i, 16, Color(0.6, 0.3, 0.25), 60)
	var n := clampi(int(draw_t / (3.2 if level == 1 else 1.8) * 420.0), 2, 420)
	var pts := PackedVector2Array()
	for i in n:
		pts.append(Vector2(f.position.x + f.size.x * i / 420.0, f.get_center().y - trace[i] * 118.0))
	draw_polyline(pts, UI.INK, 2.5, true)
	var tip_: Vector2 = pts[-1]
	draw_line(tip_, tip_ + Vector2(60, -90), Color("7a7f88"), 5.0, true)
	draw_circle(tip_, 6, UI.RED)
	if level == 2 and n >= 420:
		for q: float in [first, first + gap]:
			var x := f.position.x + f.size.x * q / 30.0
			draw_line(Vector2(x, f.position.y + 6), Vector2(x, f.end.y - 28), UI.RED, 3.0)
	for i in answers.size():
		var q := _spot(i)
		q.position += a
		var good: bool = answers[i] == (kind if level == 1 else gap * 8)
		var col := UI.SKY
		if picked >= 0:
			col = UI.GREEN if good else (UI.RED if i == picked else Color(0.6, 0.62, 0.66))
		draw_style_box(UI.style(col, 18, 0.0, Color.WHITE, 3), q)
		if level == 1:
			label(q.get_center() - Vector2(0, 14), "%d.  %s" % [i + 1, Words.pick(KINDS[answers[i]])], 25, Color.WHITE, q.size.x - 20)
			label(q.get_center() + Vector2(0, 20), Words.pick(LOOKS[answers[i]]), 18, Color(1, 1, 1, 0.85), q.size.x - 20)
		else:
			label(q.get_center(), "%d km" % answers[i], 38, Color.WHITE, q.size.x)


func _map(a: Vector2) -> void:
	var f := Rect2(a + Vector2(30, 24), Vector2(720, high - 48))
	draw_style_box(UI.style(Color("cfe3b8"), 12, 0.0, Color("8a6a43"), 4), f)
	for i in 5:                                                       # hills to the south, a river
		draw_colored_polygon(PackedVector2Array([Vector2(f.position.x + 70 + i * 122, f.end.y - 6), Vector2(f.position.x + 130 + i * 122, f.end.y - 66), Vector2(f.position.x + 194 + i * 122, f.end.y - 6)]), Color("a9b98a"))
	var river := PackedVector2Array()
	for i in 20:
		river.append(f.position + Vector2(60 + i * 24 + 20 * sin(i * 0.8), f.size.y - 20 - i * 26.5))
	draw_polyline(river, Color("6aa9d8"), 8.0, true)
	var last: Vector2 = guesses[-1] if not guesses.is_empty() else Vector2.INF
	for s: Array in stations:
		var c: Vector2 = a + s[1]
		if picked >= 0:
			draw_arc(c, s[2] / KM, 0, TAU, 90, Color(0.85, 0.2, 0.15, 0.6), 3.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 12), c + Vector2(15, 12), c + Vector2(0, -17)]), UI.RED)
		label(c + Vector2(0, 28), s[0], 19, UI.INK, 160)
	for i in guesses.size():
		var c: Vector2 = a + guesses[i]
		var new_ := i == guesses.size() - 1
		draw_line(c - Vector2(9, 9), c + Vector2(9, 9), UI.INK if new_ else Color(0.3, 0.3, 0.3, 0.4), 4.0)
		draw_line(c - Vector2(9, -9), c + Vector2(9, -9), UI.INK if new_ else Color(0.3, 0.3, 0.3, 0.4), 4.0)
	if last != Vector2.INF and picked < 0:
		for s: Array in stations:
			draw_line(a + last, a + s[1], Color(0.1, 0.1, 0.2, 0.35), 2.0)
	if picked >= 0:
		draw_circle(a + spot, 15, UI.GOLD)
		draw_arc(a + spot, 24 + 6 * sin(t * 8.0), 0, TAU, 30, UI.RED, 4.0, true)
	label(a + Vector2(860, 84), Words.two("How far away?", "Jak daleko?"), 22, UI.RED, 220)
	for i in 3:
		var s: Array = stations[i]
		var y := a.y + 128 + i * 112
		draw_style_box(UI.style(Color.WHITE, 14, 0.0, Color("c9a35c"), 3), Rect2(a.x + 766, y - 22, 194, 100))
		label(Vector2(a.x + 863, y), s[0], 20, UI.INK, 180)
		label(Vector2(a.x + 863, y + 28), "%d km" % s[2], 27, UI.RED, 180)
		if last != Vector2.INF:
			var d := roundi(last.distance_to(s[1]) * KM)
			label(Vector2(a.x + 863, y + 60), Words.two("yours: %d" % d, "twoje: %d" % d), 21, UI.GREEN if _fits(s, last) else UI.INK, 180)
	label(a + Vector2(863, 480), Words.two("Tries left: %d" % (TRIES - guesses.size()), "Zostało prób: %d" % (TRIES - guesses.size())), 20, UI.INK, 200)
