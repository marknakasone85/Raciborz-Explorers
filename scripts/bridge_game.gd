extends "res://scripts/puzzle.gd"
## A bridge out of matches on Pan Leszek's table by the Zamkowy bridge: click one ball of plasticine and then the one next to it, and there's a match between them; then something drives over it.
## It's worked out for real (every match a stiff stick, every ball a hinge): without triangles it folds, and the match that's pushed or pulled too hard snaps. Nothing's lost: mend it and try again.
## Up is minus, as on the screen: row -1 is over the road, row 1 under it.

const N := [0, 4, 5, 6]                    # how many matches long the road is
const MOST := [0, 11, 14, 17]              # so many matches in the box
const STRONG := [0.0, 1.40, 1.40, 1.45]    # this much of the load on one match, and it snaps
const PULL := Color("2f7fd0")
const PUSH := Color("d8432f")
var n := 4
var gap := 160.0
var o := Vector2()
var sticks: Array = []                     # [Vector2i, Vector2i]
var hand := Vector2i(-99, -99)
var driving := -1.0                       # where the wheels are, in matches from the left bank; -1: standing
var bent := {}                             # how far each ball's moved
var force := {}                            # stick -> pulled (+) or pushed (-)
var broken: Array = []
var fall := 0.0
var tries := 0
var _go: Button
var _won := -1.0


func _ready() -> void:
	super()
	_go = UI.button(Words.two("Drive!", "Jedź!"), _drive, UI.GREEN, 24, 60)
	_go.name = "Go"
	_buttons.add_child(_go)
	_buttons.move_child(_go, 0)


func fresh() -> void:
	id = "leszek"
	n = N[level]
	task = [["", ""], ["Build a bridge that carries the Maluch: click one ball, then the next.", "Zbuduj most, który utrzyma Malucha: kliknij jedną kulkę, a potem sąsiednią."],
		["A longer bridge, and here comes the bus!", "Dłuższy most, a jedzie autobus!"], ["A boat has to fit underneath: build only above the road. The steam engine's waiting!", "Pod spodem musi przepłynąć łódka: buduj tylko nad drogą. Parowóz już czeka!"]][level]
	gap = minf(170.0, 690.0 / n)
	o = Vector2((wide - gap * n) * 0.5, 330.0)
	sticks.clear()
	tries = 0
	_still()
	broken.clear()


func again() -> void:
	fresh()


func _still() -> void:
	driving = -1.0
	_won = -1.0
	fall = 0.0
	hand = Vector2i(-99, -99)
	bent.clear()
	force.clear()


func is_ball(c: Vector2i) -> bool:
	return c.x >= 0 and c.x <= n and c.y >= -1 and c.y <= (0 if level == 3 else 1)


func banks() -> Array:
	return [Vector2i(0, 0), Vector2i(n, 0), Vector2i(0, 1), Vector2i(n, 1)]


func road() -> Array:
	var a: Array = []
	for i in n:
		a.append([Vector2i(i, 0), Vector2i(i + 1, 0)])
	return a


func at(c: Vector2i) -> Vector2:
	return o + Vector2(c) * gap


func has_(a: Vector2i, b: Vector2i) -> int:
	for i in sticks.size():
		if (sticks[i][0] == a and sticks[i][1] == b) or (sticks[i][0] == b and sticks[i][1] == a):
			return i
	return -1


func can(a: Vector2i, b: Vector2i) -> bool:
	return a != b and is_ball(a) and is_ball(b) and absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1 and not (a.y == 0 and b.y == 0)


func join(a: Vector2i, b: Vector2i) -> void:
	broken.clear()
	var i := has_(a, b)
	if i >= 0:
		sticks.remove_at(i)
		Sfx.near("paper")
	elif sticks.size() >= MOST[level]:
		Sfx.near("thunk")
	else:
		sticks.append([a, b])
		Sfx.near("tick")


