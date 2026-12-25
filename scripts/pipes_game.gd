extends "res://scripts/puzzle.gd"
## Turning pieces until something can flow (asked: "getting the water to flow correctly in different valves and drainage"): theme "water": channels and valves at the dam, for Ewa the engineer; theme "wire": the circuit in the science centre.
## There's always a way: the puzzle's made from its answer. From the second level on nothing may leak out of an open end; on the third (water) the village has to stay dry.

const D := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]          # a piece's ends: bits 1 up, 2 right, 4 down, 8 left
const SIZE := [Vector2i(), Vector2i(5, 4), Vector2i(7, 5), Vector2i(9, 6)]
const GOALS := [0, 1, 2, 3]
var theme_ := "water"
var n := Vector2i(5, 4)
var tiles: Array = []                     # what each piece's ends are now
var answer: Array = []
var turned: Array = []                    # for the eye: how far it's still turning
var from := Vector2i()
var goals: Array[Vector2i] = []
var village := Vector2i(-1, -1)
var wet := {}
var leaks: Array = []
var cell := 90.0
var o := Vector2()
var _done_t := -1.0


func fresh() -> void:
	id = "ewa" if theme_ == "water" else "ex:circuit"
	if theme_ == "water":
		task = [["", ""], ["Turn the pieces so that the water gets from the river to the field.", "Obracaj elementy, żeby woda popłynęła z rzeki na pole."], ["Lead the water to both fields. Nothing may leak!", "Doprowadź wodę na oba pola. Nic nie może wyciekać!"], ["Water for all three fields. No leaks, and the village stays dry!", "Woda na wszystkie trzy pola. Bez przecieków, a wieś ma zostać sucha!"]][level]
	else:
		task = [["", ""], ["Turn the wires so that the current gets from the battery to the lamp.", "Obracaj przewody, żeby prąd dotarł z baterii do żarówki."], ["Light both lamps. No loose ends!", "Zapal obie żarówki. Żadnych luźnych końców!"], ["Light all three lamps. No loose ends!", "Zapal wszystkie trzy żarówki. Żadnych luźnych końców!"]][level]
	n = SIZE[level]
	_done_t = -1.0
	cell = minf((wide - 70.0) / n.x, (high - 50.0) / n.y)
	o = (Vector2(wide, high) - Vector2(n) * cell) * 0.5
	for tries in 200:
		if _make():
			break
	_flow()


func at(c: Vector2i) -> int:
	return c.y * n.x + c.x


func _in(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < n.x and c.y < n.y


func _make() -> bool:
	answer.clear()
	answer.resize(n.x * n.y)
	answer.fill(0)
	goals.clear()
	from = Vector2i(0, rng.randi_range(0, n.y - 1))
	var spots: Array = []
	for y in n.y:
		spots.append(Vector2i(n.x - 1, y))
	spots.shuffle()
	for g in GOALS[level]:
		goals.append(spots[g])
	var tree: Array[Vector2i] = [from]
	for g: Vector2i in goals:                                       # from each goal wander back until you meet what's there already
		if g in tree:
			return false
		var path: Array[Vector2i] = [g]
		var c := g
		for k in 90:
			var ways: Array = []
			for d in 4:
				var q: Vector2i = c + D[d]
				if _in(q) and not q in path and not q in goals and not (q == from and level > 1 and answer[at(from)] != 0):
					ways.append([rng.randf() + (0.55 if d == 3 else 0.0), q])
			if ways.is_empty():
				return false
			ways.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			c = ways[0][1]
			path.append(c)
			if c in tree:
				break
		if not path[-1] in tree:
			return false
		for i in path.size() - 1:
			var d: int = D.find(path[i + 1] - path[i])
			answer[at(path[i])] |= 1 << d
			answer[at(path[i + 1])] |= 1 << ((d + 2) % 4)
			if not path[i] in tree:
				tree.append(path[i])
	for g: Vector2i in goals:
		if not answer[at(g)] in [1, 2, 4, 8]:
			return false
	village = Vector2i(-1, -1)
	if level == 3 and theme_ == "water":
		for k in 60:
			var c := Vector2i(rng.randi_range(2, n.x - 3), rng.randi_range(0, n.y - 1))
			if not c in tree:
				village = c
				break
		if village.x < 0:
			return false
	if tree.size() < [0, 6, 12, 20][level]:
		return false
	tiles = answer.duplicate()
	turned.resize(tiles.size())
	turned.fill(0.0)
	for i in tiles.size():
		var c := Vector2i(i % n.x, i / n.x)
		if c == village:
			tiles[i] = 15
		elif tiles[i] == 0:
			tiles[i] = [3, 5, 3, 7][rng.randi() % 4]
		if _turns(c):
			for k in rng.randi_range(0, 3):
				tiles[i] = _turn(tiles[i])
	_flow()
	return not _solved()


func _turns(c: Vector2i) -> bool:
	return c != from and not c in goals and c != village


static func _turn(b: int) -> int:
	return ((b << 1) | (b >> 3)) & 15


func _flow() -> void:
	wet.clear()
	leaks.clear()
	var todo: Array = [from]
	wet[from] = 0
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		for d in 4:
			if tiles[at(c)] & (1 << d):
				var q: Vector2i = c + D[d]
				if _in(q) and tiles[at(q)] & (1 << ((d + 2) % 4)):
					if not wet.has(q):
						wet[q] = int(wet[c]) + 1
						todo.append(q)
				else:
					leaks.append([c, d])


func _solved() -> bool:
	return goals.all(func(g: Vector2i) -> bool: return wet.has(g)) and (level == 1 or leaks.is_empty()) and not wet.has(village)


func click(p: Vector2, right: bool) -> void:
	var c := Vector2i(((p - o) / cell).floor())
	if _done_t >= 0.0 or not _in(c) or (p - o).x < 0.0 or (p - o).y < 0.0:
		return
	if not _turns(c):
		Sfx.near("thunk", -8.0)
		return
	turn(c, 3 if right else 1)


func turn(c: Vector2i, times := 1) -> void:
	for k in times:
		tiles[at(c)] = _turn(tiles[at(c)])
	turned[at(c)] = -PI * 0.5 if times == 1 else PI * 0.5
	Sfx.near("tick")
	_flow()
	if _solved():
		_done_t = 1.1
		Sfx.near("splash" if theme_ == "water" else "coin")


## Puts one piece right that isn't
func tip() -> void:
	var wrong: Array = []
	for i in tiles.size():
		if answer[i] != 0 and tiles[i] != answer[i]:
			wrong.append(Vector2i(i % n.x, i / n.x))
	if wrong.is_empty() or _done_t >= 0.0:
		return
	wrong.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a - from).length() < Vector2(b - from).length())
	var c: Vector2i = wrong[0]
	for k in 4:
		if tiles[at(c)] == answer[at(c)]:
			break
		turn(c)


