extends Node3D
## Small surprises among the blocks of flats (/root/Town/Finds; asked: "some of the areas are kind of dead... a lot of areas are just residential blocks... the science centre's buried in this area of residential blocks"): no big buildings, only something to find: a carpet beater to hang from, a goal with a cardboard keeper,
## a telephone that rings, a wall to finish painting, a box of books, a cat, chalk, a gnome who's somewhere else every day, a bird table, a puddle. All made up; the yards are the real ones (tests/findspots.gd looked for them).
## life.told["finds"]: which you've found; three, six and all ten are the stars. SPOTS: a wall (from the government's map), which way it faces, how far out from it, how far to its left.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Animal := preload("res://scripts/animal.gd")
const SPOTS := {
	"beater": [Vector2(-429.59, -234.18), Vector2(-0.810, -0.586), 6.0, 0.0], "goal": [Vector2(-425.91, -780.0), Vector2(1.0, 0.0), 1.6, 0.0], "phone": [Vector2(-558.17, 690.17), Vector2(-0.583, 0.812), 1.2, 4.2],
	"mural": [Vector2(-222.15, 581.85), Vector2(0.586, 0.810), 1.0, 0.0], "books": [Vector2(206.98, 517.23), Vector2(-0.891, -0.454), 0.9, 2.2], "cat": [Vector2(-687.45, 181.43), Vector2(0.609, 0.793), 1.1, -3.4],
	"chalk": [Vector2(-649.47, 946.53), Vector2(0.760, 0.650), 5.2, 0.0], "feeder": [Vector2(-930.47, 645.32), Vector2(0.875, 0.484), 4.0, 1.5], "puddle": [Vector2(674.88, 313.19), Vector2(-0.956, -0.293), 6.5, 0.0]}
## Where the gnome may stand, a different one every day
const GNOME := [[Vector2(364.68, -72.0), Vector2(0.982, 0.191), 1.6, 1.0], [Vector2(-332.34, -46.48), Vector2(-0.932, 0.362), 0.9, 3.0], [Vector2(-885.80, -713.31), Vector2(-0.414, 0.910), 1.0, -2.5], [Vector2(422.85, 566.85), Vector2(-0.484, -0.875), 0.9, 1.5], [Vector2(-354.97, -377.03), Vector2(-0.825, 0.565), 1.0, 2.0]]
const ALL := ["beater", "goal", "phone", "mural", "books", "cat", "chalk", "gnome", "feeder", "puddle"]
const CALLS := [["\"Hello? Is that the pizzeria? No? Never mind. And what are you having for dinner?\"", "„Halo? Czy to pizzeria? Nie? Szkoda. A co u ciebie na obiad?”"], ["\"It's me, Grandma! I'm only checking that this telephone works. Have you got your hat on?\"", "„To ja, babcia! Sprawdzam tylko, czy ten telefon działa. Masz czapkę na głowie?”"],
	["\"This is the telephone itself speaking. Nobody's picked me up since 2005. Thank you. That did me good.\"", "„Mówi telefon. Osobiście. Nikt mnie nie podniósł od 2005 roku. Dziękuję, bardzo tego potrzebowałem.”"], ["\"Liczyrzepa here. Four hundred and twelve, four hundred and thir... Oh no. I'll ring back.\"", "„Tu Liczyrzepa. Czterysta dwanaście, czterysta trzy... O nie. Zadzwonię później.”"],
	["\"Good morning, a survey! What do you like better: potatoes, or potatoes?\"", "„Dzień dobry, ankieta! Co wolisz: ziemniaki czy kartofle?”"]]
const BOOKS := [["\"Curious things\", page 7: an octopus has three hearts.", "„Rzeczy ciekawe”, strona 7: ośmiornica ma trzy serca."], ["\"For those who like long words\": konstantynopolitańczykowianeczka. Thirty-two letters! Say it three times.", "„Dla lubiących długie słowa”: konstantynopolitańczykowianeczka. Trzydzieści dwie litery! Powiedz to trzy razy."],
	["\"The garden\", page 3: for a botanist a banana's a berry. A strawberry isn't!", "„Ogród”, strona 3: dla botanika banan jest jagodą. A truskawka nie!"], ["\"The night\", page 12: an owl can't move its eyes. That's why it turns its whole head.", "„Noc”, strona 12: sowa nie umie ruszać oczami. Dlatego obraca całą głowę."],
	["\"The sky\", page 21: every year the Moon gets nearly four centimetres further away. No hurry.", "„Niebo”, strona 21: Księżyc co rok oddala się od nas o prawie cztery centymetry. Bez pośpiechu."], ["\"Under the ground\": in the salt mine at Wieliczka there's a chapel where even the chandeliers are made of salt.", "„Pod ziemią”: w kopalni soli w Wieliczce jest kaplica, w której nawet żyrandole są z soli."],
	["\"The sea\", page 40: a dolphin sleeps with only half its brain. The other half looks after it.", "„Morze”, strona 40: delfin śpi tylko połową mózgu. Druga połowa pilnuje."], ["Between two pages lies a pressed four-leaf clover. You leave it for the next one who looks.", "Między kartkami leży zasuszona czterolistna koniczyna. Zostaje tam dla następnej osoby."]]
var town: Node3D
var blocks: Array = []
var goals := 0                                     # one after another, today
var _at := {}                                      # id -> where you stand to use it
var _ball: Node3D
var _v := Vector3.ZERO
var _home := Vector3.ZERO
var _fly := -1.0
var _keeper: Node3D
var _goal := Transform3D()                         # the middle of the goal line; -z looks into it
var _wall: MeshInstance3D
var _marks: Array[Node3D] = []
var _gnome: Node3D
var _cat: Node3D
var _birds: Array[Node3D] = []
var _birds_t := 0.0
var _ring := 0.0
var _solids: Array = []
var _t := 0.0
var _busy := false


static func spot(q: Array) -> Vector2:
	return (q[0] as Vector2) + (q[1] as Vector2) * float(q[2]) + (q[1] as Vector2).orthogonal() * float(q[3])


## A node standing there, its face (+z) away from the wall
func _stand(q: Array) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var p := spot(q)
	n.position = Vector3(p.x, town.height(p.x, p.y), p.y)
	n.rotation.y = atan2(q[1].x, q[1].y)
	return n


func _solid(n: Node3D, at_: Vector3, size: Vector3, r := 0.8) -> void:
	_solids.append([n.transform * Transform3D(Basis(), at_), size])
	var p: Vector3 = n.transform * at_
	blocks.append([p.x, p.z, r])


