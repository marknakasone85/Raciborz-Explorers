extends "res://scripts/puzzle.gd"
## Who sits where? (a thinking game for the dinner party) A round table and a few wishes: next to one another, not next to one another, opposite. Click somebody, then a chair. There's exactly one way that suits everybody.

const MORE := [["Grandma", "Babcia"], ["Kuba", "Kuba"]]
var people: Array = []                    # [English, Polish]; the first is you, and you stay where you are
var seat: Array = []                      # which person sits on each chair, or -1
var clues: Array = []                     # [kind, a, b]: "next", "apart", "opposite", "right" (b sits to a's right)
var answer: Array = []
var hand := -1                            # who's been picked
var _done_t := -1.0


func fresh() -> void:
	id = ""
	task = ["Everybody has a wish. Click a person, then a chair.", "Każdy ma jakieś życzenie. Kliknij osobę, a potem krzesło."]
	people = [["You", "Ty"]]
	for who: String in town.party.guests():
		var n: String = town.life.People.LIST[who]["name"]
		people.append([n, n])
	while people.size() < 4:
		people.append([["Ola", "Ola"], ["Pan Leon", "Pan Leon"], ["Basia", "Basia"]][people.size() - 1])
	people.append_array(MORE.slice(0, level - 1))
	hand = -1
	_done_t = -1.0
	_make()
	again()


func again() -> void:
	seat = people.map(func(_q: Array) -> int: return -1)
	seat[0] = 0
	hand = -1


static func _orders(n: int) -> Array:                               # every way the others can sit, you on chair 0
	var out: Array = [[0]]
	for k in range(1, n):
		var more: Array = []
		for o: Array in out:
			for p in range(1, n):
				if not p in o:
					more.append(o + [p])
		out = more
	return out


static func holds(c: Array, o: Array) -> bool:
	var n := o.size()
	var d := posmod(o.find(c[2]) - o.find(c[1]), n)
	match c[0]:
		"next": return d == 1 or d == n - 1
		"apart": return d != 1 and d != n - 1
		"opposite": return n % 2 == 0 and d == n / 2
	return d == 1


func _make() -> void:
	var n := people.size()
	var all := _orders(n)
	for tries in 200:
		answer = all[rng.randi() % all.size()]
		clues.clear()
		var left := all.duplicate()
		for k in 60:
			var a := rng.randi_range(0, n - 1)
			var b := rng.randi_range(0, n - 1)
			var c := [["next", "apart", "right", "opposite"][rng.randi() % (4 if n % 2 == 0 else 3)], a, b]
			if a == b or not holds(c, answer) or clues.any(func(q: Array) -> bool: return (q[1] == a and q[2] == b) or (q[1] == b and q[2] == a)):
				continue
			var now := left.filter(func(o: Array) -> bool: return holds(c, o))
			if now.size() < left.size():
				clues.append(c)
				left = now
			if left.size() == 1:
				break
		if left.size() == 1 and clues.size() <= n + 1 and clues.any(func(q: Array) -> bool: return q[0] != "right"):
			return


func words(c: Array) -> String:
	var a: Array = people[c[1]]
	var b: Array = people[c[2]]
	return {"next": Words.two("%s and %s sit next to each other" % [a[0], b[0]], "%s i %s siedzą obok siebie" % [a[1], b[1]]), "apart": Words.two("%s and %s don't sit next to each other" % [a[0], b[0]], "%s i %s nie siedzą obok siebie" % [a[1], b[1]]),
		"opposite": Words.two("%s and %s sit opposite each other" % [a[0], b[0]], "%s i %s siedzą naprzeciwko siebie" % [a[1], b[1]]), "right": Words.two("On the right of %s: %s" % [a[0], b[0]], "%s: obok po prawej siedzi %s" % [a[1], b[1]])}[c[0]]


func state(c: Array) -> int:                                       # 1 it's so, -1 it isn't, 0 can't tell yet
	if not c[1] in seat or not c[2] in seat:
		return 0
	return 1 if holds(c, seat) else -1


func _chair(i: int) -> Vector2:                                    # going to the right as those who sit there see it: seen from above, anticlockwise
	var a := PI * 0.5 - TAU * i / people.size()
	return Vector2(270, 320) + Vector2(cos(a), sin(a)) * 185.0


