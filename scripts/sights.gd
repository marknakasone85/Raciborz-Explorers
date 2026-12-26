extends Node3D
## Monuments and fine things, each with a game of its own (/root/Town/Sights; asked: "any kind of museum, monument... mainly for kids to explore, so any creative games attached to that would be really nice"):
## the Matka Polka monument on pl. Mostowy (Jan Borowczak, 1973: bronze, thirty pieces, three tonnes, 6.7 m; shaped by looking at a photograph on Commons): crane_game.gd puts it together again;
## Pan Leszek's matchstick bridges on a table in the little park by the Zamkowy bridge: bridge_game.gd;
## Pani Weronika's stained glass before the castle's chapel: glass_game.gd. Where the monument stands: its place on Wikipedia, moved some 20 m out of the trees.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const AT := Vector2(118.0, -241.0)
const GLASS := Vector2(69.3, -424.2)
const TABLE := Vector2(147.3, -240.3)
const TALL := 6.7
## The figure from the hem to the shoulders: [how high, half as wide, half as deep, its middle to the side, to the front]
const RINGS := [[0.0, 0.76, 0.52, -0.08, 0.0], [0.9, 0.74, 0.50, -0.04, 0.0], [2.4, 0.67, 0.46, 0.06, 0.0], [3.4, 0.63, 0.43, 0.18, 0.0], [4.05, 0.58, 0.39, 0.28, 0.0], [4.45, 0.46, 0.33, 0.36, 0.0], [4.76, 0.375, 0.27, 0.40, 0.01], [5.05, 0.385, 0.28, 0.40, 0.02], [5.35, 0.43, 0.30, 0.385, 0.02], [5.62, 0.46, 0.29, 0.36, 0.01], [5.82, 0.38, 0.22, 0.35, 0.0], [5.92, 0.17, 0.14, 0.33, 0.0]]
var town: Node3D
var statue: Node3D
var base := Vector3.ZERO                          # the middle of the top of its foot
var blocks: Array = []
var _solids: Array = []
var _sun: Node3D


static func prepare(t: Node3D) -> void:
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for y in range(int((AT.y - 7.0 + t.half) * s), int((AT.y + 15.0 + t.half) * s) + 1):          # paved round it, and a way there from the pavement
		for x in range(int((AT.x - 7.0 + t.half) * s), int((AT.x + 7.0 + t.half) * s) + 1):
			var p := Vector2(x / s - t.half, y / s - t.half)
			if p.distance_to(AT) < 5.6 or absf(p.x - AT.x) < 1.5 and p.y > AT.y:
				im.set_pixel(x, y, Color(0, 1, 0, im.get_pixel(x, y).a))


func build() -> void:
	if town.map != "centre":
		return
	var y: float = town.height(AT.x, AT.y)
	base = Vector3(AT.x, y + 0.55, AT.y)
	var k := Kit.new()
	var stone := Color(0.66, 0.63, 0.57)
	k.box(Vector3(AT.x, y - 0.3, AT.y), Vector3(3.0, 0.42, 2.2), stone.darkened(0.35), Kit.BAKED, 0.03)
	k.box(Vector3(AT.x, y + 0.12, AT.y), Vector3(3.3, 0.43, 2.5), stone, Kit.BAKED, 0.035)
	k.put(self)
	_solids.append([Vector3(AT.x, y + 0.2, AT.y), Vector3(3.3, 0.8, 2.5)])
	_solids.append([base + Vector3(0.05, 1.5, 0), Vector3(1.3, 3.0, 0.9)])
	statue = Node3D.new()
	add_child(statue)
	statue.position = base
	k = Kit.new()
	body(k, 0.0, 5.92)
	head(k)
	child(k)
	for i in 2:
		arm(k, i)
	k.put(statue)
	_glass_stand()
	_match_table()
	var b := StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		b.add_child(c)
	add_child(b)
	blocks = [[AT.x - 1.0, AT.y, 1.3], [AT.x + 1.0, AT.y, 1.3], [GLASS.x, GLASS.y, 0.9], [TABLE.x - 0.5, TABLE.y, 0.8], [TABLE.x + 0.5, TABLE.y, 0.8]]


## Bronze: brown below, where hands and rain come, green on top
static func bronze(y: float) -> Color:
	return Color(0.200, 0.158, 0.120).lerp(Color(0.33, 0.37, 0.31), smoothstep(4.4, 6.6, y) * 0.75)