func build() -> void:
	if town.map != "centre":
		return
	for id: String in SPOTS:
		var n := _stand(SPOTS[id])
		_at[id] = n.position
		call("_make_" + id, n)
	_make_gnome()
	var b := StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.transform = q[0]
		b.add_child(c)
	add_child(b)


# ------------------------------------------------------------------ the things
## The carpet beater that stands in every Polish yard, and that nobody's ever used only for carpets
func _make_beater(n: Node3D) -> void:
	var k := Kit.new()
	var green := Color(0.22, 0.42, 0.28)
	for e: float in [-1.1, 1.1]:
		k.tube([Vector3(e, -0.2, 0), Vector3(e, 1.62, 0)], 0.038, green, Kit.GLAZE, 12)
	k.tube([Vector3(-1.1, 1.62, 0), Vector3(1.1, 1.62, 0)], 0.034, green, Kit.GLAZE, 12)
	k.tube([Vector3(-1.1, 0.95, 0), Vector3(1.1, 0.95, 0)], 0.030, green, Kit.GLAZE, 12)
	k.box(Vector3(-0.50, 0.42, 0), Vector3(0.86, 1.22, 0.05), Color(0.62, 0.18, 0.16), Kit.CLOTH, 0.012)          # a rug over it
	for i in 5:
		k.box(Vector3(-0.50, 0.52 + i * 0.22, 0.028), Vector3(0.70, 0.06, 0.004), Color(0.90, 0.74, 0.34) if i % 2 == 0 else Color(0.14, 0.24, 0.42), Kit.CLOTH, 0.001)
	k.put(n)
	for e: float in [-1.1, 1.1]:
		_solid(n, Vector3(e, 0.8, 0), Vector3(0.14, 1.7, 0.14), 0.4)
	_solid(n, Vector3(-0.5, 0.95, 0), Vector3(0.95, 1.4, 0.16), 0.5)


func _make_goal(n: Node3D) -> void:
	var k := Kit.new()
	var white := Color(0.94, 0.94, 0.92)
	for e: float in [-1.6, 1.6]:
		k.tube([Vector3(e, -0.1, 0), Vector3(e, 2.05, 0)], 0.045, white, Kit.GLAZE, 12)
		k.tube([Vector3(e, 2.05, 0), Vector3(e, 0.05, -1.0)], 0.022, white, Kit.GLAZE, 8)
	k.tube([Vector3(-1.6, 2.05, 0), Vector3(1.6, 2.05, 0)], 0.045, white, Kit.GLAZE, 12)
	for i in 15:                                                          # the net
		var x := -1.6 + i * 3.2 / 14.0
		k.tube([Vector3(x, 2.05, 0), Vector3(x, 0.03, -1.0)], 0.006, Color(0.80, 0.82, 0.82), Kit.CLOTH, 4)
	for i in 9:
		var f := i / 8.0
		k.tube([Vector3(-1.6, 2.05 - 2.0 * f, -f), Vector3(1.6, 2.05 - 2.0 * f, -f)], 0.006, Color(0.80, 0.82, 0.82), Kit.CLOTH, 4)
	k.put(n)
	_goal = n.transform
	for e: float in [-1.6, 1.6]:
		_solid(n, Vector3(e, 1.0, -0.4), Vector3(0.12, 2.0, 1.0), 0.6)
	_solid(n, Vector3(0, 0.6, -1.0), Vector3(3.2, 1.2, 0.1), 1.2)
	_keeper = Node3D.new()                                                 # a bear made of cardboard, with gloves
	n.add_child(_keeper)
	_keeper.position = Vector3(0, 0, 0.12)
	var c := Kit.new()
	var card := Color(0.72, 0.54, 0.34)
	c.box(Vector3(0, 0.0, 0), Vector3(0.62, 0.95, 0.03), card, Kit.PAINT, 0.01)
	c.box(Vector3(0, 0.30, 0.018), Vector3(0.50, 0.50, 0.006), Color(0.86, 0.20, 0.18), Kit.PAINT, 0.003)
	c.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.18, 0))
	c.turn(Vector3(0, -0.015, 0), [[0.27, 0.0], [0.27, 0.03], [0.0001, 0.03]], card, Kit.PAINT, 28)
	for e: float in [-0.21, 0.21]:
		c.turn(Vector3(e, -0.015, -0.22), [[0.10, 0.0], [0.10, 0.028], [0.0001, 0.028]], card.darkened(0.12), Kit.PAINT, 18)
		c.turn(Vector3(e * 0.45, 0.012, -0.05), [[0.030, 0.0], [0.030, 0.010], [0.0001, 0.010]], Color(0.08, 0.07, 0.07), Kit.PAINT, 12)
	c.turn(Vector3(0, 0.012, 0.06), [[0.075, 0.0], [0.075, 0.008], [0.0001, 0.008]], Color(0.90, 0.80, 0.66), Kit.PAINT, 18)
	c.turn(Vector3(0, 0.020, 0.035), [[0.030, 0.0], [0.030, 0.010], [0.0001, 0.010]], Color(0.08, 0.07, 0.07), Kit.PAINT, 12)
	c.at_ = Transform3D()
	for e: float in [-1.0, 1.0]:
		c.box(Vector3(e * 0.42, 0.62, 0), Vector3(0.26, 0.14, 0.03), card, Kit.PAINT, 0.01)
		c.box(Vector3(e * 0.60, 0.56, 0.01), Vector3(0.18, 0.24, 0.05), Color(0.24, 0.60, 0.34), Kit.CLOTH, 0.02)
	var l := Label3D.new()
	l.text = "1"
	l.font_size = 96
	l.pixel_size = 0.0036
	l.outline_size = 0
	l.position = Vector3(0, 0.55, 0.025)
	l.visibility_range_end = 40.0
	_keeper.add_child(l)
	c.put(_keeper)
	_ball = Node3D.new()
	add_child(_ball)
	var q := Kit.new()
	q.ball(Vector3.ZERO, Vector3.ONE * 0.11, Color(0.95, 0.95, 0.93), Kit.GLAZE, 22)
	for i in 12:
		var y := 1.0 - 2.0 * (i + 0.5) / 12.0
		var a := i * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		q.ball(d * 0.079, Vector3.ONE * 0.036, Color(0.08, 0.08, 0.09), Kit.GLAZE, 8)
	q.put(_ball)
	var p: Vector3 = n.transform * Vector3(0, 0, 6.6)
	_home = Vector3(p.x, town.height(p.x, p.z) + 0.11, p.z)
	_ball.position = _home
	_at["goal"] = _home