func ball_at(p: Vector2) -> Vector2i:
	var c := Vector2i(((p - o) / gap).round())
	return c if is_ball(c) and at(c).distance_to(p) < gap * 0.30 else Vector2i(-99, -99)


func click(p: Vector2, right: bool) -> void:
	if driving >= 0.0:
		return
	var c := ball_at(p)
	if c.x < -50 or right:                                               # on a match: take it off
		var best := -1
		var near := 16.0
		for i in sticks.size():
			var d := Geometry2D.get_closest_point_to_segment(p, at(sticks[i][0]), at(sticks[i][1])).distance_to(p)
			if d < near:
				near = d
				best = i
		if best >= 0:
			sticks.remove_at(best)
			broken.clear()
			Sfx.near("paper")
		hand = Vector2i(-99, -99)
		return
	if hand.x > -50 and can(hand, c):
		join(hand, c)
		hand = Vector2i(-99, -99)
	else:
		hand = c if hand != c else Vector2i(-99, -99)


func _gui_input(e: InputEvent) -> void:
	super(e)
	if not over and driving < 0.0 and hand.x > -50 and e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT:          # (dragged from one ball to the next: the same)
		var c := ball_at(e.position - board.position)
		if c != hand and can(hand, c):
			join(hand, c)
			hand = Vector2i(-99, -99)


func _drive() -> void:
	if over or driving >= 0.0:
		return
	_still()
	broken.clear()
	tries += 1
	driving = 0.0
	Sfx.near("horn")


## Every ball's push and every match's pull with the wheels at x: false if it folds
func weigh(x: float) -> bool:
	var all: Array = road() + sticks
	var ix := {}
	for s: Array in all:
		for c: Vector2i in s:
			if not ix.has(c):
				ix[c] = ix.size()
	var m: int = ix.size() * 2
	var K: Array = []
	for i in m:
		var r := PackedFloat64Array()
		r.resize(m + 1)
		r[i] = 0.0001
		K.append(r)
	for s: Array in all:
		var d := Vector2(s[1] - s[0])
		var len_ := d.length()
		d /= len_
		var v := [-d.x, -d.y, d.x, d.y]
		var at_ := [ix[s[0]] * 2, ix[s[0]] * 2 + 1, ix[s[1]] * 2, ix[s[1]] * 2 + 1]
		for a in 4:
			for b in 4:
				K[at_[a]][at_[b]] += 100.0 / len_ * v[a] * v[b]
	for w: float in [x - 0.35, x + 0.35]:
		if w >= 0.0 and w <= n:
			var c := mini(int(w), n - 1)
			K[ix[Vector2i(c, 0)] * 2 + 1][m] += 0.5 * (1.0 - w + c)
			K[ix[Vector2i(c + 1, 0)] * 2 + 1][m] += 0.5 * (w - c)
	for c: Vector2i in banks():
		if ix.has(c):
			for e in 2:
				var j: int = ix[c] * 2 + e
				for i in m:
					K[i][j] = 0.0
				var r := PackedFloat64Array()
				r.resize(m + 1)
				r[j] = 1.0
				K[j] = r
	for i in m:                                                              # (it's the same both ways round and never zero in the middle: no need to swap rows)
		var ri: PackedFloat64Array = K[i]
		for j in range(i + 1, m):
			var f: float = K[j][i] / ri[i]
			if f != 0.0:
				var rj: PackedFloat64Array = K[j]
				for k in range(i, m + 1):
					rj[k] -= f * ri[k]
				K[j] = rj
	var u := PackedFloat64Array()
	u.resize(m)
	for i in range(m - 1, -1, -1):
		var q: float = K[i][m]
		for j in range(i + 1, m):
			q -= K[i][j] * u[j]
		u[i] = q / K[i][i]
	var most := 0.0
	bent.clear()
	for c: Vector2i in ix:
		var b := Vector2(u[ix[c] * 2], u[ix[c] * 2 + 1])
		most = maxf(most, b.length())
		bent[c] = b
	force.clear()
	for s: Array in all:
		var d := Vector2(s[1] - s[0])
		force[s] = 100.0 / d.length() * d.normalized().dot(bent[s[1]] - bent[s[0]])
	return most < 0.6