static func ring(y: float) -> Array:
	for i in RINGS.size() - 1:
		if y <= float(RINGS[i + 1][0]):
			var f := smoothstep(0.0, 1.0, (y - float(RINGS[i][0])) / (float(RINGS[i + 1][0]) - float(RINGS[i][0]))) * 0.4 + 0.6 * (y - float(RINGS[i][0])) / (float(RINGS[i + 1][0]) - float(RINGS[i][0]))
			return [1, 2, 3, 4].map(func(j: int) -> float: return lerpf(RINGS[i][j], RINGS[i + 1][j], f))
	return [RINGS[-1][1], RINGS[-1][2], RINGS[-1][3], RINGS[-1][4]]


## A piece of the figure from one height to another, shut above and below; down: moved down by so much (a piece lying on the lawn)
static func body(k: Kit, y0: float, y1: float, down := 0.0) -> void:
	const N := 44
	var n := maxi(2, ceili((y1 - y0) / 0.14))
	var rows: Array = []
	for i in n + 1:
		var y := lerpf(y0, y1, float(i) / n)
		var r := ring(y)
		var row: Array = []
		var fold := 0.050 * (1.0 - smoothstep(3.2, 4.5, y)) * (0.45 + 0.55 * (1.0 - y / 4.5))          # the skirt falls in folds
		var wrap := 0.016 * smoothstep(3.7, 4.2, y) * (1.0 - smoothstep(4.7, 4.95, y))                     # and lies in creases across the hips
		for j in N:
			var a := TAU * j / N
			var q := 1.0 + fold * sin(a * 11.0 + 0.5 * sin(a * 3.0)) + wrap * sin(y * 34.0 + 2.0 * sin(a)) * maxf(0.0, sin(a) + 0.3)
			row.append(Vector3(float(r[2]) + cos(a) * float(r[0]) * q, y - down, float(r[3]) + sin(a) * float(r[1]) * q))
		rows.append(row)
	for i in n:
		var c := bronze(lerpf(y0, y1, (i + 0.5) / n))
		c.a = Kit.BAKED
		k.st.set_color(c)
		for j in N:
			var m := (j + 1) % N
			var v := func(b: int, g: int) -> Array:
				var p: Vector3 = rows[b][g]
				var u: Vector3 = (rows[mini(b + 1, n)][g] as Vector3) - (rows[maxi(b - 1, 0)][g] as Vector3)
				var s: Vector3 = (rows[b][(g + 1) % N] as Vector3) - (rows[b][(g + N - 1) % N] as Vector3)
				return [p, u.cross(s).normalized(), Vector2(p.x + p.z, p.y)]
			k._four(v.call(i, j), v.call(i, m), v.call(i + 1, m), v.call(i + 1, j))
	for e in 2:                                                          # the cuts
		var row: Array = rows[0 if e == 0 else n]
		var mid := Vector3.ZERO
		for p: Vector3 in row:
			mid += p / N
		var up := Vector3.DOWN if e == 0 else Vector3.UP
		var c := bronze(y0 if e == 0 else y1).lightened(0.12)
		c.a = Kit.BAKED
		k.st.set_color(c)
		for j in N:
			var m := (j + 1) % N
			k._tri([row[j], up, Vector2(row[j].x, row[j].z)], [row[m], up, Vector2(row[m].x, row[m].z)], [mid, up, Vector2(mid.x, mid.z)])


static func head(k: Kit, down := 0.0) -> void:
	var c := bronze(6.3)
	var o := Vector3(0.30, -down, 0.02)
	k.limb([o + Vector3(0.02, 5.86, 0), o + Vector3(0.0, 6.12, 0.01)], [0.150, 0.125], c, Kit.BAKED, 18)
	k.ball(o + Vector3(0, 6.34, 0), Vector3(0.200, 0.275, 0.205), c, Kit.BAKED, 26)
	k.ball(o + Vector3(0, 6.38, -0.045), Vector3(0.226, 0.262, 0.200), c.darkened(0.18), Kit.BAKED, 24)          # her hair, combed back
	k.ball(o + Vector3(0, 6.315, 0.200), Vector3(0.030, 0.085, 0.040), c, Kit.BAKED, 12)
	for e: float in [-1.0, 1.0]:
		k.ball(o + Vector3(e * 0.078, 6.385, 0.176), Vector3(0.052, 0.018, 0.026), c.darkened(0.35), Kit.BAKED, 12)
	k.ball(o + Vector3(0, 6.205, 0.186), Vector3(0.056, 0.016, 0.022), c.darkened(0.30), Kit.BAKED, 12)


## The child on her arm, by her shoulder
static func child(k: Kit, down := 0.0) -> void:
	var c := bronze(5.9)
	var o := Vector3(-0.06, -down, 0.06)
	k.limb([o + Vector3(0.10, 5.44, 0), o + Vector3(0.02, 5.80, 0.01), o + Vector3(0.0, 6.06, 0.0)], [0.150, 0.150, 0.090], c, Kit.BAKED, 18)
	k.ball(o + Vector3(0.0, 6.27, 0.02), Vector3(0.130, 0.148, 0.132), c, Kit.BAKED, 20)
	k.ball(o + Vector3(0.0, 6.26, 0.150), Vector3(0.020, 0.024, 0.022), c, Kit.BAKED, 8)