func step(dt: float) -> void:
	for i in turned.size():
		turned[i] = move_toward(turned[i], 0.0, dt * 9.0)
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			if theme_ == "water":
				win(["The water's flowing!", "Woda płynie!"], [["", ""], ["Water only ever runs downhill. An engineer who builds a channel lets it drop a few centimetres for every hundred metres.", "Woda zawsze płynie w dół. Inżynier buduje kanał tak, żeby na każde sto metrów opadał o kilka centymetrów."], ["Behind the great dam there are ditches and valves like these: they drain the fields after rain.", "Za wielką zaporą są rowy i zasuwy podobne do tych: odprowadzają wodę z pól po deszczu."], ["A flood never goes away by itself: you have to decide where the water may go. That's what the reservoir's for.", "Powódź sama nie znika: trzeba zdecydować, dokąd woda może popłynąć. Po to jest zbiornik."]][level])
			else:
				win(["Let there be light!", "Jest światło!"], [["", ""], ["Current only flows in a closed circle: out of the battery, through the lamp, and back again.", "Prąd płynie tylko w zamkniętym obwodzie: z baterii, przez żarówkę i z powrotem."], ["At home every lamp has its own branch, so that one can go out and the others stay on.", "W domu każda lampa ma swoją gałąź obwodu. Jedna może zgasnąć, a inne świecą dalej."], ["Copper carries current very well. That's why it's inside nearly every cable.", "Miedź świetnie przewodzi prąd. Dlatego jest prawie w każdym kablu."]][level])