func worst() -> Array:
	var best: Array = []
	for s: Array in force:
		if best.is_empty() or absf(force[s]) > absf(force[best]):
			best = s
	return best


func step(dt: float) -> void:
	if _won >= 0.0:
		_won += dt
		if _won > 0.9:
			win([["", ""], ["It holds!", "Trzyma!"], ["The bus is across!", "Autobus po drugiej stronie!"], ["What a bridge!", "Ale most!"]][level],
				[["", ""], ["A square made of matches folds. A triangle can't: that's why bridges, cranes and roofs are full of triangles.", "Kwadrat z zapałek łatwo się składa. Trójkąt nie może: dlatego w mostach, dźwigach i dachach jest pełno trójkątów."],
				["Blue matches were being pulled, red ones were being pushed. In a good bridge everybody carries a little.", "Niebieskie zapałki były rozciągane, a czerwone ściskane. W dobrym moście każda niesie po trochu."],
				["A frame like this one is called a truss. Look out for them when you go under a railway bridge!", "Taka konstrukcja to kratownica. Poszukaj jej, kiedy będziesz przechodzić pod mostem kolejowym!"]][level])
		return
	if driving < 0.0:
		return
	if fall > 0.0:
		fall += dt
		if fall > 2.4:
			var b := broken.duplicate()
			_still()
			broken = b
		return
	driving += dt * n / 5.0
	if driving > n + 0.5:
		_won = 0.0
		driving = n + 0.5
		weigh(driving)
		return
	var stands := weigh(driving)
	var s := worst()
	if not stands or absf(force[s]) > STRONG[level]:
		fall = 0.01
		broken = [s] if stands else []
		Sfx.near("crack" if stands else "thunk")


## A bridge that holds: a frame over the road. The tip puts in one of its matches, or takes out one that isn't in it when the box is empty
func answer() -> Array:
	var a: Array = [[Vector2i(0, 0), Vector2i(1, -1)], [Vector2i(n, 0), Vector2i(n - 1, -1)]]
	for i in range(1, n - 1):
		a.append([Vector2i(i, -1), Vector2i(i + 1, -1)])
		a.append([Vector2i(i, -1), Vector2i(i + 1, 0)] if i + 0.5 < n * 0.5 else [Vector2i(i, 0), Vector2i(i + 1, -1)])
	for i in range(1, n):
		a.append([Vector2i(i, 0), Vector2i(i, -1)])
	return a


func tip() -> void:
	if driving >= 0.0:
		return
	hand = Vector2i(-99, -99)
	var a := answer()
	if sticks.size() >= MOST[level]:
		for s: Array in sticks:
			if not a.any(func(q: Array) -> bool: return (q[0] == s[0] and q[1] == s[1]) or (q[0] == s[1] and q[1] == s[0])):
				join(s[0], s[1])
				return
	for q: Array in a:
		if has_(q[0], q[1]) < 0:
			join(q[0], q[1])
			return


# ------------------------------------------------------------------ the picture
func _where(c: Vector2i) -> Vector2:
	var p := at(c)
	if bent.has(c):
		p += (bent[c] as Vector2).limit_length(0.5) * gap * (2.0 if fall <= 0.0 else 1.0)          # (twice as much as it really bends, so that you see it)
	if fall > 0.0 and not c in banks():
		p.y += minf(fall * fall * 320.0, 240.0 - c.y * gap * 0.3 - (p.y - o.y) * 0.4)
		p.y = minf(p.y, o.y + 238.0)
		p.x += sin(c.x * 7.0 + c.y * 3.0) * 26.0 * minf(1.0, fall)
	return p


