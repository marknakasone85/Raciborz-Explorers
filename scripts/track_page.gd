extends "res://scripts/puzzle.gd"
## Laying out a track for the horse (asked: "you're designing a track"), seen from above: choose a thing on the left, click a square; the numbers say in which order you'll ride. Click it again to turn it, the right button takes it away. Then: ride!

const THINGS := {"barrel": ["Barrel: ride right round it", "Beczka: objedź ją dookoła"], "poles": ["Two poles: ride between them", "Dwa słupki: przejedź między nimi"], "jump": ["A low fence: jump!", "Niska przeszkoda: skacz!"], "bales": ["Straw bales: jump high!", "Bele słomy: skacz wysoko!"], "water": ["Water: jump across", "Rów z wodą: przeskocz"]}
const JUMPS := ["jump", "bales", "water"]
const COLS := 9
const ROWS := 6
const CELL := 86.0
const AT := Vector2(188, 56)
var chosen := "jump"
var track: Array = []                       # [what, column, row, quarter turns]


static func needs(lv: int) -> Array:         # how many things, how many of them jumps
	return [[0, 0], [0, 0], [6, 2], [9, 4]][lv]


static func good(l: Variant) -> Array:       # whatever's in the save: only what makes sense
	if not l is Array:
		return []
	var seen := {}
	return (l as Array).filter(func(q: Variant) -> bool:
		if not (q is Array and q.size() == 4 and THINGS.has(q[0])) or int(q[1]) < 0 or int(q[1]) >= COLS or int(q[2]) < 0 or int(q[2]) >= ROWS or seen.has(Vector2i(int(q[1]), int(q[2]))):
			return false
		seen[Vector2i(int(q[1]), int(q[2]))] = true
		return true).map(func(q: Array) -> Array: return [q[0], int(q[1]), int(q[2]), int(q[3]) % 2])


func fresh() -> void:
	high = 636.0
	id = ""
	if track.is_empty():
		track = good(town.life.told.get("track", []))
	_say()


func again() -> void:
	track.clear()
	_say()


func enough() -> bool:
	var n := needs(level)
	return track.size() >= n[0] and jumps() >= n[1]


func jumps() -> int:
	return track.filter(func(q: Array) -> bool: return q[0] in JUMPS).size()


func _say() -> void:
	var n := needs(level)
	task = ["Put down at least %d things, %d of them jumps. Leave room to turn!" % n, "Ustaw co najmniej %d rzeczy, w tym %d do skakania. Zostaw miejsce na zakręty!" % n] if not enough() else ["Your track's ready! Change what you like, or ride.", "Twój tor jest gotowy! Możesz go jeszcze zmienić albo jechać."]


func tip() -> void:                           # one more, somewhere sensible
	var free: Array = []
	for x in COLS:
		for y in ROWS:
			if track.all(func(q: Array) -> bool: return Vector2(q[1] - x, q[2] - y).length() > 1.9):
				var last: Vector2 = Vector2(0, 5) if track.is_empty() else Vector2(track[-1][1], track[-1][2])
				if last.distance_to(Vector2(x, y)) > 1.9 and last.distance_to(Vector2(x, y)) < 4.5:
					free.append(Vector2i(x, y))
	if free.is_empty():
		task = ["There's no more room. Take something away with the right button.", "Nie ma już miejsca. Usuń coś prawym przyciskiem."]
		return
	var c: Vector2i = free[rng.randi() % free.size()]
	var from: Vector2 = Vector2(0, 5) if track.is_empty() else Vector2(track[-1][1], track[-1][2])
	var d := Vector2(c) - from
	track.append([["jump", "bales", "water", "poles", "barrel"][track.size() % 5], c.x, c.y, 0 if absf(d.x) > absf(d.y) else 1])
	Sfx.near("tick")
	_say()


func _tool(i: int) -> Rect2:
	return Rect2(Vector2(18, 30 + i * 96), Vector2(156, 86))


func _ride() -> Rect2:
	return Rect2(Vector2(18, 522), Vector2(156, 88))


func click(p: Vector2, right: bool) -> void:
	for i in THINGS.size():
		if _tool(i).has_point(p):
			chosen = THINGS.keys()[i]
			task = THINGS[chosen]
			Sfx.near("tick")
			return
	if _ride().has_point(p):
		if enough():
			go()
		else:
			_say()
			Sfx.near("thunk")
		return
	var c := Vector2i(((p - AT) / CELL).floor())
	if c.x < 0 or c.y < 0 or c.x >= COLS or c.y >= ROWS or p.x < AT.x or p.y < AT.y:
		return
	var here := track.find_custom(func(q: Array) -> bool: return q[1] == c.x and q[2] == c.y)
	if here >= 0:
		if right:
			track.remove_at(here)
		else:
			track[here][3] = 1 - int(track[here][3])
	elif not right:
		if track.size() >= 16:
			task = ["Sixteen is plenty for one horse!", "Szesnaście wystarczy dla jednego konia!"]
			return
		track.append([chosen, c.x, c.y, 0])
	Sfx.near("tick")
	_say()


