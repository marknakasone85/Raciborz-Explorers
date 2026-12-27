extends "res://scripts/puzzle.gd"
## Pani Cecylia's bricks (walls.gd): there's a hole in the wall, and you fill it, course by course, from the left. 1: long, short, long, short (the Polish bond, wątek polski). 2: two long, one short (the Wendish one, wendyjski: the oldest parts of Racibórz's wall are laid like that).
## 3: long, three-quarters and short ones as you like, but no joint may stand right above another. Everything's in units of 7 cm: short 2, three-quarters 3, long 4.

const ACROSS := 24
const PX := 36.0
const TALL := 46.0
const LIVES := 5
const SAYS := {"short": [["Short", "Krótka"], 2], "mid": [["Middling", "Średnia"], 3], "long": [["Long", "Długa"], 4]}
var courses: Array = []                       # each: {"all": [[from, long]...] as it was built, "a", "b": where the hole begins and ends, "laid": [[from, long]...]}
var lives := LIVES
var _msg: Array = ["", ""]
var _msg_t := 0.0
var _bad := 0.0
var _drop := 1.0                              # the last brick is still coming down
var _broken := [0, 0.0]
var _won_t := -1.0


func _init() -> void:
	id = "cecylia"


func pieces() -> Array:
	return ["long", "mid", "short"] if level == 3 else ["long", "short"]


func fresh() -> void:
	task = [["Fill the hole: long, short, long, short...", "Załataj dziurę: długa, krótka, długa, krótka..."], ["Fill the hole: two long, one short, two long, one short...", "Załataj dziurę: dwie długie, jedna krótka, dwie długie, jedna krótka..."], ["Fill the hole. But no joint may stand right above another!", "Załataj dziurę. Ale żadna spoina nie może stać dokładnie nad drugą!"]][level - 1]
	lives = LIVES
	_won_t = -1.0
	_msg_t = 0.0
	courses.clear()
	var n: int = [0, 4, 5, 6][level]
	for r in n:
		var all: Array = []
		if level < 3:
			var turn: Array = [4, 2] if level == 1 else [4, 4, 2]
			var x: int = 0 if r % 2 == 0 else (-3 if level == 1 else -5)
			var i := 0
			while x < ACROSS:
				all.append([x, turn[i % turn.size()]])
				x += int(turn[i % turn.size()])
				i += 1
		else:
			while true:
				var x := -(rng.randi() % 3)
				all = _random(x, [] if r == 0 else joints(courses[r - 1]["all"]))
				if not all.is_empty():
					break
		var half: float = [0, 4.5, 6.0, 5.5][level] + r * (0.9 if level < 3 else 0.7)
		var mid := ACROSS * 0.5 + rng.randf_range(-1.0, 1.0)
		var a := 0
		var b := 0
		for q: Array in all:
			if absf(q[0] - (mid - half)) < absf(a - (mid - half)) or a == 0:
				a = q[0]
			var e: int = int(q[0]) + int(q[1])
			if absf(e - (mid + half)) < absf(b - (mid + half)):
				b = e
		courses.append({"all": all, "a": a, "b": b, "laid": []})
	_drop = 1.0


## A course of all three sizes that keeps clear of the joints below
func _random(x: int, below: Array) -> Array:
	var out: Array = []
	var tries := 0
	while x < ACROSS and tries < 80:
		tries += 1
		var l: int = [2, 3, 4, 4][rng.randi() % 4]
		if (x + l) in below:
			continue
		out.append([x, l])
		x += l
	return out if x >= ACROSS else []


static func joints(all: Array) -> Array:
	return all.map(func(q: Array) -> int: return int(q[0]) + int(q[1]))


## The course that's being laid; -1 when all's done
func now_() -> int:
	for r in courses.size():
		if at_(r) < int(courses[r]["b"]):
			return r
	return -1


func at_(r: int) -> int:
	var l: Array = courses[r]["laid"]
	return int(courses[r]["a"]) if l.is_empty() else int(l[-1][0]) + int(l[-1][1])


