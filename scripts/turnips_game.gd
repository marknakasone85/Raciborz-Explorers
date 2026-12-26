extends "res://scripts/puzzle.gd"
## The Turnip Counter (theatre.gd): first the legend in five pictures (level 0), then you help Emma: how many turnips are there, before Liczyrzepa's counted them one by one? 1: straight rows, so it's times tables. 2: molehills in between: all of them, take away the holes. 3: two fields, added.
## He's slow, and loses count once on the way. Four rounds, three right ones take Emma home; then comes the last picture, and where the name's from.

const TALE := [
	["High in the Karkonosze mountains lives the Mountain Spirit. He can turn into a raven, a cloud, or an old man with a stick.", "Wysoko w Karkonoszach mieszka Duch Gór. Umie zamienić się w kruka, w chmurę albo w staruszka z kijem."],
	["One day he took Princess Emma to his palace under the mountain, and wanted her to stay for ever. But Emma was homesick, and she missed Racibor.", "Pewnego dnia zabrał królewnę Emmę do swojego pałacu pod górą i chciał, żeby została tam na zawsze. Ale Emma tęskniła za domem i za Raciborem."],
	["So that she wouldn't be bored, he gave her turnips and a magic wand. Every turnip turned into somebody to talk to! But turnips wither, and her new friends withered with them.", "Żeby się nie nudziła, dał jej rzepy i czarodziejską różdżkę. Każda rzepa zamieniała się w kogoś do rozmowy! Ale rzepy więdną, a razem z nimi zwiędli nowi przyjaciele."],
	["Then Emma had an idea. \"Count all the turnips in the field for me. But exactly!\" He counted. One too many, then one too few... and he had to begin again.", "Wtedy Emma wpadła na pomysł. „Policz mi wszystkie rzepy na polu. Tylko dokładnie!” Liczył i liczył. Raz wyszło o jedną za dużo, raz o jedną za mało... i musiał zaczynać od nowa."],
	["And Emma turned one turnip into a horse and galloped away to Racibor! Ever since then people have called the spirit Liczyrzepa: the one who counts turnips.", "A Emma zamieniła jedną rzepę w konia i pogalopowała do Racibora! Od tamtej pory ludzie nazywają Ducha Gór Liczyrzepą, bo liczył rzepy."],
	["Emma and Racibor got married, and the place where they settled was called Racibórz. So the legend says. And what's true? The name really does mean \"Racibor's town\". Only nobody knows any more who Racibor was.", "Emma i Racibor wzięli ślub, a miejsce, w którym zamieszkali, nazwano Racibórz. Tak mówi legenda. A co jest prawdą? Nazwa naprawdę znaczy „gród Racibora”. Tylko nikt już nie wie, kim był Racibor."]]
var phase := "look"                       # tale, look, told, home
var page_ := 0
var fields: Array = []                    # [columns, rows, the holes {Vector2i: true}]
var number := 0
var answers: Array = []
var round_ := 0
var right := 0
var counted := 0.0
var again_at := 0                         # where he loses count
var lost := false
var _told_t := 0.0
var _was := -1
var _ok := false
var _way := 0.0
var _line: Label


func _ready() -> void:
	wide = 1060.0
	high = 610.0
	if level == 0:
		phase = "tale"
		town.life.told["turnips"] = 1
		town.life.save()
	super()
	_buttons.get_node("Again").visible = phase != "tale"
	_buttons.get_node("Tip").visible = phase != "tale"


func _process(dt: float) -> void:
	super(dt)
	if not over and phase in ["tale", "home"]:
		_words()
	elif _line:
		_line.queue_free()
		_line = null


## The words of the story: a label, so that they break where they should
func _words() -> void:
	if _line == null:
		_line = UI.text("", 24, UI.INK, wide - 196)
		_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_line.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(_line)
	_line.text = Words.pick(TALE[page_])
	_line.position = board.position + Vector2(98, high - 150)
	_line.size = Vector2(wide - 196, 112)


