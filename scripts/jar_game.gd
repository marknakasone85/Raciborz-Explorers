extends "res://scripts/puzzle.gd"
## Into jars, with Pani Jadzia (asked: canning): she's up the ladder and throws, you catch. Only what's ripe and whole goes in; what's rotten spoils the jar. Then the sugar has to be right (a sum), and the boiling water is her business.
## What there is depends on the month (KINDS). The jars stand in your pantry: for swapping at the market, and the first of a kind for your shelf.
const KINDS := {
	"applejam": {"name": ["apple jam", "dżem jabłkowy"], "fruit": ["apples", "jabłka"], "col": Color("d8433a"), "months": [1, 2, 3, 4, 12], "with": ["sugar", "cukru"]},
	"rhubarb": {"name": ["rhubarb compote", "kompot z rabarbaru"], "fruit": ["rhubarb", "rabarbar"], "col": Color("d9596a"), "months": [5], "with": ["sugar", "cukru"]},
	"jam": {"name": ["strawberry jam", "dżem truskawkowy"], "fruit": ["strawberries", "truskawki"], "col": Color("e0342f"), "months": [6], "with": ["sugar", "cukru"]},
	"cherries": {"name": ["cherries", "wiśnie"], "fruit": ["cherries", "wiśnie"], "col": Color("a3142e"), "months": [7], "with": ["sugar", "cukru"]},
	"cucumbers": {"name": ["pickled cucumbers", "ogórki kiszone"], "fruit": ["cucumbers", "ogórki"], "col": Color("5f9a3c"), "months": [8], "with": ["salt", "soli"]},
	"plums": {"name": ["plums in syrup", "śliwki w syropie"], "fruit": ["plums", "śliwki"], "col": Color("5b3f8c"), "months": [9], "with": ["sugar", "cukru"]},
	"pears": {"name": ["pears", "gruszki"], "fruit": ["pears", "gruszki"], "col": Color("c9b93f"), "months": [10], "with": ["sugar", "cukru"]},
	"sauerkraut": {"name": ["sauerkraut", "kapusta kiszona"], "fruit": ["cabbages", "kapusty"], "col": Color("a9c98a"), "months": [11], "with": ["salt", "soli"]},
}
const JARS := [3, 4, 5]
const FULL := 4
const SPOONS := [2, 3, 6]
var kind := "applejam"
var basket := 0.5
var jars: Array = []                       # how many are in each
var fly: Array = []                        # [what: good, bad, leaf, wasp; where; how fast; turning; angle]
var stage := 0
var sum: Array = []
var answers: Array = []
var _next := 0.0
var _said: Array = ["", ""]
var _said_t := 0.0
var _lost := 0
var _wrong := 0
var _mouse := false
var _last := Vector2.ZERO
var _sting := 0.0
var _arm := 0.0


static func of_month(m: int) -> String:
	for k: String in KINDS:
		if m in KINDS[k]["months"]:
			return k
	return "applejam"


func fresh() -> void:
	id = "jadzia"
	free_tips = true
	kind = of_month(int(preload("res://scripts/data/year.gd").at(town.life.day)[0])) if town else "applejam"
	stage = 0
	jars = range(JARS[level - 1]).map(func(_i: int) -> int: return 0)
	fly.clear()
	_next = 0.6
	_lost = 0
	_wrong = 0
	basket = 0.5
	var f: Array = KINDS[kind]["fruit"]
	task = ["Catch the %s! Only good ones: a rotten one spoils the jar. Mouse, or A and D." % f[0], "Łap owoce do słoików! Tylko dobre: zgniłe psują cały słoik. Myszka albo A i D."] if not kind in ["cucumbers", "sauerkraut"] else ["Catch the %s! Only good ones: a rotten one spoils the jar. Mouse, or A and D." % f[0], "Łap %s! Tylko dobre: zgniłe psują cały słoik. Myszka albo A i D." % f[1]]


func jar() -> int:                                                       # the one that's being filled
	for i in jars.size():
		if jars[i] < FULL:
			return i
	return -1


func _throw() -> void:
	var r := rng.randf()
	var what := "good"
	if r < [0.18, 0.26, 0.32][level - 1]:
		what = "bad"
	elif r < [0.24, 0.36, 0.44][level - 1]:
		what = "leaf" if level < 2 or rng.randf() < 0.45 else "wasp"
	var to := rng.randf_range(0.14, 0.94)
	var secs: float = [2.5, 2.1, 1.8][level - 1] * rng.randf_range(0.9, 1.15)
	fly.append([what, Vector2(118, 150), to * wide, secs, 0.0, rng.randf_range(-4, 4)])
	_arm = 0.25