func _under(r: int) -> Array:
	return joints(courses[r - 1]["all"].filter(func(q: Array) -> bool: return int(q[0]) + int(q[1]) <= int(courses[r - 1]["a"]) or int(q[0]) >= int(courses[r - 1]["b"]))) + joints(courses[r - 1]["laid"]) + [int(courses[r - 1]["a"])] if r > 0 else []


## Would it do? "" or what's wrong
func wrong(kind: String) -> String:
	var r := now_()
	var x := at_(r)
	var l: int = SAYS[kind][1]
	var left: int = int(courses[r]["b"]) - x
	if l > left:
		return "long"
	if level < 3:
		for q: Array in courses[r]["all"]:
			if int(q[0]) == x:
				return "" if int(q[1]) == l else "turn"
	if left - l == 1:
		return "sliver"
	if l < left and (x + l) in _under(r):
		return "joint"
	return ""


func lay(kind: String) -> void:
	if over or _won_t >= 0.0 or now_() < 0 or not kind in pieces():
		return
	var r := now_()
	var bad := wrong(kind)
	if bad == "":
		courses[r]["laid"].append([at_(r), SAYS[kind][1]])
		_drop = 0.0
		Sfx.near("clang", -12.0)
		if now_() < 0:
			_won_t = 1.3
			_say(["What a wall!", "Ale mur!"])
			Sfx.near("glint")
		return
	if bad == "sliver":
		_say(["Then there's a crack left that nothing fits into.", "Wtedy zostanie szpara, w którą nic nie wejdzie."])
		Sfx.near("tick")
		return
	lives -= 1
	_broken = [SAYS[kind][1], 0.0]
	Sfx.near("hit", -8.0)
	_say({"long": ["Too long for this gap.", "Za długa, nie zmieści się."], "turn": ["Look at the pattern: the other one's next.", "Spójrz na wzór: teraz kolej na inną."] if level == 1 else ["Two long, one short: count them!", "Dwie długie, jedna krótka: policz!"], "joint": ["A joint above a joint: that's where the wall would crack!", "Spoina nad spoiną: w tym miejscu mur by pękł!"]}[bad])
	if lives <= 0:
		lose(["The bricks have run out!", "Skończyły się cegły!"], ["Five are broken. That happens to every mason. New ones are coming out of the kiln already!", "Pięć się stłukło. Każdemu murarzowi się zdarza. Nowe już wychodzą z pieca!"])


func _say(l: Array) -> void:
	_msg = l
	_msg_t = 3.2


## The last one off again (so that nobody gets stuck in the third level)
func back() -> void:
	if over or _won_t >= 0.0:
		return
	for r in range(courses.size() - 1, -1, -1):
		if not (courses[r]["laid"] as Array).is_empty():
			courses[r]["laid"].pop_back()
			Sfx.near("tick")
			return


## What would go on well from here: the kinds in order for this course, or nothing
func answer() -> Array:
	var r := now_()
	return _find(at_(r), int(courses[r]["b"]), _under(r)) if r >= 0 else []


func _find(x: int, b: int, under: Array) -> Array:
	if level < 3:
		for q: Array in courses[now_()]["all"]:
			if int(q[0]) == x:
				return ["long" if int(q[1]) == 4 else "short"]
	for k: String in ["long", "mid", "short"]:
		var e: int = x + int(SAYS[k][1])
		if e == b:
			return [k]
		if e < b - 1 and not e in under:
			var rest := _find(e, b, under)
			if not rest.is_empty():
				return [k] + rest
	return []


func tip() -> void:
	var a := answer()
	if a.is_empty():
		back()
		_say(["Nothing would fit here any more: one off again.", "Tu już nic by nie pasowało: zdejmujemy jedną."])
	else:
		lay(a[0])