func fresh() -> void:
	id = "gustaw"
	free_tips = true
	if phase == "tale" or level == 0:
		phase = "tale"
		page_ = 0
		_say_page()
		return
	round_ = 0
	right = 0
	_way = 0.0
	_field()


func _say_page() -> void:
	task = ["How Racibórz got its name: a legend  (%d of 5)      Space: go on" % (page_ + 1), "Skąd się wziął Racibórz: legenda  (%d z 5)      Spacja: dalej" % (page_ + 1)]
	if page_ > 0 or t > 0.2:
		Sfx.read(Words.pick(TALE[page_]))


func _field() -> void:
	phase = "look"
	counted = 0.0
	lost = false
	fields.clear()
	var c := rng.randi_range([0, 3, 4, 3][level], [0, 6, 7, 5][level])
	var r := rng.randi_range(2 + int(level == 2), [0, 4, 5, 4][level]) + int(level == 1 and round_ > 1)
	fields.append([c, r, {}])
	if level == 2:
		for i in rng.randi_range(2, 4):
			fields[0][2][Vector2i(rng.randi() % c, rng.randi() % r)] = true
	if level == 3:
		fields.append([rng.randi_range(2, 5), rng.randi_range(2, 4), {}])
		if round_ >= 2:
			fields[1][2][Vector2i(rng.randi() % int(fields[1][0]), rng.randi() % int(fields[1][1]))] = true
	number = 0
	for f: Array in fields:
		number += int(f[0]) * int(f[1]) - (f[2] as Dictionary).size()
	again_at = rng.randi_range(int(number * 0.45), int(number * 0.8))
	var near_: Array = [number + 1, number - 1, number + c, number - c, number + r, number + 2, number - 2]
	near_ = mix(near_.filter(func(n: int) -> bool: return n > 1))
	var l := [number]
	for n: int in near_:
		if l.size() < 4 and not n in l:
			l.append(n)
	l.sort()
	answers = l
	task = [["", ""], ["How many turnips? Be quicker than Liczyrzepa!", "Ile jest rzep? Policz szybciej niż Liczyrzepa!"], ["How many turnips? The mole has eaten some!", "Ile jest rzep? Kilka zjadł kret!"], ["Two fields: how many turnips altogether?", "Dwa pola: ile jest rzep razem?"]][level]


## Seconds he takes for one turnip
func slow() -> float:
	return [1.0, 1.05, 0.85, 0.85][level]


func answer(i: int) -> void:
	if phase != "look" or i < 0 or i >= answers.size():
		return
	_was = i
	_done(answers[i] == number)


func _done(ok_: bool) -> void:
	_ok = ok_
	right += int(ok_)
	Sfx.near("hoof" if ok_ else "thunk")
	phase = "told"
	_told_t = 2.3 if ok_ else 3.4
	var f: Array = fields[0]
	var sum := "%d × %d" % [f[1], f[0]] + (" – %d" % (f[2] as Dictionary).size() if not (f[2] as Dictionary).is_empty() else "")
	if fields.size() > 1:
		f = fields[1]
		sum += " + %d × %d" % [f[1], f[0]] + (" – %d" % (f[2] as Dictionary).size() if not (f[2] as Dictionary).is_empty() else "")
	task = [("Right! " if ok_ else "Look: ") + sum + " = %d" % number, ("Dobrze! " if ok_ else "Popatrz: ") + sum + " = %d" % number]


func click(p: Vector2, _right: bool) -> void:
	if phase in ["tale", "home"]:
		_next()
		return
	for i in answers.size():
		if _spot(i).has_point(p):
			answer(i)


func _next() -> void:
	if phase == "home":
		phase = "end"
		_words_away()
		win(["Emma's home!", "Emma jest w domu!"], [["", ""], ["You didn't count one by one: rows times columns. Liczyrzepa still hasn't worked that out.", "Bez liczenia po jednej: rzędy razy kolumny. Liczyrzepa do dziś na to nie wpadł."], ["First all of them, then take away the holes: that's how clever people count seats in a cinema, too.", "Najpierw wszystkie, potem odjąć dziury: tak samo sprytnie liczy się miejsca w kinie."],
			["Two fields, two sums, one answer. Emma would give you the magic wand!", "Dwa pola, dwa działania, jeden wynik. Emma oddałaby ci czarodziejską różdżkę!"]][level])
		return
	Sfx.near("tick")
	page_ += 1
	if page_ >= 5:
		var th: Node = town.theatre
		hud.close()
		th.talk("gustaw")
		return
	_say_page()