func _make_phone(n: Node3D) -> void:
	var k := Kit.new()
	var yellow := Color(0.93, 0.70, 0.12)
	var blue := Color(0.10, 0.24, 0.50)
	k.tube([Vector3(0, -0.2, -0.12), Vector3(0, 1.0, -0.12)], 0.055, Color(0.30, 0.32, 0.35), Kit.METAL, 12)
	k.box(Vector3(0, 0.95, -0.14), Vector3(0.80, 1.10, 0.06), blue, Kit.GLAZE, 0.02)
	for e: float in [-0.40, 0.40]:
		k.box(Vector3(e, 0.95, 0.10), Vector3(0.05, 1.10, 0.52), blue, Kit.GLAZE, 0.02)
	k.box(Vector3(0, 2.05, 0.10), Vector3(0.92, 0.16, 0.60), yellow, Kit.GLAZE, 0.05)
	k.box(Vector3(0, 1.22, -0.04), Vector3(0.36, 0.48, 0.16), Color(0.72, 0.74, 0.76), Kit.METAL, 0.02)
	for i in 12:
		k.box(Vector3(0.06 + (i % 3 - 1) * 0.055, 1.52 - (i / 3) * 0.052, 0.045), Vector3(0.040, 0.036, 0.012), Color(0.16, 0.17, 0.19), Kit.GLAZE, 0.004)
	k.tube([Vector3(-0.13, 1.60, 0.06), Vector3(-0.13, 1.34, 0.06)], 0.026, Color(0.08, 0.08, 0.09), Kit.GLAZE, 10)          # the receiver, and its cord
	for y: float in [1.61, 1.33]:
		k.ball(Vector3(-0.13, y, 0.075), Vector3(0.040, 0.034, 0.040), Color(0.08, 0.08, 0.09), Kit.GLAZE, 12)
	k.tube([Vector3(-0.13, 1.32, 0.06), Vector3(-0.17, 1.12, 0.10), Vector3(-0.05, 1.08, 0.08), Vector3(0.02, 1.22, 0.02)], 0.010, Color(0.55, 0.56, 0.58), Kit.METAL, 7)
	k.put(n)
	var l := Label3D.new()
	l.text = "TELEFON"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = 0.0020
	l.outline_size = 0
	l.modulate = blue
	l.position = Vector3(0, 2.13, 0.405)
	l.visibility_range_end = 40.0
	n.add_child(l)
	_solid(n, Vector3(0, 1.0, 0.0), Vector3(0.9, 2.1, 0.6))


# ---- the wall: the town in colours, done bit by bit
const MURAL := Vector2(5.6, 2.5)
func _make_mural(n: Node3D) -> void:
	var k := Kit.new()
	k.box(Vector3(0, -0.2, -0.10), Vector3(MURAL.x + 0.2, MURAL.y + 0.5, 0.16), Color(0.62, 0.61, 0.58), Kit.BAKED, 0.02)
	k.box(Vector3(0, MURAL.y + 0.28, -0.10), Vector3(MURAL.x + 0.34, 0.07, 0.26), Color(0.50, 0.49, 0.47), Kit.BAKED, 0.015)
	for i in 5:                                                            # tins of paint on the ground
		var c := Color.from_hsv([0.0, 0.12, 0.34, 0.56, 0.78][i], 0.78, 0.86)
		k.turn(Vector3(1.4 + i * 0.26, 0.0, 0.40 + 0.05 * float(i % 2)), [[0.085, 0.0], [0.085, 0.17], [0.078, 0.17], [0.078, 0.14], [0.0001, 0.14, c]], Color(0.74, 0.75, 0.77), Kit.METAL, 18)
	k.put(n)
	_wall = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = MURAL
	_wall.mesh = q
	_wall.position = Vector3(0, 0.14 + MURAL.y * 0.5, -0.012)
	n.add_child(_wall)
	_paint_wall()
	_solid(n, Vector3(0, 1.3, -0.10), Vector3(MURAL.x + 0.3, 2.8, 0.24), 0.9)
	for e: float in [-2.0, 2.0]:
		var p: Vector3 = n.transform * Vector3(e, 0, -0.1)
		blocks.append([p.x, p.z, 0.9])
	_at["mural"] = n.transform * Vector3(0, 0, 0.9)


## Which part of the picture: [region, whose turn it is to be painted (0 to 3), its colour]
static func _region(u: float, v: float) -> Array:
	var x := u * 5.6
	var y := (1.0 - v) * 2.5
	var sun := Vector2(x - 4.55, y - 1.92).length()
	if sun < 0.30:
		return [1, 1, Color(0.99, 0.80, 0.20)]
	var bison := Vector2((x - 1.05) / 0.52, (y - 0.93) / 0.30).length()                   # a bison on the hill
	if bison < 1.0 or Vector2((x - 1.48) / 0.24, (y - 0.98) / 0.23).length() < 1.0 or y > 0.50 and y < 0.80 and (absf(x - 0.76) < 0.07 or absf(x - 1.30) < 0.07):
		return [2, 2, Color(0.44, 0.26, 0.15)]
	var river := 0.42 + 0.06 * sin(x * 2.1)
	if y < river:
		var f := Vector2((fposmod(x, 1.4) - 0.7) / 0.20, (y - 0.20) / 0.075)
		if f.length() < 1.0 or absf(f.y) < (f.x - 0.8) * 1.2 and f.x < 1.7:
			return [3, 3, Color(0.98, 0.56, 0.18)]
		return [4, 3, Color(0.18, 0.52, 0.82) if sin(y * 60.0 + sin(x * 5.0)) > -0.2 else Color(0.42, 0.74, 0.92)]
	for i in 6:                                                              # houses, and a tower with a red roof
		var a := 2.0 + i * 0.46
		var h: float = [1.25, 1.50, 1.18, 1.95, 1.34, 1.22][i]
		if x > a and x < a + 0.44:
			if y < h:
				if absf(fposmod(x - a, 0.22) - 0.11) < 0.045 and absf(fposmod(y, 0.30) - 0.15) < 0.07 and y > 0.60:
					return [20 + i, 2, Color(0.98, 0.92, 0.62)]
				return [10 + i, 2, [Color(0.90, 0.46, 0.38), Color(0.96, 0.78, 0.44), Color(0.52, 0.72, 0.60), Color(0.80, 0.42, 0.30), Color(0.62, 0.58, 0.80), Color(0.94, 0.64, 0.52)][i]]
			if y < h + 0.26 - absf(x - a - 0.22) * 1.18:
				return [30 + i, 2, Color(0.70, 0.18, 0.16)]
	if y < 0.62 + 0.16 * sin(x * 1.3 + 0.6):
		return [5, 1, Color(0.42, 0.66, 0.28)]
	for q: Vector3 in [Vector3(0.9, 2.05, 0.24), Vector3(1.25, 2.12, 0.30), Vector3(1.62, 2.03, 0.22), Vector3(3.0, 2.24, 0.20), Vector3(3.3, 2.20, 0.24)]:
		if Vector2(x - q.x, (y - q.y) * 1.5).length() < q.z:
			return [6, 0, Color(0.97, 0.98, 0.99)]
	return [7, 0, Color(0.46, 0.78, 0.95).lerp(Color(0.72, 0.88, 0.96), 1.0 - y / 2.5)]