func step(dt: float) -> void:
	_msg_t -= dt
	_drop = minf(1.0, _drop + dt * 5.0)
	_broken[1] = float(_broken[1]) + dt
	if _won_t >= 0.0:
		_won_t -= dt
		if _won_t < 0.0:
			_won_t = -1.0
			win(["It stands!", "Stoi!"], [["This way of laying bricks is called the Polish bond. Look at the churches in the town: you'll find it there, too.", "Taki sposób układania cegieł nazywa się wątkiem polskim. Przyjrzyj się kościołom w mieście: tam też go znajdziesz."], ["That's the Wendish bond, and it's older. The oldest parts of Racibórz's wall are laid like this. If you see it, you know: this was here in about 1300!", "To wątek wendyjski, jeszcze starszy. Tak ułożono najstarsze części raciborskiego muru. Kiedy go zobaczysz, wiesz, że stał tu już około 1300 roku!"],
				["Every brick lies on two others and holds them together. They stirred egg white into the mortar, too, so that it would hold better!", "Każda cegła leży na dwóch innych i trzyma je razem. A do zaprawy dodawano białka jajek, żeby mocniej trzymała!"]][level - 1])


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var i: int = [KEY_1, KEY_2, KEY_3].find(e.physical_keycode)
	if i >= 0 and i < pieces().size():
		get_viewport().set_input_as_handled()
		lay(pieces()[i])
	elif e.physical_keycode == KEY_BACKSPACE:
		get_viewport().set_input_as_handled()
		back()


# ------------------------------------------------------------------ how it looks
func _foot() -> Vector2:
	return Vector2((wide - ACROSS * PX) * 0.5, 404.0)


func pile(i: int) -> Rect2:
	var n := pieces().size()
	return Rect2(wide * 0.5 - n * 125.0 + i * 250.0 + 10.0, 462.0, 230.0, 118.0)


func click(p: Vector2, right: bool) -> void:
	if right:
		back()
		return
	for i in pieces().size():
		if pile(i).has_point(p):
			lay(pieces()[i])
			return
	var o := _foot()
	var r := now_()
	for c in courses.size():                                                  # (a click on the last one: off again)
		var l: Array = courses[c]["laid"]
		if not l.is_empty() and (r < 0 or c == r or c == r - 1 and (courses[r]["laid"] as Array).is_empty()) and Rect2(o.x + l[-1][0] * PX, o.y - (c + 1) * TALL, l[-1][1] * PX, TALL).has_point(p):
			back()
			return


func _brick(at: Vector2, long: float, seed_: int, fade := 1.0) -> void:
	var c := Color(0.50, 0.22, 0.14).lerp(Color(0.72, 0.36, 0.22), float(absi(hash(seed_)) % 100) / 100.0)
	c.a = fade
	var r := Rect2(at + Vector2(2, 2), Vector2(long * PX - 4.0, TALL - 4.0))
	draw_style_box(UI.style(c, 5), r)
	draw_line(r.position + Vector2(5, 3), r.position + Vector2(r.size.x - 5, 3), Color(c.lightened(0.22), fade), 3.0)
	draw_line(Vector2(r.position.x + 5, r.end.y - 3), Vector2(r.end.x - 5, r.end.y - 3), Color(c.darkened(0.30), fade), 3.0)
	if absi(hash(seed_ * 7)) % 3 == 0 and long > 2.5:                          # somebody's fingers
		for i in 4:
			var y := r.position.y + 10.0 + i * 7.0
			draw_polyline(PackedVector2Array([Vector2(r.position.x + 16, y), Vector2(r.get_center().x, y - 2.5), Vector2(r.end.x - 16, y + 1.0)]), Color(c.darkened(0.22), fade), 2.5, true)