## Where a thing is after k of its way: thrown up in a bow, then down
func path(q: Array, k: float) -> Vector2:
	var x := lerpf(118.0, q[2], minf(1.0, k * 1.5) if q[0] != "leaf" else k)
	var y := 150.0 - 330.0 * k + 640.0 * k * k
	if q[0] in ["leaf", "wasp"]:
		x += sin(k * 11.0) * 34.0
	return Vector2(x, y)


func step(dt: float) -> void:
	_said_t -= dt
	_sting = maxf(0.0, _sting - dt)
	_arm = maxf(0.0, _arm - dt)
	if stage != 0:
		return
	if has_meta("to"):
		basket = move_toward(basket, get_meta("to"), dt * 1.3)
	else:
		var m := get_local_mouse_position()
		if m.distance_to(_last) > 1.5:
			_mouse = true
		_last = m
		var k := float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		if k != 0.0:
			_mouse = false
			basket += k * dt * 1.05
		elif _mouse:
			basket = lerpf(basket, (m.x - board.position.x) / wide, minf(1.0, dt * (16.0 if _sting <= 0.0 else 2.0)))
	basket = clampf(basket, 0.09, 0.95)
	_next -= dt
	if _next <= 0.0:
		_next = [1.05, 0.82, 0.66][level - 1] * rng.randf_range(0.8, 1.25)
		_throw()
	for q: Array in fly.duplicate():
		var was := path(q, q[4]).y
		q[4] += dt / float(q[3])
		var p := path(q, q[4])
		if was < 446.0 and p.y >= 446.0 and absf(p.x - basket * wide) < 74.0:
			fly.erase(q)
			_caught(q[0])
		elif p.y > 560.0:
			fly.erase(q)
			_lost += int(q[0] == "good")


func _caught(what: String) -> void:
	var j := jar()
	match what:
		"good":
			jars[j] += 1
			Sfx.near("tick")
			if jars[j] == FULL:
				Sfx.near("coin", -6.0)
				_say("One jar full!", "Słoik pełny!")
			if jar() < 0:
				_sugar()
		"bad":
			jars[j] = 0
			Sfx.near("thunk")
			_say("Rotten! Rinse the jar, begin it again.", "Zgniłe! Słoik trzeba umyć i napełnić od nowa.")
		"leaf":
			_say("Only a leaf.", "To tylko liść.")
		"wasp":
			_sting = 1.6
			Sfx.near("thunk", -8.0)
			_say("A wasp! Slowly, slowly...", "Osa! Powoli, spokojnie...")


func _say(en: String, pl: String) -> void:
	_said = [en, pl]
	_said_t = 1.8


func _sugar() -> void:
	stage = 1
	fly.clear()
	var n := jars.size()
	var s: int = SPOONS[level - 1]
	var what: Array = KINDS[kind]["with"]
	var right := n * s
	if level == 3:
		right = n * s / 2
		task = ["%d jars, and half of %d spoons of %s in each. How many spoons is that?" % [n, s, what[0]], "Słoików jest %d, a do każdego idzie połowa z %d łyżek %s. Ile to łyżek?" % [n, s, what[1]]]
	else:
		task = ["%d jars, %d spoons of %s in each. How many spoons is that?" % [n, s, what[0]], "Słoiki: %d. Do każdego %d łyżki %s. Ile to razem łyżek?" % [n, s, what[1]]]
	answers = [right, right + (n if level != 1 else 2), right - (1 if level == 1 else n - 2)]
	mix(answers)
	sum = [right]
	Sfx.read(Words.pick(task))


func _button(i: int) -> Rect2:
	return Rect2(wide * 0.5 - 290 + i * 200, 400, 180, 96)


func click(p: Vector2, _right: bool) -> void:
	if stage == 1:
		for i in 3:
			if _button(i).has_point(p):
				answer(i)


func _input(e: InputEvent) -> void:
	if not over and stage == 1 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_1, KEY_2, KEY_3]:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func answer(i: int) -> void:
	if answers[i] != sum[0]:
		_wrong += 1
		Sfx.near("thunk")
		_say("Count again: one jar after another.", "Policz jeszcze raz, słoik po słoiku.")
		return
	stage = 2
	var got: int = town.makers.jars_made(kind, level)
	var n: Array = KINDS[kind]["name"]
	var mine: Array = ["%d for you, for your pantry: swap them at the market!" % got, "Dla ciebie do spiżarni: %d. Słoiki można wymienić na targu!" % got] if got > 1 else (["One's for you: jars can be swapped at the market!", "Dla ciebie do spiżarni: 1. Słoiki można wymienić na targu!"] if got == 1 else ["Your pantry's had six jars today already: these are for the neighbours.", "Sześć słoików na dziś już masz, więc te są dla sąsiadów."])
	win(["%d jars: %s!" % [jars.size(), n[0]], "Słoiki gotowe: %s!" % n[1]], ["Pani Jadzia does the boiling water. When the jars cool, the lids go \"click\": the air inside shrinks and pulls them shut. " + mine[0],
		"Wrzątkiem zajmuje się pani Jadzia. Gdy słoiki stygną, wieczka robią „klik”: powietrze w środku się kurczy i je przyciąga. " + mine[1]])