func _paint_wall() -> void:
	var done: int = int(town.life.told.get("mural", 0)) if town.life else 0
	const W := 448
	const H := 200
	var im := Image.create(W, H, true, Image.FORMAT_RGB8)
	var above: Array = []
	for y in H:
		var left := -1
		for x in W:
			var q := _region((x + 0.5) / W, (y + 0.5) / H)
			var edge: bool = left >= 0 and left != q[0] or above.size() == W and above[x] != q[0]
			var c: Color = q[2] if int(q[1]) < done else Color(0.90, 0.89, 0.86)
			if edge:
				c = Color(0.16, 0.16, 0.20) if int(q[1]) >= done else c.darkened(0.45)
			im.set_pixel(x, y, c)
			left = q[0]
			if above.size() < W:
				above.append(q[0])
			else:
				above[x] = q[0]
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.roughness = 0.85
	_wall.material_override = m


func _make_books(n: Node3D) -> void:
	var k := Kit.new()
	var wood := Color(0.50, 0.34, 0.20)
	k.box(Vector3(0, -0.2, 0), Vector3(0.12, 1.2, 0.12), wood, Kit.WOOD, 0.01)
	k.box(Vector3(0, 0.98, 0), Vector3(0.82, 0.04, 0.34), wood, Kit.WOOD, 0.01)
	k.box(Vector3(0, 1.02, -0.15), Vector3(0.82, 0.62, 0.03), Color(0.22, 0.46, 0.44), Kit.WOOD, 0.006)
	for e: float in [-0.40, 0.40]:
		k.box(Vector3(e, 1.02, 0), Vector3(0.03, 0.62, 0.32), Color(0.22, 0.46, 0.44), Kit.WOOD, 0.006)
	k.box(Vector3(0, 1.32, 0), Vector3(0.78, 0.025, 0.28), wood, Kit.WOOD, 0.005)
	for e: float in [-1.0, 1.0]:                                             # a little roof
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.52), Vector3(e * 0.235, 1.745, 0.02))
		k.box(Vector3.ZERO, Vector3(0.58, 0.035, 0.46), Color(0.68, 0.20, 0.15), Kit.WOOD, 0.008)
		k.at_ = Transform3D()
	for r in 2:
		var x := -0.35
		var i := 0
		while x < 0.32:
			var w := 0.026 + 0.018 * fposmod(i * 0.618 + r * 0.3, 1.0)
			var h := 0.19 + 0.06 * fposmod(i * 0.377 + r * 0.2, 1.0)
			k.box(Vector3(x + w * 0.5, 1.02 + r * 0.325, -0.02), Vector3(w, h, 0.18), Color.from_hsv(fposmod(i * 0.23 + r * 0.4, 1.0), 0.55, 0.62), Kit.CLOTH, 0.004)
			x += w + 0.004
			i += 1
	k.put(n)
	var l := Label3D.new()
	l.text = "WEŹ KSIĄŻKĘ, ZOSTAW KSIĄŻKĘ"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 48
	l.pixel_size = 0.00092
	l.outline_size = 0
	l.modulate = Color(0.98, 0.95, 0.86)
	l.position = Vector3(0, 0.998, 0.172)
	l.visibility_range_end = 14.0
	n.add_child(l)
	_solid(n, Vector3(0, 0.9, 0), Vector3(0.84, 1.8, 0.36))


func _make_cat(n: Node3D) -> void:
	var k := Kit.new()
	var wood := Color(0.58, 0.40, 0.24)
	for e: float in [-0.65, 0.65]:
		k.box(Vector3(e, -0.1, 0), Vector3(0.10, 0.52, 0.38), Color(0.44, 0.44, 0.45), Kit.BAKED, 0.02)
	for i in 4:
		k.box(Vector3(0, 0.42, -0.165 + i * 0.11), Vector3(1.7, 0.04, 0.095), wood, Kit.WOOD, 0.008)
	k.turn(Vector3(0.62, 0.46, 0), [[0.10, 0.0], [0.13, 0.20], [0.12, 0.20], [0.0001, 0.17, Color(0.24, 0.16, 0.10)]], Color(0.70, 0.36, 0.22), Kit.BAKED, 20)          # and a flowerpot
	for i in 7:
		var a := i * 2.4
		k.tube([Vector3(0.62, 0.62, 0), Vector3(0.62 + cos(a) * 0.05, 0.76, sin(a) * 0.05), Vector3(0.62 + cos(a) * 0.12, 0.84, sin(a) * 0.12)], 0.006, Color(0.26, 0.50, 0.22), Kit.SOFT, 5)
		k.ball(Vector3(0.62 + cos(a) * 0.12, 0.855, sin(a) * 0.12), Vector3(0.034, 0.022, 0.034), Color(0.86, 0.22, 0.36) if i % 2 == 0 else Color(0.96, 0.72, 0.80), Kit.SOFT, 9)
	k.put(n)
	_cat = Animal.new()
	_cat.setup("cat", 0)
	_cat.ground = n.position.y + 0.46
	_cat.doing = "sit"
	n.add_child(_cat)
	_cat.position = Vector3(-0.15, 0.46, 0.0)
	_cat.rotation.y = PI * 0.5 + 0.5
	_solid(n, Vector3(0, 0.25, 0), Vector3(1.75, 0.55, 0.46), 1.0)


## Chalk on the paving: one's there already, and you draw the rest
func _make_chalk(n: Node3D) -> void:
	for i in 6:
		var h := Node3D.new()
		n.add_child(h)
		h.position = Vector3([-0.2, -2.0, 1.7, -1.3, 0.9, 2.6][i], 0.022, [0.0, 0.5, 0.6, -1.5, -1.6, -1.2][i])
		h.rotation.y = [0.1, -0.2, 0.25, 0.1, -0.15, 0.3][i]
		_chalk(h, i)
		_marks.append(h)
	_show_chalk()