func paint(b: Rect2) -> void:
	var o := b.position + _foot()
	draw_rect(Rect2(b.position + Vector2(10, 10), Vector2(b.size.x - 20, _foot().y - 6)), Color("bcd6e6"))
	draw_rect(Rect2(b.position + Vector2(10, _foot().y), Vector2(b.size.x - 20, 34)), Color("7c9a55"))
	var n := courses.size()
	var r_ := now_()
	draw_rect(Rect2(o + Vector2(0, -n * TALL), Vector2(ACROSS * PX, n * TALL)), Color("cfc5ae"))
	for r in n:
		var c: Dictionary = courses[r]
		var y := o.y - (r + 1) * TALL
		draw_rect(Rect2(o.x + c["a"] * PX, y, (c["b"] - c["a"]) * PX, TALL), Color("6b5a4a") if r != r_ else Color("8a745c"))
		for q: Array in c["all"]:
			var e: int = int(q[0]) + int(q[1])
			if e <= int(c["a"]) or int(q[0]) >= int(c["b"]):
				var x0 := maxi(0, q[0])
				var x1 := mini(ACROSS, e)
				if x1 > x0:
					_brick(Vector2(o.x + x0 * PX, y), x1 - x0, r * 100 + int(q[0]))
		for i in (c["laid"] as Array).size():
			var q: Array = c["laid"][i]
			var last: bool = r == (r_ if r_ >= 0 and not (courses[r_]["laid"] as Array).is_empty() else (r_ - 1 if r_ >= 0 else n - 1)) and i == (c["laid"] as Array).size() - 1
			_brick(Vector2(o.x + q[0] * PX, y - (1.0 - _drop) * (1.0 - _drop) * 90.0 * float(last)), q[1], r * 100 + int(q[0]) + 31)
	if r_ >= 0:                                                               # where the next one goes
		var x := o.x + at_(r_) * PX
		var y := o.y - (r_ + 1) * TALL
		var k := 0.5 + 0.5 * sin(t * 5.0)
		draw_polyline(PackedVector2Array([Vector2(x + 3, y + 5), Vector2(x + 3, y + TALL - 4), Vector2(x + 34, y + TALL - 4)]), Color(UI.GOLD, 0.55 + 0.45 * k), 6.0)
		if level == 3 and r_ > 0:                                             # the joints below: little marks to keep clear of
			for j: int in _under(r_):
				if j > at_(r_) and j < int(courses[r_]["b"]):
					draw_line(Vector2(o.x + j * PX, y + TALL - 12), Vector2(o.x + j * PX, y + TALL + 4), UI.RED, 4.0)
	if float(_broken[1]) < 0.7 and int(_broken[0]) > 0:
		var f: float = float(_broken[1]) / 0.7
		for e: float in [-1.0, 1.0]:
			_brick(Vector2(o.x + (ACROSS - _broken[0]) * PX * 0.5 + e * (20.0 + 60.0 * f) + (_broken[0] * PX * 0.25 * e), o.y - 120.0 + 300.0 * f * f), _broken[0] * 0.5, 5, 1.0 - f)
	for i in pieces().size():
		var kind: String = pieces()[i]
		var r := Rect2(b.position + pile(i).position, pile(i).size)
		var on := r.has_point(get_local_mouse_position())
		draw_style_box(UI.style(Color.WHITE if on else UI.PAPER, 16, 0.0, UI.GOLD if on else UI.SKY, 4), r)
		_brick(Vector2(r.get_center().x - SAYS[kind][1] * PX * 0.5, r.position.y + 16.0), SAYS[kind][1], i + 3)
		draw_circle(r.position + Vector2(24, 92), 15.0, UI.INK)
		draw_string(font(), r.position + Vector2(9, 100), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 30, 22, Color.WHITE)
		label(r.position + Vector2(r.size.x * 0.5 + 10.0, 92), Words.pick(SAYS[kind][0]), 25)
	for i in LIVES:                                                          # the bricks you may still break
		draw_style_box(UI.style(Color("a5492e") if i < lives else Color(0.5, 0.45, 0.4, 0.35), 4), Rect2(b.position.x + 24 + i * 40, b.position.y + 22, 33, 15))
	if level < 3:                                                            # the pattern, small
		var x := b.end.x - 330.0
		for q: int in ([4, 2, 4, 2, 4, 2] if level == 1 else [4, 4, 2, 4, 4, 2]):
			draw_style_box(UI.style(Color("a5492e") if q == 4 else Color("d08a4a"), 4), Rect2(x, b.position.y + 20, q * 14.0 - 4.0, 18))
			x += q * 14.0
	if _msg_t > 0.0:
		var s := Words.pick(_msg)
		var wd := font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 50.0
		var m := Rect2(b.get_center().x - wd * 0.5, b.position.y + 52, wd, 50)
		draw_style_box(UI.style(UI.PAPER, 16, 0.0, UI.RED if _won_t < 0.0 else UI.GREEN, 4), m)
		draw_string(font(), m.position + Vector2(0, 35), s, HORIZONTAL_ALIGNMENT_CENTER, wd, 27, UI.INK)