## Her arms, lifted, the hands meeting over her head: 0 the one round the child, 1 the other
static func arm(k: Kit, i: int, down := 0.0) -> void:
	var c := bronze(6.2)
	var d := Vector3(0, -down, 0)
	if i == 0:
		k.limb([d + Vector3(0.02, 5.52, 0.0), d + Vector3(-0.30, 5.80, 0.05), d + Vector3(-0.53, 6.04, 0.05), d + Vector3(-0.42, 6.36, 0.03), d + Vector3(-0.24, 6.64, 0.02), d + Vector3(0.06, 6.70, 0.0), d + Vector3(0.34, 6.63, 0.0)], [0.200, 0.150, 0.125, 0.105, 0.090, 0.075, 0.060], c, Kit.BAKED, 16)
	else:
		k.limb([d + Vector3(0.70, 5.54, 0.0), d + Vector3(0.80, 5.86, 0.03), d + Vector3(0.84, 6.22, 0.03), d + Vector3(0.72, 6.46, 0.02), d + Vector3(0.52, 6.60, 0.0), d + Vector3(0.30, 6.66, 0.01)], [0.175, 0.130, 0.110, 0.095, 0.080, 0.060], c, Kit.BAKED, 16)


# ------------------------------------------------------------------ before the chapel
## An easel with a little pointed window on it, a box of coloured glass
func _glass_stand() -> void:
	var y: float = town.floor_at(GLASS.x, GLASS.y)
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(GLASS.x, y, GLASS.y)
	n.rotation.y = -1.25                                                     # its face to the yard
	_sun = n
	var k := Kit.new()
	var wood := Color(0.55, 0.38, 0.22)
	for e: float in [-0.42, 0.42]:
		k.tube([Vector3(e * 1.15, 0, 0.16), Vector3(e * 0.55, 1.95, -0.05)], 0.028, wood, Kit.WOOD, 8)
	k.tube([Vector3(0, 0, -0.62), Vector3(0, 1.85, -0.08)], 0.026, wood, Kit.WOOD, 8)
	k.box(Vector3(0, 0.78, 0.13), Vector3(1.0, 0.05, 0.12), wood, Kit.WOOD, 0.01)
	k.box(Vector3(1.05, 0.0, 0.1), Vector3(0.9, 0.42, 0.55), wood.lightened(0.1), Kit.WOOD, 0.015)          # the box of pieces
	for i in 12:
		k.at_ = Transform3D(Basis.from_euler(Vector3(0.25 * sin(i * 3.1), i * 0.9, 0.3 * cos(i * 2.3))), Vector3(0.72 + 0.075 * i, 0.40, 0.02 + 0.16 * float(i % 2)))
		k.box(Vector3.ZERO, Vector3(0.006, 0.20 + 0.05 * float(i % 3), 0.16), Color.from_hsv(fposmod(i * 0.145, 1.0), 0.78, 0.80), Kit.GLAZE, 0.002)
	k.at_ = Transform3D()
	k.put(n)
	var g := Kit.new()                                                       # the window: lead, and glass that glows a little
	for r in 6:
		for q in 4:
			var x := -0.27 + q * 0.18
			var top := 0.98 - absf(x) * 0.55
			var h := r * 0.17
			if h + 0.12 > top + 0.12:
				continue
			g.box(Vector3(x, 0.84 + h, 0.10), Vector3(0.165, 0.155, 0.010), Color.from_hsv(fposmod(0.08 + 0.61 * float((r * 3 + q * 5) % 7) / 7.0 + 0.1 * float(q % 2), 1.0), 0.80, 0.75), Kit.GLOW, 0.002)
	g.put(n)
	_solids.append([Vector3(GLASS.x, y + 0.7, GLASS.y), Vector3(1.1, 1.4, 1.1)])