func go() -> void:
	town.life.told["track"] = track.duplicate(true)
	town.life.save()
	var l := level
	var r: Node = town.ranch
	hud.close()
	r.start(l, track)


func mid(q: Array) -> Vector2:
	return AT + (Vector2(q[1], q[2]) + Vector2.ONE * 0.5) * CELL


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + AT - Vector2(12, 12), Vector2(COLS, ROWS) * CELL + Vector2(24, 24)), Color("8a5a2e"))
	draw_rect(Rect2(o + AT, Vector2(COLS, ROWS) * CELL), Color("e2c48c"))
	for x in COLS:
		for y in ROWS:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(o + AT + Vector2(x, y) * CELL, Vector2(CELL, CELL)), Color("dcbc80"))
	var start := AT + Vector2(0.5, 5.5) * CELL
	var line := PackedVector2Array([o + start])
	for q: Array in track:
		line.append(o + mid(q))
	if line.size() > 1:
		draw_polyline(line, Color(1, 1, 1, 0.75), 5.0, true)
	label(o + start + Vector2(0, 4), Words.two("START", "START"), 20, UI.RED, 90)
	for i in track.size():
		var q: Array = track[i]
		picture(o + mid(q), q[0], q[3], 1.0)
		draw_circle(o + mid(q) + Vector2(29, -29), 14, UI.SKY)
		label(o + mid(q) + Vector2(29, -29), str(i + 1), 18, Color.WHITE, 40)
	for i in THINGS.size():
		var b := _tool(i)
		b.position += o
		var k: String = THINGS.keys()[i]
		draw_style_box(UI.style(Color("fff6df") if k != chosen else Color("ffe08a"), 14, 0.0, UI.INK if k != chosen else UI.RED, 3), b)
		picture(b.get_center() - Vector2(0, 9), k, 0, 0.85)
		label(b.get_center() + Vector2(0, 31), [Words.two("Barrel", "Beczka"), Words.two("Poles", "Słupki"), Words.two("Fence", "Płotek"), Words.two("Bales", "Bele"), Words.two("Water", "Woda")][i], 16, UI.INK, 150)
	var b := _ride()
	b.position += o
	draw_style_box(UI.style(UI.GREEN if enough() else Color(0.6, 0.6, 0.6), 18, 0.0, Color.WHITE, 3), b)
	label(b.get_center(), Words.two("Ride!", "Jedziemy!"), 27, Color.WHITE, 150)


func picture(c: Vector2, k: String, turn: int, s: float) -> void:
	draw_set_transform(c, turn * PI * 0.5, Vector2.ONE * s)
	match k:
		"barrel":
			draw_circle(Vector2.ZERO, 20, Color("3a6ea8"))
			draw_circle(Vector2.ZERO, 15, Color("5a8ec8"))
			draw_arc(Vector2.ZERO, 32, -0.4, 4.6, 30, Color(1, 1, 1, 0.8), 4.0)
		"poles":
			for y: float in [-26.0, 26.0]:
				draw_circle(Vector2(0, y), 9, UI.RED)
				draw_circle(Vector2(0, y), 4, Color.WHITE)
		"jump":
			for y: float in [-30.0, 30.0]:
				draw_rect(Rect2(-6, y - 6, 12, 12), Color("7a4a22"))
			for i in 6:
				draw_rect(Rect2(-4, -26 + i * 8.7, 8, 8.7), UI.RED if i % 2 == 0 else Color.WHITE)
		"bales":
			for i in 3:
				draw_rect(Rect2(-13, -31 + i * 21, 26, 19), Color("d9b04a"))
				draw_line(Vector2(-13, -22 + i * 21), Vector2(13, -22 + i * 21), Color("a87a2a"), 2.5)
		"water":
			draw_rect(Rect2(-17, -32, 34, 64), Color("3a8ac8"))
			for i in 4:
				draw_arc(Vector2(-6 + 10 * (i % 2), -22 + i * 15), 6, 0.2, PI - 0.2, 8, Color(1, 1, 1, 0.8), 2.0)
	draw_set_transform(Vector2.ZERO)