func _show_chalk() -> void:
	var n: int = 1 + (int(town.life.told.get("chalk", 0)) if town.life else 0)
	for i in _marks.size():
		_marks[i].visible = i < n


func _chalk(h: Node3D, which: int) -> void:
	var k := Kit.new()
	var line := func(pts: Array, c: Color) -> void:
		k.tube(pts.map(func(p: Vector2) -> Vector3: return Vector3(p.x, 0.0, -p.y)), 0.022, c, Kit.BAKED, 4)
	var round_ := func(c: Vector2, r: float, col: Color, a := 0.0, b := TAU) -> void:
		line.call(range(17).map(func(i: int) -> Vector2: return c + Vector2.from_angle(lerpf(a, b, i / 16.0)) * r), col)
	var white := Color(0.94, 0.94, 0.92)
	var pink := Color(0.95, 0.56, 0.68)
	var yellow := Color(0.97, 0.86, 0.40)
	var blue := Color(0.52, 0.74, 0.94)
	var green := Color(0.56, 0.82, 0.54)
	match which:
		0:                                                                   # the sun
			round_.call(Vector2.ZERO, 0.34, yellow)
			for i in 10:
				var d := Vector2.from_angle(TAU * i / 10.0)
				line.call([d * 0.42, d * 0.62], yellow)
			round_.call(Vector2(0, -0.02), 0.16, yellow, PI + 0.4, TAU - 0.4)
			for e: float in [-0.12, 0.12]:
				line.call([Vector2(e, 0.10), Vector2(e, 0.15)], yellow)
		1:                                                                   # a house
			line.call([Vector2(-0.4, -0.4), Vector2(-0.4, 0.2), Vector2(0, 0.6), Vector2(0.4, 0.2), Vector2(0.4, -0.4), Vector2(-0.4, -0.4)], pink)
			line.call([Vector2(-0.1, -0.4), Vector2(-0.1, -0.05), Vector2(0.1, -0.05), Vector2(0.1, -0.4)], white)
			line.call([Vector2(0.28, 0.32), Vector2(0.28, 0.56), Vector2(0.17, 0.56), Vector2(0.17, 0.44)], pink)
		2:                                                                   # a cat
			round_.call(Vector2.ZERO, 0.34, white)
			line.call([Vector2(-0.30, 0.16), Vector2(-0.30, 0.50), Vector2(-0.10, 0.33)], white)
			line.call([Vector2(0.30, 0.16), Vector2(0.30, 0.50), Vector2(0.10, 0.33)], white)
			for e: float in [-1.0, 1.0]:
				line.call([Vector2(e * 0.13, 0.05), Vector2(e * 0.13, 0.11)], blue)
				for i in 3:
					line.call([Vector2(e * 0.16, -0.08 - i * 0.05), Vector2(e * 0.50, -0.04 - i * 0.09)], white)
			round_.call(Vector2(0.0, -0.06), 0.09, pink, PI, TAU)
		3:                                                                   # a flower
			for i in 6:
				round_.call(Vector2.from_angle(TAU * i / 6.0) * 0.20 + Vector2(0, 0.25), 0.12, pink)
			round_.call(Vector2(0, 0.25), 0.09, yellow)
			line.call([Vector2(0, 0.0), Vector2(0.02, -0.3), Vector2(0, -0.55)], green)
			line.call([Vector2(0.01, -0.35), Vector2(0.20, -0.22), Vector2(0.24, -0.36), Vector2(0.01, -0.40)], green)
		4:                                                                   # a rainbow
			for i in 5:
				round_.call(Vector2(0, -0.2), 0.62 - i * 0.075, [pink, Color(0.97, 0.70, 0.42), yellow, green, blue][i], 0.0, PI)
		5:                                                                   # a heart
			line.call([Vector2(0, -0.42), Vector2(-0.38, 0.0), Vector2(-0.40, 0.22), Vector2(-0.24, 0.34), Vector2(-0.06, 0.28), Vector2(0, 0.14), Vector2(0.06, 0.28), Vector2(0.24, 0.34), Vector2(0.40, 0.22), Vector2(0.38, 0.0), Vector2(0, -0.42)], Color(0.95, 0.40, 0.42))
	k.put(h)


func _make_gnome() -> void:
	_gnome = Node3D.new()
	add_child(_gnome)
	var k := Kit.new()
	var skin := Color(0.90, 0.68, 0.54)
	k.ball(Vector3(-0.055, 0.035, 0.02), Vector3(0.050, 0.035, 0.075), Color(0.24, 0.16, 0.10), Kit.GLAZE, 12)
	k.ball(Vector3(0.055, 0.035, 0.02), Vector3(0.050, 0.035, 0.075), Color(0.24, 0.16, 0.10), Kit.GLAZE, 12)
	k.turn(Vector3(0, 0.05, 0), [[0.10, 0.0], [0.125, 0.06], [0.115, 0.16], [0.075, 0.24], [0.0001, 0.25]], Color(0.16, 0.36, 0.62), Kit.GLAZE, 24)
	k.turn(Vector3(0, 0.125, 0), [[0.128, 0.0], [0.130, 0.012], [0.126, 0.024]], Color(0.20, 0.13, 0.08), Kit.GLAZE, 24)
	k.ball(Vector3(0, 0.335, 0), Vector3(0.078, 0.080, 0.075), skin, Kit.GLAZE, 20)
	k.ball(Vector3(0, 0.330, 0.078), Vector3(0.022, 0.020, 0.022), skin.lerp(Color(0.92, 0.42, 0.36), 0.5), Kit.GLAZE, 10)
	k.turn(Vector3(0, 0.180, 0.040), [[0.0001, 0.0], [0.050, 0.05], [0.074, 0.11], [0.055, 0.145], [0.0001, 0.15]], Color(0.94, 0.94, 0.92), Kit.GLAZE, 18, Vector2(1.0, 0.7))
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.028, 0.358, 0.068), Vector3.ONE * 0.009, Color(0.06, 0.06, 0.07), Kit.GLAZE, 8)
		k.tube([Vector3(e * 0.085, 0.25, 0.0), Vector3(e * 0.135, 0.18, 0.05), Vector3(e * 0.10, 0.14, 0.11)], [0.034, 0.030, 0.026], Color(0.16, 0.36, 0.62), Kit.GLAZE, 10)
	k.turn(Vector3(0, 0.375, -0.005), [[0.088, 0.0], [0.080, 0.03], [0.048, 0.12], [0.020, 0.20], [0.0001, 0.235]], Color(0.84, 0.14, 0.14), Kit.GLAZE, 22)
	k.tube([Vector3(0.10, 0.0, 0.12), Vector3(0.10, 0.36, 0.11)], 0.010, Color(0.50, 0.34, 0.20), Kit.WOOD, 7)          # with a lantern
	k.ball(Vector3(0.10, 0.385, 0.11), Vector3(0.026, 0.034, 0.026), Color(1.0, 0.86, 0.46), Kit.GLOW, 12)
	k.put(_gnome)
	_move_gnome()