func paint(r: Rect2) -> void:
	var a := r.position + o
	var water := theme_ == "water"
	for i in tiles.size():
		var c := Vector2i(i % n.x, i / n.x)
		var q := Rect2(a + Vector2(c) * cell, Vector2.ONE * cell).grow(-3.0)
		var fixed := not _turns(c)
		draw_style_box(UI.style((Color("a8c686") if water else Color("2b3350")) if not fixed else (Color("8fb573") if water else Color("3a4468")), 10, 0.0, Color(0, 0, 0, 0.14), 2), q)
		var m := q.get_center()
		var on := wet.has(c)
		if c == village:
			_village(m, on)
			continue
		var dry := Color("8b6b4a") if water else Color("8e97b3")
		var flow := Color("2f8fe0") if water else Color(1.0, 0.82, 0.25)
		var th := cell * (0.30 if water else 0.12)
		for pass_ in 2:
			for d in 4:
				if tiles[i] & (1 << d):
					var v := Vector2(D[d]).rotated(turned[i]) * cell * 0.5
					draw_line(m, m + v, dry.darkened(0.25) if pass_ == 0 else (flow if on else dry), th + (8.0 if pass_ == 0 else 0.0))
			draw_circle(m, th * 0.5 + (4.0 if pass_ == 0 else 0.0), dry.darkened(0.25) if pass_ == 0 else (flow if on else dry))
		if on and not fixed:                                          # it moves
			for d in 4:
				if tiles[i] & (1 << d) and turned[i] == 0.0:
					var k := fposmod(t * 1.3 + int(wet[c]) * 0.35, 1.0)
					draw_circle(m + Vector2(D[d]) * cell * 0.5 * k, th * 0.16, Color(1, 1, 1, 0.65 * (1.0 - k)))
		if not fixed and water:
			draw_circle(m, cell * 0.10, Color("c0392b"))                  # the valve's wheel
			for k in 3:
				var v := Vector2.from_angle(turned[i] + k * PI / 3.0) * cell * 0.10
				draw_line(m - v, m + v, Color("7c1f15"), 3.0)
		if c == from:
			_source(m, water)
		elif c in goals:
			_goal(m, on, water)
	for q: Array in leaks if level > 1 else []:
		var m := a + (Vector2(q[0]) + Vector2.ONE * 0.5) * cell + Vector2(D[q[1]]) * cell * 0.47
		for k in 4:
			var g := fposmod(t * 1.6 + k * 0.25, 1.0)
			draw_circle(m + Vector2(D[q[1]]) * g * 12.0 + Vector2(sin(k * 2.0) * 6.0, g * 9.0), 4.0 * (1.0 - g) + 1.0, Color("2f8fe0") if water else Color(1.0, 0.9, 0.3))


func _source(m: Vector2, water: bool) -> void:
	var s := cell * 0.34
	if water:
		draw_circle(m, s, Color("1f6fb8"))
		for i in 3:
			var y := (i - 1) * s * 0.5
			var pts := PackedVector2Array()
			for k in 9:
				pts.append(m + Vector2((k / 8.0 - 0.5) * s * 1.3, y + sin(k * 1.5 + t * 4.0) * 3.0))
			draw_polyline(pts, Color(1, 1, 1, 0.85), 3.0, true)
	else:
		draw_style_box(UI.style(Color("2f9e57"), 6, 0.0), Rect2(m - Vector2(s, s * 0.6), Vector2(s * 1.7, s * 1.2)))
		draw_style_box(UI.style(Color("d9a62b"), 3, 0.0), Rect2(m + Vector2(s * 0.7, -s * 0.25), Vector2(s * 0.3, s * 0.5)))
		label(m - Vector2(s * 0.45, 0), "–", 26, Color.WHITE, 40)
		label(m + Vector2(s * 0.30, 0), "+", 26, Color.WHITE, 40)


func _goal(m: Vector2, on: bool, water: bool) -> void:
	var s := cell * 0.30
	if water:
		draw_style_box(UI.style(Color("6aa84f") if on else Color("c9a35c"), 8, 0.0, Color("5a4526"), 3), Rect2(m - Vector2(s, s), Vector2(s, s) * 2.0))
		for i in 3:
			for j in 3:
				var p := m + Vector2((i - 1) * s * 0.6, (j - 1) * s * 0.6 + 5.0)
				var h := s * (0.42 if on else 0.16)
				draw_line(p, p - Vector2(0, h), Color("2d6a1f") if on else Color("8a6a30"), 3.0)
				if on:
					draw_circle(p - Vector2(0, h), 4.5, Color("ffd23c"))
	else:
		if on:
			draw_circle(m, s * 1.7, Color(1.0, 0.92, 0.5, 0.35 + 0.08 * sin(t * 9.0)))
		draw_circle(m - Vector2(0, s * 0.15), s * 0.85, Color(1.0, 0.94, 0.55) if on else Color(0.72, 0.76, 0.82))
		draw_style_box(UI.style(Color("6b7080"), 3, 0.0), Rect2(m + Vector2(-s * 0.36, s * 0.55), Vector2(s * 0.72, s * 0.5)))


func _village(m: Vector2, on: bool) -> void:
	var s := cell * 0.17
	if on:
		draw_circle(m, cell * 0.44, Color("2f8fe0"))
	for q: Array in [[Vector2(-1.1, 0.5), Color("e8c98d")], [Vector2(1.0, 0.7), Color("f2efe6")], [Vector2(0.0, -0.7), Color("d99a7a")]]:
		var p: Vector2 = m + q[0] * s * 1.25
		draw_rect(Rect2(p - Vector2(s * 0.75, 0), Vector2(s * 1.5, s)), q[1])
		draw_colored_polygon(PackedVector2Array([p + Vector2(-s, 0), p + Vector2(s, 0), p + Vector2(0, -s)]), Color("b5432f"))