func _words_away() -> void:
	if _line:
		_line.queue_free()
		_line = null


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(wide * 0.5 - 322 + i * 164, high - 96), Vector2(150, 78))


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey and e.pressed and not e.echo):
		return
	if phase in ["tale", "home"] and e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_F, KEY_RIGHT, KEY_D]:
		get_viewport().set_input_as_handled()
		_next()
	elif e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func tip() -> void:
	task = [["", ""], ["Count one row, then how many rows there are. Then multiply!", "Policz jeden rząd, potem ile jest rzędów. I pomnóż!"], ["Count as if there were no holes. Then take the holes away.", "Policz tak, jakby nie było dziur. Potem odejmij dziury."], ["First the left field, then the right one, then both together.", "Najpierw lewe pole, potem prawe, a na końcu razem."]][level]


func step(dt: float) -> void:
	_way = move_toward(_way, float(right) / 3.0, dt * 0.35)
	if phase == "look":
		counted += dt / slow()
		if not lost and counted >= again_at + 1.0:                        # "...or was that fourteen?"
			lost = true
			counted = -2.0
		if counted >= number + 1.0:
			_was = -1
			_done(false)
	elif phase == "told":
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < 4 and right < 3 and right + (4 - round_) >= 3:
				_field()
			elif right >= 3:
				phase = "home"
				page_ = 5
				task = ["Racibórz!      Space: go on", "Racibórz!      Spacja: dalej"]
				Sfx.near("clap")
				Sfx.read(Words.pick(TALE[5]))
			else:
				lose(["He's counted them all!", "Policzył wszystkie!"], ["He caught up with Emma's horse this time. Don't count one by one: one row, then how many rows.", "Tym razem dogonił konia Emmy. Nie licz po jednej: jeden rząd, a potem ile jest rzędów."])


# ------------------------------------------------------------------ the little stage
const RED := Color("b3232b")
func paint(r: Rect2) -> void:
	var a := r.position
	var v := Rect2(a + Vector2(14, 14), Vector2(wide - 28, high - 28))
	draw_rect(v, Color("8fc3e2"))
	draw_circle(v.position + Vector2(v.size.x - 170, 96), 34, Color("ffe08a"))
	var peaks := [[216, 250, 210], [390, 200, 250], [560, 255, 200], [800, 230, 230]]
	for q: Array in peaks:                                              # the Karkonosze, with snow on them
		var b := v.position + Vector2(q[0], 330)
		draw_colored_polygon(PackedVector2Array([b + Vector2(-q[2], 0), b + Vector2(0, -q[1]), b + Vector2(q[2], 0)]), Color("6d87a6"))
		draw_colored_polygon(PackedVector2Array([b + Vector2(-q[2] * 0.22, -q[1] * 0.78), b + Vector2(0, -q[1]), b + Vector2(q[2] * 0.22, -q[1] * 0.78), b + Vector2(q[2] * 0.08, -q[1] * 0.71), b + Vector2(-q[2] * 0.06, -q[1] * 0.80)]), Color("f2f6fa"))
	draw_rect(Rect2(v.position.x, v.position.y + 326, v.size.x, v.size.y - 326), Color("86a95a"))
	if phase in ["tale", "home"]:
		_scene(v)
		draw_style_box(UI.style(Color(UI.PAPER, 0.96), 16, 0.0, UI.GOLD, 4), Rect2(a + Vector2(76, high - 154), Vector2(wide - 152, 122)))
	else:
		_play(v)
	for e: float in [-1.0, 1.0]:                                         # curtains
		for i in 3:
			var x: Variant = v.position.x + (i * 17 if e < 0.0 else v.size.x - 17 - i * 17)
			draw_rect(Rect2(x, v.position.y, 17, v.size.y), RED.darkened(0.16 * float(i % 2)))
	for i in 17:
		draw_circle(v.position + Vector2(16 + i * (v.size.x - 32) / 16.0, 2), 34, RED.darkened(0.14 * float(i % 2)))