func _move_gnome() -> void:
	if _gnome == null:
		return
	var q: Array = GNOME[(town.life.day if town.life else 1) % GNOME.size()]
	var p := spot(q)
	_gnome.position = Vector3(p.x, town.height(p.x, p.y), p.y)
	_gnome.rotation.y = atan2(q[1].x, q[1].y)
	_at["gnome"] = _gnome.position


func _make_feeder(n: Node3D) -> void:
	var k := Kit.new()
	var wood := Color(0.52, 0.36, 0.22)
	k.tube([Vector3(0, -0.2, 0), Vector3(0, 1.30, 0)], 0.040, wood, Kit.WOOD, 10)
	k.box(Vector3(0, 1.30, 0), Vector3(0.52, 0.03, 0.42), wood, Kit.WOOD, 0.006)
	for e: float in [-0.23, 0.23]:
		for z: float in [-0.18, 0.18]:
			k.box(Vector3(e, 1.33, z), Vector3(0.03, 0.24, 0.03), wood, Kit.WOOD, 0.005)
	for e: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.55), Vector3(e * 0.155, 1.625, 0))
		k.box(Vector3.ZERO, Vector3(0.40, 0.022, 0.54), Color(0.30, 0.44, 0.26), Kit.WOOD, 0.006)
		k.at_ = Transform3D()
	k.ball(Vector3(0, 1.335, 0), Vector3(0.17, 0.022, 0.13), Color(0.78, 0.62, 0.36), Kit.BAKED, 14, 0.1)
	k.put(n)
	_solid(n, Vector3(0, 0.8, 0), Vector3(0.2, 1.7, 0.2), 0.5)
	for i in 4:                                                              # tits, when they come
		var b := Node3D.new()
		n.add_child(b)
		b.visible = false
		var q := Kit.new()
		q.ball(Vector3(0, 0.045, 0), Vector3(0.030, 0.032, 0.048), Color(0.95, 0.82, 0.26), Kit.SOFT, 12)
		q.ball(Vector3(0, 0.058, 0.014), Vector3(0.028, 0.026, 0.050), Color(0.42, 0.54, 0.40), Kit.SOFT, 12)
		q.ball(Vector3(0, 0.086, -0.036), Vector3(0.024, 0.023, 0.024), Color(0.07, 0.07, 0.10), Kit.SOFT, 12)
		for e: float in [-1.0, 1.0]:
			q.ball(Vector3(e * 0.016, 0.082, -0.040), Vector3(0.012, 0.012, 0.014), Color(0.95, 0.95, 0.94), Kit.SOFT, 8)
		q.box(Vector3(0, 0.050, 0.085), Vector3(0.018, 0.006, 0.065), Color(0.34, 0.42, 0.50), Kit.SOFT, 0.002)
		q.turn(Vector3(0, 0.084, -0.058), [[0.005, 0.0], [0.0001, 0.006]], Color(0.12, 0.12, 0.13), Kit.GLAZE, 6)
		q.put(b)
		b.position = Vector3([-0.12, 0.10, 0.02, -0.02][i], 1.345, [0.06, -0.05, 0.12, -0.12][i])
		b.rotation.y = i * 1.7
		_birds.append(b)


func _make_puddle(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: Array = []
	for i in 40:
		var a := TAU * i / 40.0
		var r := 1.35 + 0.24 * sin(a * 3.0 + 0.7) + 0.13 * sin(a * 5.0)
		var p := Vector3(cos(a) * r * 1.3, 0, sin(a) * r)
		var g: Vector3 = n.transform * p
		p.y = 0.03
		rim.append([p, g])
	for i in 40:
		for q: Vector3 in [Vector3(0, 0.03, 0), rim[i][0], rim[(i + 1) % 40][0]]:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.27, 0.34, 0.72)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.04
	m.metallic = 0.35
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	n.add_child(mi)
	var k := Kit.new()                                                        # a paper boat
	for e: float in [-1.0, 1.0]:
		k.pane(Vector3(-0.16, 0.10, 0), Vector3(0.16, 0.10, 0), Vector3(0.09, 0.03, 0.05 * e), Vector3(-0.09, 0.03, 0.05 * e), Vector3(0, -0.3, e).normalized(), Color(0.95, 0.95, 0.93), Kit.PAINT)
		k.pane(Vector3(-0.07, 0.05, 0.02 * e), Vector3(0.07, 0.05, 0.02 * e), Vector3(0.005, 0.19, 0), Vector3(-0.005, 0.19, 0), Vector3(0, 0.2, e).normalized(), Color(0.90, 0.92, 0.95), Kit.PAINT)
	var b := Node3D.new()
	b.name = "Boat"
	n.add_child(b)
	k.put(b)
	b.position = Vector3(0.6, 0.0, 0.3)


# ------------------------------------------------------------------ what you can do
const DO := {"beater": ["Hang upside down", "Powiś głową w dół"], "goal": ["Kick the ball at the goal", "Strzel na bramkę"], "phone": ["Pick up the telephone", "Odbierz telefon"], "mural": ["Paint a bit of the wall", "Pomaluj kawałek muru"], "books": ["Take a book out", "Wyjmij książkę"], "cat": ["Stroke the cat", "Pogłaszcz kota"],
	"chalk": ["Draw something with chalk", "Narysuj coś kredą"], "gnome": ["Say hello to the gnome", "Przywitaj się z krasnalem"], "feeder": ["Put some seeds out for the birds", "Nasyp ptakom ziaren"], "puddle": ["Jump into the puddle", "Wskocz do kałuży"]}


func offer(p: Vector3) -> Array:
	if town.map != "centre" or _busy:
		return []
	for id: String in _at:
		if (_at[id] as Vector3).distance_to(p) < (1.9 if id in ["goal", "gnome"] else 2.4):
			if id == "goal" and _fly >= 0.0:
				return []
			if id == "mural" and int(town.life.told.get("mural", 0)) >= 4:
				return ["finds:mural", "Look at your wall", "Popatrz na swój mur"]
			return ["finds:" + id, DO[id][0], DO[id][1]]
	return []