func tip() -> void:
	if stage == 0:
		task = ["Stand under the good ones, and step aside from the brown ones. The rest of the time wait in the middle.", "Stój pod dobrymi, a przed brązowymi uciekaj. A poza tym czekaj na środku."]
	else:
		task = ["%s = ?" % " + ".join(jars.map(func(_q: int) -> String: return str(int(sum[0]) / jars.size())))].map(func(s: String) -> String: return s) + ["%s = ?" % " + ".join(jars.map(func(_q: int) -> String: return str(int(sum[0]) / jars.size())))]


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(8, 8), Vector2(wide - 16, 430)), Color("cbe5f0"))
	draw_rect(Rect2(o + Vector2(8, 430), Vector2(wide - 16, high - 438)), Color("8fb56a"))
	for i in 9:                                                          # a fence, beans on poles, a hut
		draw_style_box(UI.style(Color("e9e2cf"), 6, 0.0), Rect2(o + Vector2(300 + i * 74, 372), Vector2(26, 74)))
	draw_rect(Rect2(o + Vector2(290, 392), Vector2(660, 10)), Color("e9e2cf"))
	draw_rect(Rect2(o + Vector2(790, 250), Vector2(140, 150)), Color("9c6b45"))
	draw_colored_polygon(PackedVector2Array([o + Vector2(774, 254), o + Vector2(860, 190), o + Vector2(946, 254)]), Color("b4483a"))
	draw_rect(Rect2(o + Vector2(840, 310), Vector2(44, 90)), Color("5a3d28"))
	draw_line(o + Vector2(66, 520), o + Vector2(66, 60), Color("7a5634"), 34.0)       # the tree and the ladder
	for q: Vector2 in [Vector2(40, 70), Vector2(110, 50), Vector2(80, 110), Vector2(150, 96), Vector2(24, 124)]:
		draw_circle(o + q + Vector2(6, 6), 58, Color("5d9345") if town == null or not int(preload("res://scripts/data/year.gd").at(town.life.day)[0]) in [1, 2, 3, 11, 12] else Color(1, 1, 1, 0.55))
	for e: float in [96.0, 136.0]:
		draw_line(o + Vector2(e, 520), o + Vector2(e, 190), Color("b98a55"), 7.0)
	for i in 6:
		draw_line(o + Vector2(96, 230 + i * 50), o + Vector2(136, 230 + i * 50), Color("b98a55"), 6.0)
	_jadzia(o + Vector2(116, 196))
	for i in jars.size():
		_jar(o + Vector2(wide * 0.5 - (jars.size() - 1) * 62 + i * 124, 500 if stage == 0 else 200), jars[i], i == jar())
	if stage == 0:
		for q: Array in fly:
			_thing(o + path(q, q[4]), q[0], t * float(q[5]))
		_basket(o + Vector2(basket * wide, 446))
	else:
		for i in 3:
			if i < answers.size():
				var b := _button(i)
				draw_style_box(UI.style(UI.SKY, 20, 0.0, Color.WHITE, 4), Rect2(o + b.position, b.size))
				label(o + b.get_center(), str(answers[i]), 46, Color.WHITE, 170)
	if _said_t > 0.0:
		draw_style_box(UI.style(UI.PAPER, 16, 0.0, UI.GOLD, 4), Rect2(o + Vector2(wide * 0.5 - 260, 24), Vector2(520, 54)))
		label(o + Vector2(wide * 0.5, 50), Words.pick(_said), 24, UI.INK, 500)


func _jadzia(p: Vector2) -> void:
	draw_style_box(UI.style(Color("4b78b8"), 18, 0.0, UI.INK, 3), Rect2(p + Vector2(-30, -22), Vector2(60, 84)))
	draw_style_box(UI.style(Color("f4f1e8"), 10, 0.0), Rect2(p + Vector2(-20, 4), Vector2(40, 54)))
	draw_circle(p + Vector2(0, -44), 25, Color("eabf9a"))
	draw_arc(p + Vector2(0, -48), 22, PI, TAU, 18, UI.RED, 15.0)
	for e: float in [-8.0, 8.0]:
		draw_circle(p + Vector2(e, -42), 3, UI.INK)
	draw_arc(p + Vector2(0, -36), 8, 0.3, PI - 0.3, 10, Color("a3483c"), 3.0)
	var up := -1.2 if _arm > 0.0 else 0.4
	draw_line(p + Vector2(24, -8), p + Vector2(24, -8) + Vector2.from_angle(up) * 40, Color("eabf9a"), 12.0)