func _play(v: Rect2) -> void:
	var road := v.position.y + 98                                       # Emma's way, along the top
	draw_line(Vector2(v.position.x + 80, road + 26), Vector2(v.end.x - 80, road + 26), Color("e9d9a8"), 12.0)
	_castle(Vector2(v.end.x - 108, road + 24), 0.62)
	_horse(Vector2(lerpf(v.position.x + 132, v.end.x - 200, _way), road + 20 - 5.0 * absf(sin(t * 7.0)) * float(phase == "told" and _ok)), 0.62)
	var low := v.position.y + 154
	var x0 := v.position.x + 210
	var room := v.size.x - 282
	var part := room / fields.size()
	var n := 0
	var at_ := Vector2.ZERO
	for i in fields.size():
		var f: Array = fields[i]
		var s := minf(minf((part - 30.0) / float(f[0]), 318.0 / float(f[1])), 80.0)
		var o := Vector2(x0 + part * i + (part - s * f[0]) * 0.5, low + (324.0 - s * f[1]) * 0.5)
		draw_style_box(UI.style(Color("7a5634"), 14, 0.0, Color("5d3f24"), 3), Rect2(o - Vector2(8, 8), Vector2(s * f[0] + 16, s * f[1] + 16)))
		for y in int(f[1]):
			draw_line(o + Vector2(4, s * (y + 0.86)), o + Vector2(s * f[0] - 4, s * (y + 0.86)), Color("67462a"), 3.0)
			for x in int(f[0]):
				var c := o + Vector2(s * (x + 0.5), s * (y + 0.5))
				if (f[2] as Dictionary).has(Vector2i(x, y)):
					draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.34, s * 0.28), c + Vector2(-s * 0.16, -s * 0.04), c + Vector2(s * 0.12, -s * 0.06), c + Vector2(s * 0.34, s * 0.28)]), Color("4a3019"))
					continue
				n += 1
				var on: bool = phase == "look" and int(counted) == n
				_turnip(c + Vector2(0, -6.0 if on else 0.0), s * 0.36, on)
				if on:
					at_ = c
	_spirit(v.position + Vector2(112, 440), 1.0, phase == "look")
	if phase == "look":
		var s := ("%d..." % int(counted) if counted >= 1.0 else Words.two("Bother! Again: one...", "Ojej! Od nowa: raz...") if lost else Words.two("One...", "Raz..."))
		var b := Rect2(v.position + Vector2(60, 196), Vector2(150, 56))
		draw_style_box(UI.style(Color.WHITE, 18, 0.0, UI.INK, 3), b)
		draw_colored_polygon(PackedVector2Array([b.position + Vector2(50, 54), b.position + Vector2(80, 54), b.position + Vector2(58, 76)]), Color.WHITE)
		label(b.get_center(), s, 25 if counted >= 1.0 or not lost else 14, UI.INK, 144)
		if at_ != Vector2.ZERO:
			draw_arc(at_, 22, 0, TAU, 24, Color(1, 1, 1, 0.5), 3.0, true)
	for i in answers.size():
		var q := _spot(i)
		q.position += board.position
		var col := UI.SKY
		if phase == "told":
			col = UI.GREEN if answers[i] == number else (UI.RED if i == _was else Color(0.6, 0.62, 0.66))
		draw_style_box(UI.style(col, 18, 0.0, Color.WHITE, 4), q)
		label(q.get_center() + Vector2(8, 0), str(answers[i]), 42, Color.WHITE, 130)
		label(q.position + Vector2(20, 20), str(i + 1), 17, Color(1, 1, 1, 0.8), 30)
	label(v.end - Vector2(118, 40), "%d / 4    ✓ %d" % [mini(round_, 3) + 1, right], 24, UI.INK, 200)