func have() -> Array:
	var d: Variant = town.life.told.get("finds")
	return d if d is Array else []


func _found(id: String) -> void:
	var l := have()
	if id in l:
		return
	l.append(id)
	town.life.told["finds"] = l
	var n := l.size()
	var star := 3 if n >= ALL.size() else (2 if n >= 6 else (1 if n >= 3 else 0))
	town.life.money += 2
	town.life._star("finds", star, false)
	town.life.save()
	Sfx.near("glint")
	await get_tree().create_timer(3.2, false).timeout
	if town.hud.page == "":
		town.hud.tell("A small surprise: %d of %d!  +2 zł" % [n, ALL.size()], "Mała niespodzianka: %d z %d!  +2 zł" % [n, ALL.size()])


func use(id: String) -> void:
	if _busy:
		return
	var life: Node = town.life
	var w: CharacterBody3D = town.walker
	if w.ride == "bike":
		town.bikes.get_off()
	match id:
		"beater":
			_busy = true
			w.frozen = true
			w.velocity = Vector3.ZERO
			var was: Vector3 = w.cam.position
			var t := create_tween()
			t.tween_property(w.cam, "rotation:z", PI, 0.9).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(w.cam, "position:y", was.y - 0.55, 0.9)
			t.tween_callback(func() -> void: town.hud.tell("The whole estate's upside down! And the sky's under your feet.", "Całe osiedle do góry nogami! A niebo masz pod stopami."))
			t.tween_property(w.cam, "rotation:z", PI + 0.12, 0.8).set_trans(Tween.TRANS_SINE)
			t.tween_property(w.cam, "rotation:z", PI - 0.12, 1.2).set_trans(Tween.TRANS_SINE)
			t.tween_property(w.cam, "rotation:z", PI, 0.8).set_trans(Tween.TRANS_SINE)
			t.tween_property(w.cam, "rotation:z", TAU, 0.9).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(w.cam, "position:y", was.y, 0.9)
			t.tween_callback(func() -> void:
				w.cam.rotation.z = 0.0
				w.cam.position = was
				w.frozen = false
				_busy = false
				_found("beater"))
		"goal": _kick()
		"phone":
			_ring = 14.0
			var i := int(life.told.get("calls", 0))
			life.told["calls"] = i + 1
			Sfx.near("tick")
			town.hud.say(Words.two("The telephone", "Telefon"), CALLS[i % CALLS.size()])
			_found("phone")
		"mural": _paint()
		"books":
			var i := int(life.told.get("books", 0))
			life.told["books"] = i + 1
			Sfx.near("flutter", -6.0)
			town.hud.tell(BOOKS[i % BOOKS.size()][0], BOOKS[i % BOOKS.size()][1])
			_found("books")
		"cat":
			Sfx.near("purr")
			w.hands.work("Give it", 1.2)
			get_tree().create_timer(1.2, false).timeout.connect(func() -> void: w.hands.work("", 0.0))
			town.hud.tell("This is Mruczek. He's got a bench, a flowerpot, and now a friend as well.", "To Mruczek. Ma ławkę, doniczkę, a teraz jeszcze kogoś do towarzystwa.")
			_found("cat")
		"chalk":
			var n := int(life.told.get("chalk", 0))
			if n < 5:
				_busy = true
				w.hands.work("Look for it", 1.5)
				await get_tree().create_timer(1.5, false).timeout
				w.hands.work("", 0.0)
				_busy = false
				life.told["chalk"] = n + 1
				_show_chalk()
				Sfx.near("glint", -6.0)
				town.hud.tell(["A house. With smoke, because somebody's at home.", "A cat. Mruczek would like it.", "A flower that needs no watering.", "A rainbow, without any rain!", "And a heart. For whoever comes by next."][n], ["Dom. Z kominem, bo ktoś w nim mieszka.", "Kot. Mruczkowi by się spodobał.", "Kwiatek, którego nie trzeba podlewać.", "Tęcza, i to bez deszczu!", "I serce. Dla następnej osoby, która tędy przejdzie."][n])
			else:
				life.told["chalk"] = 0
				_show_chalk()
				town.hud.tell("The rain's washed it away, all but the sun. There's room for new ones!", "Deszcz wszystko zmył, zostało tylko słońce. Jest miejsce na nowe!")
			life.save()
			_found("chalk")
		"gnome":
			var n := int(life.told.get("gnome", 0))
			if not life.today.has("gnome"):
				life.today["gnome"] = 1
				n += 1
				life.told["gnome"] = n
				life.money += 1
			Sfx.near("glint", -4.0)
			town.hud.tell("Found him! That's %d so far. But he never stays: tomorrow he'll be standing somewhere else among the flats." % n, "Znaleziony! Licznik krasnala: %d. Ale on nie lubi stać w miejscu: jutro będzie gdzie indziej między blokami." % n)
			life.save()
			_found("gnome")
		"feeder":
			var cold: bool = int(life.Year.at(life.day)[0]) in [11, 12, 1, 2, 3]
			w.hands.work("Give it", 1.0)
			get_tree().create_timer(1.0, false).timeout.connect(func() -> void: w.hands.work("", 0.0))
			Sfx.near("bird", 6.0)
			_birds_t = 26.0
			town.hud.tell("Great tits! In the frost a handful of sunflower seeds can save their day. Never bread, never anything salty." if cold else "Great tits! In summer they find enough by themselves, so only a pinch. Water's what they like best now.", "Sikorki! W mróz garść słonecznika potrafi uratować im dzień. Nigdy chleb ani nic słonego." if cold else "Sikorki! Latem same znajdą dość jedzenia, więc tylko szczypta. Teraz najbardziej ucieszy je woda.")
			_found("feeder")
		"puddle":
			var ice: bool = life.Year.at(life.day)[2] == "winter"
			var p: Vector3 = _at["puddle"]
			w.velocity = ((p - w.global_position) * Vector3(1, 0, 1)).limit_length(1.0) * 4.0 + Vector3.UP * 4.2
			_busy = true
			await get_tree().create_timer(0.48, false).timeout
			_busy = false
			if ice:
				Sfx.near("glint")
				w.velocity += -w.global_basis.z * 5.0
				town.hud.tell("Ice! Wheee! In winter puddles are for sliding.", "Lód! Juhu! Zimą kałuże są do ślizgania.")
			else:
				Sfx.near("splash")
				w.shake(0.3)
				if town.lido:
					town.lido.splash(p + Vector3.UP * 0.1, 0.8)
				town.hud.tell("SPLASH! The paper boat's survived it.", "CHLUP! Papierowa łódeczka przeżyła.")
			_found("puddle")


