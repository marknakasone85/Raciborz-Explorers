extends "res://scripts/puzzle.gd"
## The pierogi contest with Pani Róża (asked: "the pierogi contest"). First cut: get as many rounds as you need out of one sheet of dough. Then close them: the thumb runs along the edge, press Space at every mark; a gap, and the filling
## leaks out in the pot. Pani Róża makes hers at the same time: be done before her.
const NEED := [5, 6, 7]                    # what has to come out of the dough
const PINCH := [5, 7, 9]                   # pinches along one edge
const HERS := [70.0, 62.0, 56.0]           # how long she takes for all of them
const R := [76.0, 70.0, 64.0]
const FILL := [[Color("f2e3b0"), "potatoes and white cheese", "z ziemniakami i twarogiem"], [Color("8a6a4a"), "cabbage and mushrooms", "z kapustą i grzybami"], [Color("5a4a8a"), "bilberries", "z jagodami"]]
var stage := 0
var dough := PackedVector2Array()
var cuts: Array = []
var need := 5
var now := 0                               # which one you're closing
var marks: Array = []                      # closed or not
var thumb := 0.0
var way := 1.0
var clock := 0.0
var miss := 0.0
var _shut_t := 0.0
var _hover := Vector2.ZERO


func fresh() -> void:
	id = "roza"
	stage = 0
	clock = 0.0
	now = 0
	for tries in 60:                                                  # (a sheet out of which it can really be done: somebody careful has tried)
		_roll()
		need = NEED[level - 1]
		cuts.clear()
		var spare: int = [1, 1, 0][level - 1]
		while true:
			var p := best_spot()
			if p == Vector2.INF:
				break
			cuts.append(p)
		if cuts.size() >= need + spare:
			break
	cuts.clear()
	task = ["Cut %d rounds out of the dough. Close together, or it won't be enough!" % need, "Wytnij z ciasta %d krążków. Ciasno, żeby starczyło!" % need]


func again() -> void:
	if stage == 0:
		cuts.clear()
	else:
		fresh()


func _roll() -> void:
	dough.clear()
	var a := rng.randf() * TAU
	for i in 60:
		var g := TAU * i / 60.0
		var k: float = 1.0 + 0.09 * sin(g * 2.0 + a) + 0.06 * sin(g * 3.0 + a * 2.0)
		dough.append(Vector2(380, 310) + Vector2(cos(g) * [285.0, 280.0, 268.0][level - 1], sin(g) * [205.0, 200.0, 190.0][level - 1]) * k)


func fits(p: Vector2) -> bool:
	var r: float = R[level - 1]
	if cuts.any(func(q: Vector2) -> bool: return q.distance_to(p) < r * 2.0 - 1.0):
		return false
	for i in 20:
		if not Geometry2D.is_point_in_polygon(p + Vector2.from_angle(TAU * i / 20.0) * r * 0.985, dough):
			return false
	return true


## The place that wastes the least: touching the most edges
func best_spot() -> Vector2:
	var r: float = R[level - 1]
	var best := Vector2.INF
	var much := -1.0
	for x in range(80, 700, 9):
		for y in range(90, 540, 9):
			var p := Vector2(x, y)
			if not fits(p):
				continue
			var s := 0.0
			for i in 16:                                                # how much of what's just outside it is no good anyway
				var q := p + Vector2.from_angle(TAU * i / 16.0) * r * 1.22
				if not Geometry2D.is_point_in_polygon(q, dough) or cuts.any(func(c: Vector2) -> bool: return c.distance_to(q) < r):
					s += 1.0
			s -= x * 0.0005
			if s > much:
				much = s
				best = p
	return best


func click(p: Vector2, _right: bool) -> void:
	if stage == 0:
		for i in cuts.size():
			if cuts[i].distance_to(p) < R[level - 1] * 0.8:                # (put it back)
				cuts.remove_at(i)
				Sfx.near("tick")
				return
		if fits(p):
			cuts.append(p)
			Sfx.near("thunk", -10.0)
			if cuts.size() >= need:
				_fill()
		else:
			Sfx.near("tick", -6.0)
	else:
		pinch()


func _fill() -> void:
	stage = 1
	clock = 0.0
	now = 0
	_new()
	Sfx.near("coin")
	task = ["Close them before Pani Róża does! Space when the thumb is on a mark.", "Zlep je szybciej niż pani Róża! Spacja, gdy kciuk jest na kresce."]
	Sfx.read(Words.pick(task))


func _new() -> void:
	marks = range(PINCH[level - 1]).map(func(_i: int) -> bool: return false)
	thumb = -0.12
	way = 1.0


func _input(e: InputEvent) -> void:
	if not over and stage == 1 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		pinch()


func mark_at(i: int) -> float:
	return (i + 0.5) / float(marks.size())