func _match(a: Vector2, b: Vector2, col: Color, wide_ := 11.0) -> void:
	var d := (b - a).normalized()
	draw_line(a + Vector2(2, 4), b + Vector2(2, 4), Color(0, 0, 0, 0.18), wide_)
	draw_line(a, b, col, wide_)
	draw_line(a + d.orthogonal() * wide_ * 0.25, b + d.orthogonal() * wide_ * 0.25, col.lightened(0.25), wide_ * 0.25)
	draw_circle(b - d * 14.0, wide_ * 0.72, Color("a83226"))


func paint(r: Rect2) -> void:
	var z := r.position
	draw_set_transform(z)
	draw_rect(Rect2(12, 12, wide - 24, high - 24), Color("d9b98a"))                 # the table
	for i in 7:
		draw_line(Vector2(12, 60 + i * 78), Vector2(wide - 12, 66 + i * 78), Color("c9a675"), 2.0)
	var low := o.y + 225.0
	draw_rect(Rect2(o.x - 6, low, gap * n + 12, 28), Color("5fa9d8"))                     # a strip of blue paper: the Oder
	for i in n * 3:
		draw_arc(Vector2(o.x + (i + 0.5) * gap / 3.0, low + 14), 12.0, PI * 0.15, PI * 0.85, 8, Color("bfe2f5"), 2.5)
	for s: float in [-1.0, 1.0]:                                                          # two boxes of matches: the banks
		var x := o.x - 6.0 if s < 0.0 else o.x + gap * n + 6.0
		var w := x - 14.0 if s < 0.0 else wide - 14.0 - x
		var b := Rect2(14.0 if s < 0.0 else x, o.y + 6.0, w, 247.0)
		draw_rect(b, Color("3b6ea5"))
		draw_rect(b.grow_individual(-5, -5, -5, -5), Color("f3e3b0"))
		draw_rect(Rect2(b.position.x, b.end.y - 34, b.size.x, 34), Color("6d4a3a"))
	if level == 3:                                                                        # the little paper boat
		var c := Vector2(o.x + gap * n * 0.5 + sin(t * 0.6) * 60.0, low + 2.0 + sin(t * 2.0) * 2.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-58, -22), c + Vector2(58, -22), c + Vector2(34, 8), c + Vector2(-34, 8)]), Color("fbfaf5"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-26, -22), c + Vector2(26, -22), c + Vector2(0, -78)]), Color("e8e6de"))
	for s: Array in road():
		draw_line(_where(s[0]) + Vector2(0, -3), _where(s[1]) + Vector2(0, -3), Color("7a5636"), 16.0)
		draw_line(_where(s[0]) + Vector2(0, -8), _where(s[1]) + Vector2(0, -8), Color("b98d5c"), 5.0)
	for s: Array in sticks:
		var col := Color("f0d9a4")
		if force.has(s):
			var f: float = clampf(absf(force[s]) / STRONG[level], 0.0, 1.0)
			col = col.lerp(PULL if float(force[s]) > 0.0 else PUSH, sqrt(f))
		_match(_where(s[0]), _where(s[1]), col)
	for s: Array in broken:                                                               # this one snapped
		var m := (_where(s[0]) + _where(s[1])) * 0.5
		if fall <= 0.0:
			draw_arc(m, 26.0 + 3.0 * sin(t * 5.0), 0.0, TAU, 32, PUSH, 5.0)
		draw_line(m + Vector2(-12, -12), m + Vector2(12, 12), PUSH, 6.0)
		draw_line(m + Vector2(12, -12), m + Vector2(-12, 12), PUSH, 6.0)
	for x in n + 1:
		for y in range(-1, 2):
			var c := Vector2i(x, y)
			if not is_ball(c):
				continue
			var used: bool = y == 0 or sticks.any(func(s: Array) -> bool: return c in s)
			var on: bool = hand.x > -50 and can(hand, c)
			var p := _where(c)
			if c == hand:
				draw_circle(p, 23.0, UI.GOLD)
			elif on and driving < 0.0:
				draw_arc(p, 21.0 + 2.0 * sin(t * 6.0), 0.0, TAU, 28, UI.GREEN, 4.0)
			draw_circle(p, 13.0, Color("4c9a55") if c in banks() else (Color("3d7fc4") if used else Color(0.24, 0.50, 0.77, 0.45)))
			draw_circle(p + Vector2(-4, -4), 4.0, Color(1, 1, 1, 0.45 if used else 0.2))
	_car()
	label(Vector2(wide * 0.5, 40), Words.two("Matches left: %d", "Zostało zapałek: %d") % (MOST[level] - sticks.size()), 24, UI.INK, 420.0)
	if not broken.is_empty() and driving < 0.0:
		label(Vector2(wide * 0.5, high - 28), Words.two("This one snapped. Give it some help!", "Ta pękła. Pomóż jej!"), 24, UI.INK, 760.0)
	elif tries > 0 and driving < 0.0:
		label(Vector2(wide * 0.5, high - 28), Words.two("It folded up. Where's a triangle missing?", "Most się złożył. Gdzie brakuje trójkąta?"), 24, UI.INK, 760.0)
	draw_set_transform(Vector2.ZERO)