func _scene(v: Rect2) -> void:
	var g := v.position + Vector2(0, 392)
	var bob := 5.0 * absf(sin(t * 2.6))
	match page_:
		0:
			for i in 3:                                                  # a raven, a cloud, and he
				var c := v.position + Vector2(250 + i * 26 + 20 * sin(t * 0.5), 190 - 14 * float(i % 2))
				draw_circle(c, 30, Color(1, 1, 1, 0.95))
			var k := v.position + Vector2(760 + 30 * sin(t * 0.8), 170 + 12 * sin(t * 1.7))
			draw_colored_polygon(PackedVector2Array([k, k + Vector2(-46, -22 - 16 * sin(t * 6.0)), k + Vector2(-14, 8), k + Vector2(0, 12), k + Vector2(14, 8), k + Vector2(46, -22 - 16 * sin(t * 6.0))]), Color("1c1d24"))
			_spirit(g + Vector2(v.size.x * 0.5, 20 - bob), 1.35, true)
		1:
			draw_colored_polygon(PackedVector2Array([g + Vector2(180, 26), g + Vector2(260, -190), g + Vector2(516, -300), g + Vector2(770, -190), g + Vector2(850, 26)]), Color("4b4358"))
			for i in 9:
				var c := g + Vector2(280 + i * 58, -80 - 90 * sin(PI * i / 8.0))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 0), c + Vector2(0, -20), c + Vector2(9, 0), c + Vector2(0, 14)]), Color.from_hsv(0.12 * i, 0.55, 0.95))
			_emma(g + Vector2(600, 18), 1.2, true)
			_spirit(g + Vector2(420, 20 - bob), 1.2, false)
		2:
			for i in 4:
				var c := g + Vector2(230 + i * 110, 14)
				_turnip(c, 34, i % 2 == 0)
				if i % 2 == 1:                                             # (these have woken up)
					for e: float in [-1.0, 1.0]:
						draw_circle(c + Vector2(e * 11, -4), 4, UI.INK)
					draw_arc(c + Vector2(0, 5), 10, 0.3, PI - 0.3, 10, UI.INK, 3, true)
			_emma(g + Vector2(760, 18 - bob), 1.25, false)
			var w := g + Vector2(696, -98 - bob)
			draw_line(w + Vector2(30, 34), w, Color("6b4a2a"), 6)
			for i in 6:
				draw_line(w, w + Vector2.from_angle(TAU * i / 6.0 + t) * (18 + 5 * sin(t * 6)), UI.GOLD, 4)
		3:
			for y in 3:
				for x in 9:
					_turnip(g + Vector2(330 + x * 62 - y * 14, -18 + y * 34), 17 + y * 2, (x + y * 9) == int(t * 2.0) % 27)
			_spirit(g + Vector2(200, 20 - bob), 1.3, true)
			_emma(g + Vector2(900, 6), 0.95, false)
			draw_style_box(UI.style(Color.WHITE, 18, 0.0, UI.INK, 3), Rect2(g + Vector2(290, -238), Vector2(420, 52)))
			label(g + Vector2(500, -212), Words.two("...seventeen, eighteen... no!", "...siedemnaście, osiemnaście... nie!"), 24, UI.INK, 420)
		4:
			_castle(g + Vector2(880, 8), 1.0)
			_horse(g + Vector2(lerpf(250, 640, 0.5 + 0.5 * sin(t * 0.5 - 1.2)), 10 - 12 * absf(sin(t * 6.0))), 1.35)
			_spirit(g + Vector2(110, 8), 0.8, true)
		5:
			_castle(g + Vector2(516, -10), 2.0)
			_emma(g + Vector2(300, 22 - bob), 1.3, true)
			_racibor(g + Vector2(738, 22 - 5.0 * absf(cos(t * 2.6))), 1.3)
			for i in 26:
				var c := v.position + Vector2(fposmod(i * 137.0, v.size.x), fposmod(i * 61.0 + t * 46.0, 400.0))
				draw_circle(c, 4, Color.from_hsv(fposmod(i * 0.17, 1.0), 0.6, 0.98))