func pinch() -> void:
	if stage != 1 or _shut_t > 0.0 or miss > 0.0:
		return
	for i in marks.size():
		if absf(mark_at(i) - thumb) < 0.048 and not marks[i]:
			marks[i] = true
			Sfx.near("tick")
			if marks.all(func(q: bool) -> bool: return q):
				_shut_t = 0.45
				Sfx.near("coin", -8.0)
			return
	miss = 0.45                                                          # (a hole: the thumb waits a moment)
	Sfx.near("thunk", -8.0)


func tip() -> void:
	if stage == 0:
		var p := best_spot()
		if p == Vector2.INF:
			task = ["No room for another one. Click a round to put it back, or begin again.", "Nie ma już miejsca. Kliknij krążek, żeby go odłożyć, albo zacznij od nowa."]
		else:
			click(p, false)
	else:
		clock = maxf(0.0, clock - 6.0)
		task = ["Pani Róża stops for a sip of tea. Hurry!", "Pani Róża popija herbatę. Teraz szybko!"]


func hers() -> float:                                                  # how many she's closed
	return clock / HERS[level - 1] * need


func step(dt: float) -> void:
	_hover = get_local_mouse_position() - board.position
	if stage == 0:
		return
	clock += dt
	if _shut_t > 0.0:
		_shut_t -= dt
		if _shut_t <= 0.0:
			now += 1
			if now >= need:
				var f: Array = FILL[level - 1]
				var plate: bool = town.makers.plates_made(1) > 0                 # (Pan Alojzy swaps for it; four a day)
				win(["%d pierogi, and not one leaks!" % need, "Pierogi zlepione: %d. Żaden nie przecieka!" % need], ["Pani Róża bows to you. " + ("You take a plate of them home: with %s." if plate else "You've four plates at home from today already, so these are for the neighbours: with %s.") % f[1] + " In the pot they sink at first, and float up when they're done.",
					"Pani Róża kłania ci się w pas. " + ("Dostajesz talerz na wynos: pierogi %s." if plate else "Cztery talerze na dziś już masz, więc te zjedzą sąsiedzi: pierogi %s.") % f[2] + " We wrzątku najpierw toną, a gdy są gotowe, wypływają."])
				return
			_new()
	elif miss > 0.0:
		miss -= dt
	else:
		thumb += dt * way * [0.46, 0.54, 0.62][level - 1]
		if thumb > 1.10:
			way = -1.0
		elif thumb < -0.12:
			way = 1.0
	if hers() >= need:
		lose(["Pani Róża was quicker", "Pani Róża była szybsza"], ["She's been making pierogi for fifty years! You'd closed %d of %d. Once more?" % [now, need], "Lepi pierogi od pięćdziesięciu lat! U ciebie gotowe: %d z %d. Jeszcze raz?" % [now, need]])


func paint(r: Rect2) -> void:
	var o := r.position
	for i in 7:                                                        # a wooden board, flour on it
		draw_rect(Rect2(o + Vector2(12, 12 + i * 82.4), Vector2(wide - 24, 81)), Color("d8b483").darkened(0.03 * float(i % 3)))
	if stage == 0:
		draw_circle(o + Vector2(380, 310), 292, Color(1, 1, 1, 0.16))
		var p := PackedVector2Array()
		for q in dough:
			p.append(o + q)
		var low := PackedVector2Array()
		for q in p:
			low.append(q + Vector2(4, 9))
		draw_colored_polygon(low, Color(0.35, 0.22, 0.10, 0.30))
		draw_colored_polygon(p, Color("f6ecd2"))
		p.append(p[0])
		draw_polyline(p, Color("dcc99c"), 5.0, true)
		var rr: float = R[level - 1]
		for c: Vector2 in cuts:
			draw_circle(o + c, rr, Color("e2c795"))
			draw_circle(o + c + Vector2(0, -3), rr - 3, Color("fbf4e0"))
			draw_arc(o + c, rr, 0, TAU, 40, Color("b99a62"), 3.0, true)
		if Rect2(20, 20, 720, 560).has_point(_hover):
			var good := fits(_hover)
			draw_arc(o + _hover, rr, 0, TAU, 44, UI.GREEN if good else UI.RED, 5.0, true)
		draw_style_box(UI.style(UI.PAPER, 18, 0.0, UI.GOLD, 4), Rect2(o + Vector2(752, 70), Vector2(200, 170)))
		label(o + Vector2(852, 110), Words.two("Rounds", "Krążki"), 26, UI.INK, 190)
		label(o + Vector2(852, 175), "%d / %d" % [cuts.size(), need], 50, UI.GREEN, 190)
		draw_set_transform(o + Vector2(852, 430), 0.5)                     # a rolling pin
		draw_style_box(UI.style(Color("b8864e"), 20, 0.0, Color("7d5a30"), 3), Rect2(-34, -120, 68, 240))
		for e: float in [-1.0, 1.0]:
			draw_style_box(UI.style(Color("8f6535"), 12, 0.0), Rect2(-12, 120 if e > 0 else -164, 24, 44))
		draw_set_transform(Vector2.ZERO)
		return
	_one(o + Vector2(wide * 0.5, 300))
	for side in 2:                                                       # two plates: yours and hers
		var q := o + Vector2(140 if side == 0 else wide - 140, 250)
		draw_circle(q + Vector2(3, 8), 112, Color(0.3, 0.2, 0.1, 0.25))
		draw_circle(q, 112, Color("eef1f4"))
		draw_arc(q, 98, 0, TAU, 50, Color("4b78b8"), 6.0, true)
		var n := now if side == 0 else int(hers())
		for i in n:
			_small(q + Vector2.from_angle(i * 2.4) * (0.0 if i == 0 else 58.0), 34.0, 0.4 * i)
		label(q + Vector2(0, -140), Words.two("You", "Ty") if side == 0 else "Pani Róża", 28, UI.INK, 220)
		label(q + Vector2(0, 146), "%d / %d" % [n, need], 30, UI.GREEN if side == 0 else UI.RED, 220)
	draw_style_box(UI.style(Color("e9dfc8"), 12, 0.0, Color("8a6a43"), 3), Rect2(o + Vector2(40, 540), Vector2(wide - 80, 26)))
	draw_style_box(UI.style(UI.RED, 10, 0.0), Rect2(o + Vector2(43, 543), Vector2(maxf(20.0, (wide - 86) * minf(1.0, hers() / need)), 20)))
	draw_style_box(UI.style(UI.GREEN, 10, 0.0), Rect2(o + Vector2(43, 543), Vector2(maxf(1.0, (wide - 86) * now / float(need)), 9)))