## A folding table with a bridge of matches on it, from one matchbox to the other over a strip of blue paper
func _match_table() -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(TABLE.x, town.floor_at(TABLE.x, TABLE.y), TABLE.y)
	var k := Kit.new()
	var wood := Color(0.50, 0.35, 0.21)
	k.box(Vector3(0, 0.72, 0), Vector3(1.7, 0.035, 0.72), wood.lightened(0.08), Kit.WOOD, 0.008)
	for e: float in [-0.72, 0.72]:
		for z: float in [-0.28, 0.28]:
			k.tube([Vector3(e, 0, z), Vector3(e * 0.9, 0.73, -z * 0.8)], 0.018, wood, Kit.WOOD, 8)
	k.box(Vector3(0, 0.756, 0), Vector3(0.86, 0.004, 0.40), Color(0.32, 0.58, 0.78), Kit.PAINT, 0.001)
	for e: float in [-0.53, 0.53]:
		k.box(Vector3(e, 0.755, 0), Vector3(0.20, 0.16, 0.34), Color(0.20, 0.38, 0.60), Kit.PAINT, 0.004)
		k.box(Vector3(e, 0.915, 0), Vector3(0.17, 0.003, 0.30), Color(0.88, 0.80, 0.55), Kit.PAINT, 0.001)
	k.box(Vector3(0, 0.912, 0), Vector3(0.90, 0.010, 0.13), wood.darkened(0.2), Kit.WOOD, 0.002)
	var pale := Color(0.86, 0.74, 0.50)
	var red := Color(0.55, 0.13, 0.10)
	for z: float in [-0.07, 0.07]:
		for i in 6:
			var x := -0.43 + i * 0.1433
			var a := Vector3(x, 0.92, z)
			var b := Vector3(x + 0.1433, 0.92, z)
			var up := Vector3(x + 0.0717, 1.045, z)
			k.tube([a, up], 0.0045, pale, Kit.WOOD, 6)
			k.tube([up, b], 0.0045, pale, Kit.WOOD, 6)
			k.ball(up, Vector3.ONE * 0.010, red, Kit.PAINT, 8)
			if i < 5:
				k.tube([up, up + Vector3(0.1433, 0, 0)], 0.0045, pale, Kit.WOOD, 6)
	k.put(n)
	_solids.append([n.position + Vector3(0, 0.42, 0), Vector3(1.7, 0.84, 0.72)])


# ------------------------------------------------------------------ the games
func talk(who: String) -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get(who, 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	if who == "wiola":
		h.ask(["Pani Wiola's crane", "Dźwig pani Wioli"], ["The whole monument's been apart for cleaning, and now it has to go back up! In 1973 they had thirty pieces, three tonnes of bronze. Will you take the levers?", "Pomnik był rozebrany do czyszczenia, a teraz trzeba go złożyć! W 1973 roku było trzydzieści części, trzy tony brązu. Siadasz za sterami?"], [
			[mark.call(1) + "Six big pieces", mark.call(1) + "Sześć dużych części", h.how.bind("crane", play.bind("crane", 1))], [mark.call(2) + "Nine, and the hook swings", mark.call(2) + "Dziewięć, a hak się kołysze", h.how.bind("crane", play.bind("crane", 2))],
			[mark.call(3) + "Twelve, and a windy day", mark.call(3) + "Dwanaście, a do tego wieje", h.how.bind("crane", play.bind("crane", 3))]])
	elif who == "leszek":
		h.ask(["Pan Leszek's matchstick bridges", "Mosty z zapałek pana Leszka"], ["I used to watch over real bridges. Now I build them out of matches, and nobody gets wet. Will yours hold?", "Kiedyś pilnowałem prawdziwych mostów. Teraz buduję z zapałek i nikt nie moczy nóg. Czy twój wytrzyma?"], [
			[mark.call(1) + "A bridge for the Maluch", mark.call(1) + "Most dla Malucha", h.how.bind("bridge", play.bind("bridge", 1))], [mark.call(2) + "A bridge for the bus", mark.call(2) + "Most dla autobusu", h.how.bind("bridge", play.bind("bridge", 2))],
			[mark.call(3) + "A bridge for the steam engine", mark.call(3) + "Most dla parowozu", h.how.bind("bridge", play.bind("bridge", 3))]])
	else:
		h.ask(["Pani Weronika's coloured glass", "Kolorowe szkła pani Weroniki"], ["I mend old windows. This one's come to pieces, and every bit has only one place where it fits. Look at the drawing, and the colours will show you the way!", "Naprawiam stare witraże. Ten się rozsypał, a każde szkiełko pasuje tylko w jedno miejsce. Patrz na rysunek, a kolory cię poprowadzą!"], [
			[mark.call(1) + "The sun over the Oder", mark.call(1) + "Słońce nad Odrą", h.how.bind("glass", play.bind("glass", 1))], [mark.call(2) + "The rose window", mark.call(2) + "Rozeta", h.how.bind("glass", play.bind("glass", 2))],
			[mark.call(3) + "The castle at night", mark.call(3) + "Zamek nocą", h.how.bind("glass", play.bind("glass", 3))]])


func play(which: String, level := 1) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which.trim_suffix(".gd").trim_suffix("_game")).new()
	g.level = level
	town.life.alight()
	town.hud.play(g, true)


func game(which: String, level := 1) -> void:                             # (pool_game.gd: once more)
	play(which, level)