func _waiting(i: int) -> Vector2:
	return Vector2(560 + 78 * (i % 5), high - 80)


func click(p: Vector2, _right: bool) -> void:
	if _done_t >= 0.0:
		return
	for i in range(1, people.size()):
		if not i in seat and _waiting(i - 1).distance_to(p) < 40.0:
			hand = i
			Sfx.near("tick")
			return
	for i in range(1, people.size()):
		if _chair(i).distance_to(p) < 52.0:
			var was: int = seat[i]
			seat[i] = hand
			if hand >= 0:
				Sfx.near("thunk", -8.0)
			hand = was
			if not -1 in seat and clues.all(func(c: Array) -> bool: return state(c) == 1):
				_done_t = 1.0
				Sfx.near("coin")
			return


func tip() -> void:
	for i in range(1, people.size()):
		if seat[i] != answer[i]:
			var from: int = seat.find(answer[i])
			if from >= 0:
				seat[from] = seat[i]
			seat[i] = answer[i]
			if hand == answer[i]:
				hand = -1
			break
	if not -1 in seat and clues.all(func(c: Array) -> bool: return state(c) == 1):
		_done_t = 1.0


func step(dt: float) -> void:
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			win(["Everybody's happy!", "Wszyscy zadowoleni!"], ["Now they're all sitting where they like. Time for stories!", "Każdy siedzi tam, gdzie lubi. Czas na opowieści!"])
			_page.find_child("More", true, false).visible = false
			var b: Button = _page.find_child("Bye", true, false)
			for c: Dictionary in b.pressed.get_connections():
				b.pressed.disconnect(c["callable"])
			b.pressed.connect(func() -> void:
				var p: Node3D = town.party
				hud.close()
				p.seated())


func _face(c: Vector2, i: int, r: float, on: bool) -> void:
	var col: Color = [UI.GOLD, Color("e2706a"), Color("6fa8dc"), Color("82c086"), Color("c59be0"), Color("f0a04b")][i]
	draw_circle(c, r + 4, Color.WHITE if on else UI.INK)
	draw_circle(c, r, col)
	for s: float in [-1.0, 1.0]:
		draw_circle(c + Vector2(s * r * 0.32, -r * 0.22), r * 0.10, UI.INK)
	draw_arc(c + Vector2(0, r * 0.02), r * 0.40, 0.4, PI - 0.4, 14, UI.INK, 3.0, true)
	label(c + Vector2(0, r + 17), Words.pick(people[i]), 19, UI.INK, 160)


func paint(r: Rect2) -> void:
	var a := r.position
	draw_circle(a + Vector2(270, 320), 128, Color("8a5a34"))
	draw_circle(a + Vector2(270, 320), 118, Color("fbf7ee"))
	for i in 8:
		draw_circle(a + Vector2(270, 320) + Vector2.from_angle(i * PI / 4.0) * 98, 7, Color("d9342b"))
	draw_circle(a + Vector2(270, 320), 40, Color("e0a24a"))
	for i in people.size():
		var c := a + _chair(i)
		draw_circle(c, 48, Color("b98a55"))
		draw_circle(c, 42, Color("d7b07c") if seat[i] >= 0 or hand < 0 else Color("ffe08a"))
		if seat[i] >= 0:
			_face(c, seat[i], 34, false)
	label(a + Vector2(710, 46), Words.two("Their wishes:", "Życzenia gości:"), 28, UI.RED, 420)
	for i in clues.size():
		var s := state(clues[i])
		var y := a.y + 92 + i * 56
		draw_style_box(UI.style(Color("dff3e3") if s == 1 else (Color("fbdcd8") if s < 0 else Color.WHITE), 12, 0.0, Color("c9a35c"), 2), Rect2(a.x + 500, y - 24, wide - 524, 48))
		var t_ := words(clues[i])
		draw_string(font(), Vector2(a.x + 516, y + 7), ["×", "•", "✓"][s + 1] + "  " + t_, HORIZONTAL_ALIGNMENT_LEFT, wide - 550, 21 if t_.length() < 42 else 17, UI.INK)
	for i in range(1, people.size()):
		if not i in seat:
			_face(a + _waiting(i - 1), i, 30, hand == i)