func _car() -> void:
	var x := driving if driving >= 0.0 else -minf(0.42, (o.x - 80.0) / gap)
	var a := clampf(x, 0.0, n)
	var i := mini(int(a), n - 1)
	var p := Vector2(o.x + x * gap, lerpf(_where(Vector2i(i, 0)).y, _where(Vector2i(i + 1, 0)).y, a - i)) + Vector2(0, -11)
	if driving > n:
		p.y = o.y - 11.0
	var tilt := 0.0
	if fall > 0.0:
		tilt = minf(fall * 0.5, 0.5)
	var h := 0.72 if gap > 150.0 else 0.62
	draw_set_transform(board.position + p, tilt, Vector2(h, h))
	match level:
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(-62, -18), Vector2(-60, -44), Vector2(-44, -48), Vector2(-26, -76), Vector2(18, -76), Vector2(38, -48), Vector2(60, -42), Vector2(64, -18)]), Color("d8432f"))
			draw_colored_polygon(PackedVector2Array([Vector2(-36, -49), Vector2(-23, -70), Vector2(-6, -70), Vector2(-6, -49)]), Color("cfe6f2"))
			draw_colored_polygon(PackedVector2Array([Vector2(0, -49), Vector2(0, -70), Vector2(15, -70), Vector2(29, -49)]), Color("cfe6f2"))
			draw_circle(Vector2(59, -34), 6.0, Color("ffe9a0"))
		2:
			draw_style_box(UI.style(Color("f2c230"), 10), Rect2(-88, -92, 176, 76))
			draw_rect(Rect2(-88, -40, 176, 9), Color("d8432f"))
			for k in 5:
				draw_rect(Rect2(-80 + k * 33, -82, 27, 30), Color("cfe6f2"))
		3:
			draw_rect(Rect2(-20, -64, 84, 40), Color("1f3f7a"))
			draw_circle(Vector2(20, -64), 15.0, Color("d8a52f"))
			draw_rect(Rect2(40, -96, 14, 34), Color("26282d"))
			draw_rect(Rect2(-74, -94, 56, 72), Color("2f7a4a"))
			draw_rect(Rect2(-66, -84, 38, 26), Color("cfe6f2"))
			draw_rect(Rect2(-82, -102, 72, 10), Color("26282d"))
			draw_rect(Rect2(-74, -26, 146, 12), Color("b03326"))
			if driving >= 0.0:
				for k in 4:
					var q := fposmod(t * 0.7 + k * 0.25, 1.0)
					draw_circle(Vector2(47 - q * 70.0, -104 - q * 60.0), 8.0 + q * 16.0, Color(1, 1, 1, 0.7 * (1.0 - q)))
	for k: float in ([-38.0, 40.0] if level == 1 else ([-54.0, 56.0] if level == 2 else [-52.0, -8.0, 40.0])):
		draw_circle(Vector2(k, -14), 14.0, Color("26282d"))
		draw_circle(Vector2(k, -14), 6.0, Color("c9ccd2"))
	draw_set_transform(board.position)