func edge(k: float) -> Vector2:                                         # along the round edge of the half-moon, from the left to the right
	var a := PI - PI * clampf(k, -0.06, 1.06)
	return Vector2(cos(a) * 200.0, 60.0 - sin(a) * 190.0)


func _one(c: Vector2) -> void:
	var p := PackedVector2Array()
	for i in 41:
		p.append(c + edge(i / 40.0))
	for i in 21:                                                        # the fold bulges a little
		var x := lerpf(1.0, -1.0, i / 20.0)
		p.append(c + Vector2(x * 200.0, 60.0 + 26.0 * (1.0 - x * x)))
	var low := PackedVector2Array()
	for q in p:
		low.append(q + Vector2(4, 10))
	draw_colored_polygon(low, Color(0.35, 0.22, 0.10, 0.30))
	draw_colored_polygon(p, Color("f7edd3"))
	var f: Color = FILL[level - 1][0]
	draw_set_transform(c + Vector2(0, 4), 0.0, Vector2(1.0, 0.72))
	draw_circle(Vector2.ZERO, 118, Color(f, 0.45))
	draw_circle(Vector2(0, 6), 96, Color(f, 0.55))
	draw_set_transform(Vector2.ZERO)
	for i in marks.size():
		var a := edge(mark_at(i))
		var d := (a - Vector2(0, 60)).normalized()
		if marks[i]:
			for e: float in [-0.022, 0.0, 0.022]:
				var b := edge(mark_at(i) + e)
				draw_line(c + b * 1.0 - d * 24.0, c + b, Color("cdb37a"), 5.0, true)
		else:
			draw_line(c + a - d * 20.0, c + a + d * 12.0, UI.RED, 6.0, true)
	if _shut_t <= 0.0:
		var q := c + edge(thumb)
		var d := (edge(thumb) - Vector2(0, 60)).normalized()
		var press := 10.0 if miss > 0.0 else 0.0
		draw_line(q + d * (74 - press), q + d * (16 - press), Color("d9a37e"), 40.0)
		draw_circle(q + d * (16 - press), 20, Color("eabf9a") if miss <= 0.0 else Color("e08a7a"))
		draw_circle(q + d * (12 - press), 10, Color("f6d9c4"))
	else:
		label(c + Vector2(0, -190), Words.two("Shut tight!", "Szczelny!"), 34, UI.GREEN)


func _small(p: Vector2, s: float, turn: float) -> void:
	var q := PackedVector2Array()
	for i in 17:
		q.append(p + Vector2(cos(PI + PI * i / 16.0), sin(PI + PI * i / 16.0) * 0.95).rotated(turn) * s)
	draw_colored_polygon(q, Color("f7edd3"))
	draw_polyline(q, Color("cdb37a"), 5.0, true)
	draw_line(q[0], q[16], Color("e8d6a8"), 4.0, true)