func _jar(p: Vector2, n: int, lit: bool) -> void:
	var c: Color = KINDS[kind]["col"]
	draw_style_box(UI.style(Color(1, 1, 1, 0.55), 16, 0.0, UI.GOLD if lit and stage == 0 else Color("7f97a3"), 5 if lit and stage == 0 else 3), Rect2(p + Vector2(-40, -8), Vector2(80, 92)))
	if n > 0:
		draw_style_box(UI.style(Color(c, 0.85), 12, 0.0), Rect2(p + Vector2(-34, 78 - 80.0 * n / FULL), Vector2(68, 80.0 * n / FULL)))
	for i in n:
		draw_circle(p + Vector2(-17 + 34 * (i % 2), 62 - 34 * (i / 2)), 13, c.lightened(0.14))
	if n >= FULL:
		draw_style_box(UI.style(UI.RED, 6, 0.0, UI.INK, 2), Rect2(p + Vector2(-42, -22), Vector2(84, 18)))


func _basket(p: Vector2) -> void:
	var w := Color("b98a4e")
	draw_colored_polygon(PackedVector2Array([p + Vector2(-72, 0), p + Vector2(72, 0), p + Vector2(54, 48), p + Vector2(-54, 48)]), w)
	for i in 3:
		draw_line(p + Vector2(-68 + i * 6, 11 + i * 13), p + Vector2(68 - i * 6, 11 + i * 13), w.darkened(0.25), 3.0)
	for i in 8:
		draw_line(p + Vector2(-62 + i * 17.7, 2), p + Vector2(-47 + i * 13.4, 46), w.darkened(0.18), 2.5)
	draw_line(p + Vector2(-76, 0), p + Vector2(76, 0), w.lightened(0.15), 9.0)


func _thing(p: Vector2, what: String, turn: float) -> void:
	var c: Color = KINDS[kind]["col"]
	draw_set_transform(p, turn)
	match what:
		"leaf":
			draw_colored_polygon(PackedVector2Array([Vector2(-22, 0), Vector2(-6, -12), Vector2(22, 0), Vector2(-6, 12)]), Color("c98a3a"))
			draw_line(Vector2(-26, 0), Vector2(18, 0), Color("8a5a24"), 2.0)
		"wasp":
			draw_set_transform(p, 0.0)
			for e: float in [-1.0, 1.0]:
				draw_circle(Vector2(e * 9, -14 + 3 * sin(t * 60.0)), 10, Color(1, 1, 1, 0.7))
			draw_style_box(UI.style(Color("f2c02c"), 11, 0.0, UI.INK, 2), Rect2(-20, -10, 40, 21))
			for i in 3:
				draw_line(Vector2(-10 + i * 10, -9), Vector2(-10 + i * 10, 10), UI.INK, 4.5)
			draw_circle(Vector2(21, -2), 7, UI.INK)
		_:
			if what == "bad":
				c = Color("6b4a26")
			match kind:
				"cucumbers", "rhubarb":
					draw_style_box(UI.style(c, 13, 0.0, c.darkened(0.3), 3), Rect2(-32, -13, 64, 26))
				"sauerkraut":
					draw_circle(Vector2.ZERO, 28, c)
					for i in 4:
						draw_arc(Vector2(-6 + i * 4, 0), 10 + i * 5, -1.4, 1.4, 12, c.darkened(0.18), 2.5)
				"pears":
					draw_circle(Vector2(0, 7), 19, c)
					draw_circle(Vector2(0, -11), 12, c)
				_:
					draw_circle(Vector2.ZERO, 22 if kind != "cherries" else 16, c)
			if not kind in ["cucumbers", "sauerkraut", "rhubarb"]:
				draw_line(Vector2(0, -18), Vector2(5, -32), Color("6b4a26"), 4.0)
				if what == "good":
					draw_circle(Vector2(13, -28), 7, Color("5d9345"))
			if what == "good":
				draw_circle(Vector2(-7, -5), 5, c.lightened(0.45))
			else:                                                        # spots, and a worm looks out
				for q: Vector2 in [Vector2(-8, 4), Vector2(9, -4), Vector2(3, 11)]:
					draw_circle(q, 4.5, Color("3a2814"))
				draw_line(Vector2(8, -4), Vector2(20, -14), Color("b8d06a"), 6.0)
	draw_set_transform(Vector2.ZERO)