func _turnip(c: Vector2, r: float, lit := false) -> void:
	for e: float in [-0.5, 0.0, 0.5]:
		draw_line(c + Vector2(0, -r * 0.7), c + Vector2(e * r * 1.1, -r * 1.55), Color("4c8a35"), r * 0.28, true)
	draw_circle(c, r, Color("f4efe4"))
	var top := PackedVector2Array()
	for i in 13:
		top.append(c + Vector2.from_angle(PI + PI * i / 12.0) * r)
	draw_colored_polygon(top, Color("a94f8a"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.45, r * 0.8), c + Vector2(r * 0.45, r * 0.8), c + Vector2(r * 0.08, r * 1.5)]), Color("f4efe4"))
	if lit:
		draw_arc(c, r + 3, 0, TAU, 28, UI.GOLD, 4.0, true)


## The puppets: c is where they stand
func _spirit(c: Vector2, s: float, stick: bool) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	draw_colored_polygon(PackedVector2Array([P.call(-44, 0), P.call(-20, -78), P.call(20, -78), P.call(44, 0)]), Color("4c6b3e"))
	var up := 10.0 * sin(t * 5.0) if stick else 0.0
	draw_line(P.call(18, -62), P.call(52, -54 + up), Color("4c6b3e"), 17 * s)
	draw_circle(P.call(54, -54 + up), 9 * s, Color("d9a982"))
	if stick:
		draw_line(P.call(54, -4 + up), P.call(58, -120 + up), Color("6b4a2a"), 7 * s)
	draw_circle(P.call(0, -98), 25 * s, Color("d9a982"))
	draw_colored_polygon(PackedVector2Array([P.call(-25, -94), P.call(25, -94), P.call(16, -52), P.call(0, -26), P.call(-16, -52)]), Color("ecebe6"))
	for e: float in [-1.0, 1.0]:
		draw_circle(P.call(e * 9, -103), 3.2 * s, UI.INK)
		draw_line(P.call(e * 4, -111), P.call(e * 15, -113), Color("ecebe6"), 5 * s)
	draw_circle(P.call(0, -95), 6 * s, Color("c98a66"))
	draw_colored_polygon(PackedVector2Array([P.call(-38, -114), P.call(38, -114), P.call(20, -122), P.call(8, -168), P.call(-20, -122)]), Color("5a3a22"))


func _emma(c: Vector2, s: float, sad_or_glad: bool) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	draw_circle(P.call(0, -94), 28 * s, Color("e0ab48"))
	for e: float in [-1.0, 1.0]:
		draw_line(P.call(e * 24, -90), P.call(e * 30, -44), Color("e0ab48"), 12 * s)
	draw_colored_polygon(PackedVector2Array([P.call(-46, 0), P.call(-15, -72), P.call(15, -72), P.call(46, 0)]), Color("c74d70"))
	for e: float in [-1.0, 1.0]:
		draw_line(P.call(e * 13, -62), P.call(e * 38, -42), Color("c74d70"), 13 * s)
		draw_circle(P.call(e * 40, -41), 7 * s, Color("f2c6a6"))
	draw_circle(P.call(0, -92), 22 * s, Color("f2c6a6"))
	for e: float in [-1.0, 1.0]:
		draw_circle(P.call(e * 8, -95), 3 * s, UI.INK)
	if sad_or_glad and page_ == 1:
		draw_arc(P.call(0, -76), 7 * s, PI + 0.4, TAU - 0.4, 10, Color("a04a40"), 3 * s, true)
	else:
		draw_arc(P.call(0, -87), 8 * s, 0.4, PI - 0.4, 10, Color("a04a40"), 3 * s, true)
	draw_colored_polygon(PackedVector2Array([P.call(-18, -112), P.call(-20, -134), P.call(-9, -122), P.call(0, -138), P.call(9, -122), P.call(20, -134), P.call(18, -112)]), UI.GOLD)