func _paint() -> void:
	var life: Node = town.life
	var n := int(life.told.get("mural", 0))
	if n >= 4:
		town.hud.tell("The sun, the bison, the houses and the Oder: and you painted them.", "Słońce, żubr, domy i Odra: to wszystko twoja robota.")
		return
	_busy = true
	town.walker.hands.work("Look for it", 1.8)
	await get_tree().create_timer(1.8, false).timeout
	town.walker.hands.work("", 0.0)
	_busy = false
	life.told["mural"] = n + 1
	life.save()
	_paint_wall()
	Sfx.near("glint")
	town.hud.tell(["Blue sky, white clouds. What next?", "The sun's up, and the hills are green.", "Now the houses have colours, and the bison has his brown coat.", "The Oder, full of fish. The wall's finished, and it stays like that!"][n], ["Niebieskie niebo, białe chmury. Co dalej?", "Świeci słońce, a wzgórza się zazieleniły.", "Teraz domy mają kolory, a żubr brązowe futro.", "I Odra pełna ryb. Mur skończony i tak już zostanie!"][n])
	if n == 3:
		Sfx.near("clap")
	_found("mural")


# ------------------------------------------------------------------ the goal
func _kick() -> void:
	var w: CharacterBody3D = town.walker
	var d: Vector3 = -w.cam.global_basis.z
	var up := 2.2
	var from: Vector3 = _goal.affine_inverse() * w.cam.global_position            # it goes to where you're looking, wherever you stand beside it
	var way: Vector3 = _goal.basis.inverse() * d
	if way.z < -0.2:
		var at_: Vector3 = from + way * (from.z / -way.z)
		at_.y = clampf(at_.y, 0.15, 2.6)
		var to: Vector3 = _goal * at_ - _ball.position
		d = Vector3(to.x, 0, to.z)
		var secs := d.length() / 11.5
		up = clampf(to.y / secs + 4.9 * secs, 0.5, 7.0)
	d.y = 0.0
	d = d.normalized()
	_v = d * 11.5 + Vector3.UP * up
	_fly = 0.0
	Sfx.near("thunk")


func _roll(dt: float) -> void:
	_fly += dt
	_v.y -= 9.8 * dt
	var was := _ball.position
	_ball.position += _v * dt
	var g: float = town.height(_ball.position.x, _ball.position.z) + 0.11
	if _ball.position.y < g:
		_ball.position.y = g
		var hard := absf(_v.y) > 1.0                                          # (a bounce takes some of it; rolling takes the rest, slowly)
		_v.y = absf(_v.y) * 0.5 if hard else 0.0
		var k := 0.90 if hard else 1.0 - minf(1.0, dt * 0.7)
		_v.x *= k
		_v.z *= k
	_ball.rotate_x(-_v.length() * dt / 0.11 * 0.6)
	var a := _goal.affine_inverse() * was
	var b := _goal.affine_inverse() * _ball.position
	if a.z > 0.18 and b.z <= 0.18:
		var x := lerpf(a.x, b.x, (a.z - 0.18) / maxf(0.001, a.z - b.z))
		if absf(x - _keeper.position.x) < 0.52 and b.y < 1.42:                # the bear's got it
			_v = Vector3(-_v.x, 1.5, -_v.z) * 0.35
			_ball.position = was
			goals = 0
			Sfx.near("thunk")
			town.hud.tell("Saved! Not bad, for a bear made of cardboard.", "Obroniona! Nieźle, jak na misia z tektury.")
		elif absf(x) < 1.52 and b.y < 2.0:
			goals += 1
			town.life.told["goals"] = int(town.life.told.get("goals", 0)) + 1
			Sfx.near("cheer", -6.0)
			_v *= 0.12
			town.hud.tell("GOAL! That's %d in a row." % goals if goals > 1 else "GOAL!", "GOL! Już %d z rzędu." % goals if goals > 1 else "GOL!")
			_found("goal")
		elif absf(x) < 1.75 and b.y < 2.2:
			_v = Vector3(-_v.x, 1.0, -_v.z) * 0.5
			_ball.position = was
			goals = 0
			Sfx.near("clang")
			town.hud.tell("The post!", "Słupek!")
		else:
			goals = 0
	if b.z < -1.4 or b.z < 0.1 and absf(b.x) < 1.6 and b.z < -0.8:           # the net, or the wall behind
		_v = Vector3(0, minf(_v.y, 0.0), 0)
	if _fly > 3.0 or _fly > 1.0 and _v.length() < 0.4:
		_fly = -1.0
		_v = Vector3.ZERO
		_ball.position = _home


# ------------------------------------------------------------------ all the time
var _day := -1
func _process(dt: float) -> void:
	if _at.is_empty() or town.walker == null or town.life == null:
		return
	_t += dt
	if _day != town.life.day:
		if _day < 0:
			_paint_wall()
			_show_chalk()
		_day = town.life.day
		_move_gnome()
	var p: Vector3 = town.walker.global_position
	if _fly >= 0.0:
		_roll(minf(dt, 0.04))
	if p.distance_squared_to(_goal.origin) < 2500.0:
		_keeper.position.x = 1.05 * sin(_t * 1.35)
		_keeper.rotation.z = 0.10 * cos(_t * 1.35)
	_ring -= dt
	if _ring <= 0.0 and p.distance_to(_at["phone"]) < 45.0 and town.hud.page == "":          # it rings when somebody comes by
		_ring = 4.5
		Sfx.at("bikebell", _at["phone"] + Vector3.UP * 1.4)
	if _birds_t > 0.0:
		_birds_t -= dt
		for i in _birds.size():
			var b := _birds[i]
			b.visible = _birds_t > i * 1.5 and _birds_t < 25.0 - i * 0.9
			b.position.y = 1.345 + 0.025 * maxf(0.0, sin(_t * 9.0 + i * 2.0))
			b.rotation.y = i * 1.7 + 0.8 * sin(_t * 0.9 + i)


## The nearest you haven't found yet (life.gd ideas())
func nearest(p: Vector3) -> String:
	var best := ""
	for id: String in ALL:
		if not id in have() and _at.has(id) and (best == "" or (_at[id] as Vector3).distance_to(p) < (_at[best] as Vector3).distance_to(p)):
			best = id
	return best


func where(id: String) -> Vector3:
	return _at[id]