func _racibor(c: Vector2, s: float) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	draw_colored_polygon(PackedVector2Array([P.call(-40, 0), P.call(-24, -76), P.call(24, -76), P.call(40, 0)]), Color("2f5f9e"))
	draw_colored_polygon(PackedVector2Array([P.call(-24, -76), P.call(-52, 0), P.call(-36, 0)]), RED)
	for e: float in [-1.0, 1.0]:
		draw_line(P.call(e * 20, -64), P.call(e * 42, -42), Color("2f5f9e"), 14 * s)
		draw_circle(P.call(e * 44, -40), 8 * s, Color("e8b48e"))
	draw_circle(P.call(0, -98), 24 * s, Color("6a4322"))
	draw_circle(P.call(0, -94), 21 * s, Color("e8b48e"))
	for e: float in [-1.0, 1.0]:
		draw_circle(P.call(e * 8, -97), 3 * s, UI.INK)
	draw_arc(P.call(0, -89), 8 * s, 0.4, PI - 0.4, 10, Color("a04a40"), 3 * s, true)
	draw_colored_polygon(PackedVector2Array([P.call(-24, -108), P.call(24, -108), P.call(22, -118), P.call(-22, -118)]), RED)
	draw_line(P.call(14, -114), P.call(34, -142), Color("f4efe4"), 6 * s)


## The Piast castle, more or less
func _castle(c: Vector2, s: float) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	var wall := Color("c96b4a")
	draw_rect(Rect2(P.call(-62, -46), Vector2(124, 46) * s), wall)
	for x: float in [-62.0, 34.0]:
		draw_rect(Rect2(P.call(x, -78), Vector2(28, 78) * s), wall.darkened(0.10))
		draw_colored_polygon(PackedVector2Array([P.call(x - 5, -78), P.call(x + 14, -112), P.call(x + 33, -78)]), Color("7d2f2a"))
	draw_colored_polygon(PackedVector2Array([P.call(-24, -46), P.call(0, -104), P.call(24, -46)]), Color("7d2f2a"))
	draw_rect(Rect2(P.call(-9, -26), Vector2(18, 26) * s), Color("4a2a20"))
	draw_line(P.call(0, -104), P.call(0, -128), UI.INK, 2.5 * s)
	draw_rect(Rect2(P.call(0, -128), Vector2(20, 6) * s), Color.WHITE)
	draw_rect(Rect2(P.call(0, -122), Vector2(20, 6) * s), RED)


## Emma on the horse that was a turnip (its rump's still a little purple)
func _horse(c: Vector2, s: float) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	var g := sin(t * 11.0) if phase != "look" else 0.15
	for q: Array in [[-26, 1.0], [-18, -1.0], [22, -1.0], [30, 1.0]]:
		draw_line(P.call(q[0], -30), P.call(q[0] + 13.0 * g * q[1], 0), Color("d8d2c2"), 7 * s)
	draw_set_transform(P.call(0, -40), 0.0, Vector2(1.9, 0.9) * s)
	draw_circle(Vector2.ZERO, 21, Color("f0ebdf"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(P.call(-26, -42), 15 * s, Color("b766a0"))
	draw_line(P.call(30, -46), P.call(50, -78), Color("f0ebdf"), 17 * s)
	draw_line(P.call(48, -78), P.call(68, -68), Color("f0ebdf"), 14 * s)
	draw_line(P.call(26, -58), P.call(46, -90), Color("4c8a35"), 7 * s)
	draw_line(P.call(-38, -46), P.call(-60, -30 + 5 * g), Color("4c8a35"), 8 * s)
	draw_circle(P.call(56, -77), 2.6 * s, UI.INK)
	draw_colored_polygon(PackedVector2Array([P.call(-15, -48), P.call(-7, -88), P.call(9, -88), P.call(15, -48)]), Color("c74d70"))
	draw_circle(P.call(0, -100), 14 * s, Color("e0ab48"))
	draw_circle(P.call(2, -98), 11 * s, Color("f2c6a6"))
	draw_line(P.call(-10, -98), P.call(-32, -90 + 4 * g), Color("e0ab48"), 9 * s)
	draw_colored_polygon(PackedVector2Array([P.call(-9, -108), P.call(-10, -120), P.call(0, -113), P.call(10, -120), P.call(9, -108)]), UI.GOLD)
