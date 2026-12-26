extends Node3D
## Łężczok (/root/Town/Reserve, the northern map; asked: "build the Łężczok bird hide"): the ponds that monks dug in the 13th century, reeds, the Hussars' Alley between two of them, a tower to climb and a hide to watch birds from (hide_game.gd),
## and the Sobieski Oak: 690 cm round at breast height, 850 at the ground, 33 m tall, two trunks from 3.5 m up, a little wooden fence round it (oak_game.gd). True: all of that, the kinds of birds, the tower (its look is made up). The ground is made up (tools/north.py).

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Animal := preload("res://scripts/animal.gd")
const Trees := preload("res://scripts/battle/props_trees.gd")
const WATER := 2.6
const TOWER := Vector2(-212.0, 16.0)
const UP := 4.6                                    # the tower's floor, over the ground
const HIDE := Vector2(-243.0, 89.5)
const OAK := Vector2(-300.0, 63.0)
const LODGE := Vector2(-572.0, 52.0)
const WOOD := Color(0.50, 0.36, 0.23)
## The kinds you look for: [name, what to look for, one thing about it], [English, Polish] each
const BIRDS := {
	"swan": [["Mute swan", "Łabędź niemy"], ["Big and white, with a long bent neck.", "Duży, biały, z długą, wygiętą szyją."], ["It needs a long run over the water before it can fly.", "Żeby wzlecieć, musi się długo rozpędzać po wodzie."]],
	"mallard": [["Mallard", "Krzyżówka"], ["A duck with a shiny green head.", "Kaczka z błyszczącą zieloną głową."], ["Only the drake has the green head. She's brown, so that nobody sees her on the nest.", "Zieloną głowę ma tylko kaczor. Kaczka jest brązowa, żeby nikt nie zauważył jej na gnieździe."]],
	"heron": [["Grey heron", "Czapla siwa"], ["Tall and grey, on long legs, standing quite still at the edge.", "Wysoka, szara, na długich nogach. Stoi nieruchomo przy brzegu."], ["It can stand like that for an hour. Then: snap!", "Potrafi tak stać godzinę. A potem: ciach!"]],
	"pochard": [["Red-crested pochard", "Hełmiatka"], ["A duck with a round orange head and a red bill.", "Kaczka z okrągłą, pomarańczową głową i czerwonym dziobem."], ["It's rare in Poland, but it likes Łężczok.", "W Polsce jest rzadka, ale w Łężczoku jej się podoba."]],
	"bittern": [["Bittern", "Bąk"], ["Striped like the reeds. It stretches its neck straight up, so that you take it for one.", "W paski jak trzciny. Wyciąga szyję prosto w górę, żeby ktoś go z nimi pomylił."], ["In spring it booms like somebody blowing across a bottle. You can hear it kilometres away!", "Wiosną buczy, jakby ktoś dmuchał w butelkę. Słychać go z kilku kilometrów!"]],
	"harrier": [["Marsh harrier", "Błotniak stawowy"], ["Big and brown. It glides low over the reeds, its wings held up like a V.", "Duży i brązowy. Szybuje nisko nad trzcinami, ze skrzydłami w kształcie litery V."], ["It nests on the ground, in the middle of the reeds.", "Gniazdo zakłada na ziemi, w samym środku trzcin."]],
	"oriole": [["Golden oriole", "Wilga"], ["Bright yellow, with black wings. It sits high up.", "Jaskrawożółta, z czarnymi skrzydłami. Siedzi wysoko."], ["It flies to Africa for the winter, and only comes back in May.", "Na zimę leci do Afryki i wraca dopiero w maju."]],
	"warbler": [["Great reed warbler", "Trzciniak"], ["Small and brown. It climbs about on the reeds, and never keeps still.", "Mały i brązowy. Wspina się po trzcinach i ani chwili nie usiedzi."], ["It's small, but it sings louder than anybody else here.", "Mały, ale śpiewa tu najgłośniej ze wszystkich."]]}
var town: Node3D
var blocks: Array = []
var _solids: Array = []
var _t := 0.0
var _pads: Array[Node3D] = []


func y_at(p: Vector2) -> float:
	return town.height(p.x, p.y)


func w(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, y_at(p) + up, p.y)


func floor_in(_x: float, _z: float) -> float:
	return -999.0


## How far out of the middle of a pond (1 is its edge); as tools/north.py has it
func shore(p: Vector2, k: String) -> float:
	var q: Array = town.head["ponds"][k]
	var a := atan2((p.y - q[1]) / q[3], (p.x - q[0]) / q[2])
	return Vector2((p.x - q[0]) / q[2], (p.y - q[1]) / q[3]).length() / (1.0 + 0.05 * sin(3.0 * a + k.length()) + 0.035 * sin(5.0 * a + 2.0 * k.length()))


func edge(k: String, a: float, out := 1.0) -> Vector2:
	var q: Array = town.head["ponds"][k]
	var r: float = 1.0 + 0.05 * sin(3.0 * a + k.length()) + 0.035 * sin(5.0 * a + 2.0 * k.length())
	return Vector2(q[0] + cos(a) * float(q[2]) * r * out, q[1] + sin(a) * float(q[3]) * r * out)


func build() -> void:
	_tower()
	_hide()
	_oak()
	_lodge()
	_signs()
	_reeds()
	_lilies()
	var b := StaticBody3D.new()
	for q: Array in _solids:                                             # [transform, size]
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.transform = q[0]
		b.add_child(c)
	add_child(b)


func _solid(at_: Vector3, size: Vector3, turn := Basis()) -> void:
	_solids.append([Transform3D(turn, at_), size])


# ------------------------------------------------------------------ the tower
func _tower() -> void:
	var k := Kit.new()
	var o := w(TOWER)
	for x: float in [-1.6, 1.6]:
		for z: float in [-1.6, 1.6]:
			k.box(o + Vector3(x, -0.4, z), Vector3(0.20, UP + 3.0, 0.20), WOOD, Kit.WOOD, 0.02)
			_solid(o + Vector3(x, UP * 0.5, z), Vector3(0.24, UP, 0.24))
	for e: float in [-1.0, 1.0]:                                             # crosses against the wind
		for s: float in [-1.0, 1.0]:
			k.tube([o + Vector3(-1.6 * s, 0.4, 1.6 * e), o + Vector3(1.6 * s, UP - 0.4, 1.6 * e)], 0.055, WOOD.darkened(0.1), Kit.WOOD, 8)
			k.tube([o + Vector3(-1.6, 0.4 if s < 0.0 else UP - 0.4, 1.6 * e), o + Vector3(-1.6, UP - 0.4 if s < 0.0 else 0.4, -1.6 * e)], 0.055, WOOD.darkened(0.1), Kit.WOOD, 8)
	for i in 14:
		k.box(o + Vector3(-1.69 + i * 0.26, UP - 0.07, 0), Vector3(0.245, 0.07, 3.7), WOOD.lightened(0.05 * float(i % 3)), Kit.WOOD, 0.008)
	_solid(o + Vector3(0, UP - 0.1, 0), Vector3(3.7, 0.2, 3.7))
	for q: Array in [[Vector3(-1.75, 0, 0), Vector3(0.08, 0.08, 3.6)], [Vector3(0, 0, -1.75), Vector3(3.6, 0.08, 0.08)], [Vector3(0, 0, 1.75), Vector3(3.6, 0.08, 0.08)], [Vector3(1.75, 0, -1.2), Vector3(0.08, 0.08, 1.2)], [Vector3(1.75, 0, 1.2), Vector3(0.08, 0.08, 1.2)]]:          # the railing: open where the stairs come up
		for h: float in [0.35, 0.70, 1.05]:
			k.box(o + Vector3(0, UP + h, 0) + q[0], q[1], WOOD, Kit.WOOD, 0.01)
		_solid(o + Vector3(0, UP + 0.6, 0) + q[0], (q[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0, 1.2, 0))
	k.at_ = Transform3D(Basis(Vector3.UP, PI * 0.25), o + Vector3(0, UP + 2.55, 0))
	k.turn(Vector3.ZERO, [[3.1, 0.0], [3.05, 0.06], [0.0001, 1.5]], Color(0.36, 0.30, 0.22), Kit.WOOD, 4)
	k.at_ = Transform3D()
	var long := 8.6                                                         # the stairs, down to the east
	var foot := y_at(TOWER + Vector2(1.7 + long, 0))
	var rise := o.y + UP - foot
	for i in 20:
		var f := (i + 0.5) / 20.0
		k.box(Vector3(o.x + 1.75 + long * f, o.y + UP - rise * f - 0.10, o.z), Vector3(0.40, 0.06, 1.25), WOOD.lightened(0.04 * float(i % 2)), Kit.WOOD, 0.01)
	for e: float in [-0.68, 0.68]:
		k.tube([Vector3(o.x + 1.75, o.y + UP - 0.15, o.z + e), Vector3(o.x + 1.75 + long, foot - 0.10, o.z + e)], 0.07, WOOD.darkened(0.08), Kit.WOOD, 8)
		k.tube([Vector3(o.x + 1.75, o.y + UP + 0.95, o.z + e), Vector3(o.x + 1.75 + long, foot + 0.95, o.z + e)], 0.045, WOOD, Kit.WOOD, 8)
		for i in 6:
			var f := i / 5.0
			k.box(Vector3(o.x + 1.75 + long * f, o.y + UP - rise * f - 0.2, o.z + e), Vector3(0.09, 1.15, 0.09), WOOD, Kit.WOOD, 0.01)
	k.put(self)
	var tilt := atan2(rise, long)
	var mid := Vector3(o.x + 1.75 + long * 0.5, o.y + UP - rise * 0.5, o.z)
	var turn := Basis(Vector3.BACK, -tilt)
	_solid(mid - turn.y * 0.13, Vector3(sqrt(long * long + rise * rise) + 0.3, 0.2, 1.3), turn)
	for e: float in [-0.70, 0.70]:
		_solid(mid + Vector3(0, 0.5, e), Vector3(sqrt(long * long + rise * rise), 1.2, 0.08), turn)
	for i in 5:
		blocks.append([TOWER.x + 1.5 + i * 1.6, TOWER.y, 0.8])
	for x: float in [-1.6, 0.0, 1.6]:
		for z: float in [-1.6, 0.0, 1.6]:
			blocks.append([TOWER.x + x, TOWER.y + z, 0.7])


# ------------------------------------------------------------------ the hide: a wooden wall with a slit, a bench, a roof of reeds
func _hide() -> void:
	var k := Kit.new()
	var o := w(HIDE)
	o.y = maxf(o.y, WATER + 0.35)
	k.box(o + Vector3(0, -0.5, -0.2), Vector3(4.6, 0.55, 3.0), WOOD.darkened(0.15), Kit.WOOD, 0.02)
	_solid(o + Vector3(0, -0.15, -0.2), Vector3(4.6, 0.4, 3.0))
	for i in 16:                                                            # the front: boards, but for the slit
		var x := -2.18 + i * 0.29
		k.box(o + Vector3(x, 0.0, 1.2), Vector3(0.275, 1.16, 0.05), WOOD.lightened(0.05 * float(i % 3)), Kit.WOOD, 0.008)
		k.box(o + Vector3(x, 1.60, 1.2), Vector3(0.275, 0.62, 0.05), WOOD.lightened(0.05 * float((i + 1) % 3)), Kit.WOOD, 0.008)
	_solid(o + Vector3(0, 1.1, 1.2), Vector3(4.6, 2.2, 0.1))
	for e: float in [-2.25, 2.25]:
		for i in 5:
			k.box(o + Vector3(e, 0.0, 1.05 - i * 0.40), Vector3(0.05, 2.2, 0.385), WOOD.lightened(0.05 * float(i % 3)), Kit.WOOD, 0.008)
		_solid(o + Vector3(e, 1.1, 0.25), Vector3(0.1, 2.2, 1.95))
	k.box(o + Vector3(0, 0.42, 0.62), Vector3(3.8, 0.05, 0.34), WOOD.lightened(0.12), Kit.WOOD, 0.01)
	for e: float in [-1.6, 0.0, 1.6]:
		k.box(o + Vector3(e, 0.0, 0.62), Vector3(0.10, 0.42, 0.30), WOOD, Kit.WOOD, 0.01)
	_solid(o + Vector3(0, 0.22, 0.62), Vector3(3.8, 0.45, 0.36))
	for i in 34:                                                            # the thatch
		var x := -2.6 + i * 0.158
		k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.16 + 0.02 * sin(i * 2.7)), o + Vector3(x, 2.40, -0.1))
		k.box(Vector3.ZERO, Vector3(0.165, 0.10, 3.5 + 0.12 * sin(i * 5.1)), Color(0.62, 0.52, 0.32).darkened(0.12 * float(absi(hash(i)) % 3)), Kit.CLOTH, 0.03)
		k.at_ = Transform3D()
	k.put(self)
	for x: float in [-2.2, -0.8, 0.8, 2.2]:
		blocks.append([HIDE.x + x, HIDE.y + 1.2, 0.9])
	for e: float in [-2.25, 2.25]:
		blocks.append([HIDE.x + e, HIDE.y + 0.2, 0.7])


# ------------------------------------------------------------------ the oak
func _oak() -> void:
	var o := w(OAK)
	var k := Kit.new()
	var bark := Color(0.150, 0.128, 0.105)
	var rings: Array = []
	for q: Array in [[-0.4, 1.75], [0.0, 1.38], [0.45, 1.20], [0.9, 1.05], [1.0, 0.0001]]:          # (its foot; above that the two trunks are as good as one)
		rings.append([q[1], q[0] + 0.4])
	k.turn(o + Vector3(0, -0.4, 0), rings, bark, Kit.BAKED, 40, Vector2(1.0, 0.94), 0.10)
	for i in 7:                                                             # roots, like toes
		var a := i * TAU / 7.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		k.limb([o + d * 0.75 + Vector3(0, 0.95, 0), o + d * 1.40 + Vector3(0, 0.25, 0), o + d * 2.35 + Vector3(0, -0.15, 0)], [0.42, 0.34, 0.12], bark, Kit.BAKED, 12)
	k.put(self)
	for q: Array in [[Vector3(-0.42, -0.5, 0.05), 2.0, 0.4, 0.085], [Vector3(0.42, -0.5, -0.05), 2.2, 2.6, -0.085]]:          # two big oaks that grew into one: their feet are inside the trunk, and higher up they part
		var t := MeshInstance3D.new()
		t.mesh = Trees.tree_mesh("temperate", 0)
		town.seasonal.append([t, 0])
		add_child(t)
		t.transform = Transform3D(Basis(Vector3.BACK, q[3]) * Basis(Vector3.UP, q[2]) * Basis.from_scale(Vector3(0.78, 1.0, 0.78) * float(q[1])), o + q[0])
	_solid(o + Vector3(0, 1.8, 0), Vector3(2.3, 4.4, 2.3))
	_solid(o + Vector3(0, 1.8, 0), Vector3(2.3, 4.4, 2.3), Basis(Vector3.UP, PI * 0.25))
	k = Kit.new()                                                           # the fence, open towards the alley
	var last := Vector3.INF
	for i in 27:
		var a := -PI * 0.5 + 0.28 + (TAU - 0.56) * i / 26.0
		var p := OAK + Vector2(cos(a), sin(a)) * 4.6
		var q := w(p)
		k.box(q + Vector3(0, -0.2, 0), Vector3(0.10, 1.05, 0.10), WOOD, Kit.WOOD, 0.012)
		if last != Vector3.INF:
			for h: float in [0.40, 0.72]:
				k.tube([last + Vector3.UP * h, q + Vector3.UP * h], 0.035, WOOD.lightened(0.05), Kit.WOOD, 7)
			var m := (last + q) * 0.5
			var d := q - last
			_solid(m + Vector3(0, 0.45, 0), Vector3(Vector2(d.x, d.z).length() + 0.05, 0.9, 0.08), Basis(Vector3.UP, atan2(-d.z, d.x)))
		last = q
		blocks.append([p.x, p.y, 0.4])
	k.put(self)
	blocks.append([OAK.x, OAK.y, 1.9])


## The hunting lodge from the 18th century, at the end of the alley (its look is made up)
func _lodge() -> void:
	var o := w(LODGE)
	var k := Kit.new()
	var cream := Color(0.88, 0.84, 0.74)
	k.box(o + Vector3(0, -0.6, 0), Vector3(9.6, 1.0, 13.6), Color(0.50, 0.47, 0.43), Kit.BAKED, 0.04)
	k.box(o + Vector3(0, 0.4, 0), Vector3(9.2, 3.2, 13.2), cream, Kit.PAINT, 0.03)
	for e: float in [-1.0, 1.0]:                                            # beams, windows, a door towards the alley
		for i in 5:
			k.box(o + Vector3(e * 4.62, 0.4, -6.4 + i * 3.2), Vector3(0.06, 3.2, 0.20), WOOD.darkened(0.2), Kit.WOOD, 0.01)
		k.box(o + Vector3(e * 4.62, 3.42, 0), Vector3(0.06, 0.20, 13.2), WOOD.darkened(0.2), Kit.WOOD, 0.01)
		for i in 4:
			if e > 0.0 and i == 1:
				k.box(o + Vector3(4.63, 0.4, -4.8 + i * 3.2), Vector3(0.08, 2.2, 1.15), Color(0.26, 0.36, 0.24), Kit.WOOD, 0.02)
				continue
			k.box(o + Vector3(e * 4.63, 1.35, -4.8 + i * 3.2), Vector3(0.06, 1.35, 1.05), Color(0.94, 0.93, 0.90), Kit.PAINT, 0.01)
			for s: float in [-0.23, 0.23]:
				k.box(o + Vector3(e * 4.67, 1.42, -4.8 + i * 3.2 + s), Vector3(0.03, 1.20, 0.40), Color(0.20, 0.27, 0.33), Kit.GLAZE, 0.005)
				k.box(o + Vector3(e * 4.68, 1.30, -4.8 + i * 3.2 + s * 3.6), Vector3(0.05, 1.45, 0.48), Color(0.26, 0.36, 0.24), Kit.WOOD, 0.01)
	for e: float in [-1.0, 1.0]:                                            # a steep roof
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.86), o + Vector3(e * 2.55, 6.05, 0))
		k.box(Vector3.ZERO, Vector3(8.0, 0.18, 14.6), Color(0.46, 0.22, 0.16), Kit.BAKED, 0.03)
		k.at_ = Transform3D()
		var y := e * 6.6
		for i in 10:
			var f := i / 10.0
			k.box(o + Vector3(0, 3.6 + 5.1 * f, y), Vector3(9.2 * (1.0 - f), 0.52, 0.16), WOOD.lightened(0.06 * float(i % 2)), Kit.WOOD, 0.01)
	k.box(o + Vector3(-1.2, 7.6, 2.5), Vector3(0.9, 2.2, 0.9), Color(0.55, 0.28, 0.20), Kit.BAKED, 0.02)
	for e: float in [-1.0, 1.0]:                                            # antlers over the door
		k.limb([o + Vector3(4.70, 3.0, -1.6 + e * 0.06), o + Vector3(4.80, 3.35, -1.6 + e * 0.30), o + Vector3(4.85, 3.75, -1.6 + e * 0.34)], [0.03, 0.025, 0.01], Color(0.80, 0.72, 0.58), Kit.SOFT, 7)
		k.limb([o + Vector3(4.78, 3.30, -1.6 + e * 0.27), o + Vector3(4.92, 3.50, -1.6 + e * 0.52)], [0.022, 0.008], Color(0.80, 0.72, 0.58), Kit.SOFT, 6)
	k.put(self)
	_solid(o + Vector3(0, 2.5, 0), Vector3(9.6, 6.0, 13.6))
	for x in range(-3, 4):
		for z in range(-5, 6):
			blocks.append([LODGE.x + x * 1.5, LODGE.y + z * 1.4, 0.7])


func _signs() -> void:
	var k := Kit.new()
	for q: Array in [[Vector2(28.0, 57.5), -PI * 0.5, "REZERWAT PRZYRODY\nŁĘŻCZOK", "Osiem stawów z XIII wieku.\nPonad połowa gatunków ptaków Polski.\nMów szeptem!"], [Vector2(-196.0, 41.0), PI, "WIEŻA WIDOKOWA", "Wejdź i popatrz\nna staw Brzeziniak."],
		[Vector2(-292.5, 48.5), PI, "DĄB SOBIESKIEGO", "ponad 400 lat\n33 m wysokości\n690 cm obwodu"], [Vector2(-234.0, 50.0), PI, "CZATOWNIA", "Ptaki słyszą lepiej niż ty.\nCiii..."]]:
		var o := w(q[0])
		var n := Node3D.new()
		add_child(n)
		n.position = o
		n.rotation.y = q[1]
		var s := Kit.new()
		for e: float in [-0.62, 0.62]:
			s.box(Vector3(e, -0.3, 0), Vector3(0.12, 2.35, 0.12), WOOD, Kit.WOOD, 0.015)
		s.box(Vector3(0, 0.75, 0), Vector3(1.36, 1.05, 0.06), Color(0.93, 0.90, 0.80), Kit.PAINT, 0.012)
		s.box(Vector3(0, 1.72, 0), Vector3(1.36, 0.10, 0.07), Color(0.20, 0.40, 0.24), Kit.PAINT, 0.012)
		for e: float in [-1.0, 1.0]:
			s.at_ = Transform3D(Basis(Vector3.RIGHT, e * 0.6), Vector3(0, 2.06, e * 0.16))
			s.box(Vector3.ZERO, Vector3(1.7, 0.04, 0.46), WOOD.darkened(0.15), Kit.WOOD, 0.01)
			s.at_ = Transform3D()
		s.put(n)
		for t: Array in [[q[2], 1.50 if str(q[2]).contains("\n") else 1.56, 0.0017, Color(0.12, 0.32, 0.18)], [q[3], 1.06, 0.0013, Color(0.16, 0.18, 0.16)]]:
			var l := Label3D.new()
			l.text = t[0]
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.font_size = 64
			l.pixel_size = t[2]
			l.outline_size = 0
			l.modulate = t[3]
			l.position = Vector3(0, t[1], 0.034)
			l.visibility_range_end = 30.0
			n.add_child(l)
		_solid(o + Vector3(0, 0.9, 0), Vector3(1.4, 2.2, 0.14), Basis(Vector3.UP, q[1]))
		blocks.append([q[0].x, q[0].y, 0.7])
	k.put(self)


# ------------------------------------------------------------------ reeds and water lilies
static func reed_mesh() -> ArrayMesh:
	var k := Kit.new()
	for i in 9:
		var a := i * 2.4
		var r := 0.07 + 0.045 * i
		var p := Vector3(cos(a) * r, -0.5, sin(a) * r)
		var h := 1.7 + 0.75 * fposmod(i * 0.618, 1.0)
		var lean := Vector3(cos(a + 0.8), 0, sin(a + 0.8)) * 0.14 * h
		var c := Color(0.42, 0.46, 0.20).lerp(Color(0.60, 0.54, 0.30), fposmod(i * 0.37, 1.0))
		k.tube([p, p + Vector3(0, h * 0.6, 0) + lean * 0.35, p + Vector3(0, h, 0) + lean], [0.014, 0.011, 0.003], c, Kit.SOFT, 3)
		for e in 2:                                                          # leaves
			var q := p + Vector3(0, h * (0.40 + 0.22 * e), 0) + lean * 0.3
			var d := Vector3(cos(a * 1.7 + e * 2.6), 0, sin(a * 1.7 + e * 2.6))
			k.tube([q, q + d * 0.18 + Vector3(0, 0.22, 0), q + d * 0.44 + Vector3(0, 0.12, 0)], [0.016, 0.013, 0.002], c.lightened(0.05), Kit.SOFT, 3)
		if i % 3 == 0:                                                       # a brown head on some
			k.tube([p + Vector3(0, h - 0.05, 0) + lean * 0.95, p + Vector3(0, h + 0.24, 0) + lean * 1.1], [0.028, 0.026], Color(0.30, 0.19, 0.11), Kit.CLOTH, 6)
	return k.mesh()


## Where they don't grow: before the hide's slit and the tower
func _open_water(p: Vector2) -> bool:
	return absf(p.x - HIDE.x) < 7.0 and p.y < 125.0 and p.y > 80.0 or p.distance_to(TOWER) < 9.0


func _reeds() -> void:
	var m := reed_mesh()
	var r := RandomNumberGenerator.new()
	r.seed = 1957
	for k: String in town.head["ponds"]:
		var q: Array = town.head["ponds"][k]
		var n := int(TAU * (float(q[2]) + float(q[3])) * 0.5 / 0.75)
		var part: Array[Transform3D] = []
		for i in n:
			var a := TAU * i / n
			if sin(a * 7.0 + q[2]) + 0.6 * sin(a * 17.0) < -0.75:                 # gaps, where you see the water
				_flush(m, part)
				continue
			for row in 2:
				var p := edge(k, a + r.randf_range(-0.004, 0.004), 0.992 - row * r.randf_range(0.010, 0.026))
				if _open_water(p):
					continue
				var y := maxf(town.height(p.x, p.y), WATER - 0.7)
				part.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.85, 1.25)), Vector3(p.x, y + 0.45, p.y)))
			if part.size() >= 70:
				_flush(m, part)
		_flush(m, part)


func _flush(m: Mesh, part: Array[Transform3D]) -> void:
	if part.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = part.size()
	var mid := Vector3.ZERO
	for t in part:
		mid += t.origin / part.size()
	for i in part.size():
		mm.set_instance_transform(i, Transform3D(part[i].basis, part[i].origin - mid))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.position = mid
	mi.visibility_range_end = 190.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	part.clear()


func _lilies() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for q: Array in [["Grabowiec", -1.05], ["Brzeziniak", 1.0], ["Salm", 1.4], ["Babiczak", -1.5], ["Brzeziniak", 0.45]]:
		var k := Kit.new()
		var c := edge(q[0], q[1], 0.86)
		for i in 26:
			var p := Vector3(r.randf_range(-7, 7), 0.012, r.randf_range(-5, 5))
			var s := r.randf_range(0.16, 0.30)
			k.turn(p, [[s, 0.0], [s * 1.02, 0.012], [0.0001, 0.008]], Color(0.20, 0.42, 0.18).lightened(r.randf() * 0.12), Kit.GLAZE, 14)
			if i % 5 == 0:
				for j in 7:
					var a := TAU * j / 7.0
					k.ball(p + Vector3(cos(a) * 0.06, 0.055, sin(a) * 0.06), Vector3(0.05, 0.022, 0.028), Color(0.97, 0.94, 0.95), Kit.SOFT, 8)
				k.ball(p + Vector3(0, 0.07, 0), Vector3.ONE * 0.030, Color(0.96, 0.80, 0.24), Kit.SOFT, 8)
		var n := Node3D.new()
		add_child(n)
		k.put(n).visibility_range_end = 120.0
		n.position = Vector3(c.x, WATER, c.y)
		_pads.append(n)


func season(_s: String) -> void:                                             # (no lilies on the ice)
	var warm: bool = int(town.life.Year.at(town.life.day)[0]) in [5, 6, 7, 8, 9]
	for n in _pads:
		n.visible = warm


# ------------------------------------------------------------------ the birds the game needs that animal.gd hasn't got: made here, moved by hide_game.gd. Their faces to -z
static func bird(kind: String) -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	match kind:
		"pochard":
			var grey := Color(0.46, 0.38, 0.32)
			k.ball(Vector3(0, 0.03, 0.02), Vector3(0.105, 0.085, 0.20), grey, Kit.CLOTH, 18)
			k.ball(Vector3(0, 0.02, 0.02), Vector3(0.112, 0.060, 0.15), Color(0.93, 0.91, 0.87), Kit.CLOTH, 16)
			k.ball(Vector3(0, 0.03, -0.12), Vector3(0.080, 0.085, 0.080), Color(0.08, 0.07, 0.07), Kit.CLOTH, 14)
			k.limb([Vector3(0, 0.07, -0.14), Vector3(0, 0.19, -0.17)], [0.045, 0.040], Color(0.08, 0.07, 0.07), Kit.CLOTH, 12)
			k.ball(Vector3(0, 0.235, -0.18), Vector3(0.062, 0.070, 0.066), Color(0.88, 0.42, 0.14), Kit.CLOTH, 18)
			k.limb([Vector3(0, 0.225, -0.235), Vector3(0, 0.212, -0.31)], [0.022, 0.018], Color(0.86, 0.12, 0.10), Kit.GLAZE, 9)
			for e: float in [-1.0, 1.0]:
				k.ball(Vector3(e * 0.050, 0.25, -0.215), Vector3.ONE * 0.009, Color(0.65, 0.08, 0.06), Kit.GLAZE, 8)
		"bittern":                                                            # stretched up among the reeds
			var straw := Color(0.70, 0.55, 0.30)
			k.limb([Vector3(0, 0.30, 0.10), Vector3(0, 0.42, 0.02), Vector3(0, 0.62, -0.03)], [0.10, 0.125, 0.075], straw, Kit.CLOTH, 16)
			k.limb([Vector3(0, 0.58, -0.03), Vector3(0, 0.78, -0.02), Vector3(0, 0.95, -0.03)], [0.070, 0.050, 0.040], straw, Kit.CLOTH, 14)
			k.limb([Vector3(0, 0.94, -0.03), Vector3(0, 1.00, -0.05), Vector3(0, 1.13, -0.07)], [0.042, 0.030, 0.006], Color(0.62, 0.62, 0.30), Kit.GLAZE, 10)
			for i in 5:                                                       # dark stripes down the front
				var x := -0.055 + i * 0.0275
				k.tube([Vector3(x, 0.40, -0.105 + absf(x) * 0.6), Vector3(x * 0.8, 0.62, -0.10 + absf(x) * 0.5), Vector3(x * 0.55, 0.90, -0.062)], 0.0065, Color(0.24, 0.15, 0.08), Kit.CLOTH, 5)
			for e: float in [-1.0, 1.0]:
				k.ball(Vector3(e * 0.034, 0.975, -0.058), Vector3.ONE * 0.010, Color(0.95, 0.80, 0.16), Kit.GLAZE, 8)
				k.limb([Vector3(e * 0.04, 0.32, 0.05), Vector3(e * 0.045, 0.14, 0.02), Vector3(e * 0.04, -0.2, 0.03)], 0.014, Color(0.55, 0.60, 0.28), Kit.CLOTH, 7)
				k.ball(Vector3(e * 0.10, 0.42, 0.06), Vector3(0.030, 0.12, 0.09), Color(0.50, 0.35, 0.18), Kit.CLOTH, 12)
		"harrier":                                                            # seen from below and the side, gliding
			var brown := Color(0.33, 0.21, 0.13)
			k.limb([Vector3(0, 0, 0.26), Vector3(0, 0.02, 0.05), Vector3(0, 0.03, -0.18)], [0.05, 0.075, 0.055], brown, Kit.CLOTH, 14)
			k.ball(Vector3(0, 0.045, -0.23), Vector3(0.050, 0.048, 0.058), Color(0.82, 0.70, 0.46), Kit.CLOTH, 14)
			k.limb([Vector3(0, 0.040, -0.28), Vector3(0, 0.020, -0.315)], [0.016, 0.004], Color(0.12, 0.12, 0.13), Kit.GLAZE, 7)
			k.box(Vector3(0, 0.0, 0.42), Vector3(0.14, 0.012, 0.34), Color(0.52, 0.52, 0.50), Kit.CLOTH, 0.005)
			for e: float in [-1.0, 1.0]:
				k.limb([Vector3(e * 0.05, 0.04, -0.05), Vector3(e * 0.32, 0.17, -0.07), Vector3(e * 0.68, 0.30, 0.02)], [0.030, 0.022, 0.008], brown, Kit.CLOTH, 8)
				for i in 9:
					var f := (i + 0.5) / 9.0
					var p := Vector3(e * lerpf(0.06, 0.70, f), lerpf(0.05, 0.31, f), lerpf(0.02, 0.05, f))
					k.box(p, Vector3(0.085, 0.008, lerpf(0.26, 0.17, f)), (Color(0.58, 0.58, 0.56) if i in [3, 4, 5] else (brown if i < 3 else Color(0.09, 0.08, 0.08))), Kit.CLOTH, 0.003)
		"oriole":
			var gold := Color(0.97, 0.80, 0.10)
			k.limb([Vector3(0, 0.05, 0.09), Vector3(0, 0.075, 0.02), Vector3(0, 0.115, -0.045)], [0.030, 0.045, 0.036], gold, Kit.CLOTH, 14)
			k.ball(Vector3(0, 0.145, -0.065), Vector3(0.030, 0.029, 0.033), gold, Kit.CLOTH, 14)
			k.limb([Vector3(0, 0.142, -0.095), Vector3(0, 0.138, -0.128)], [0.010, 0.002], Color(0.78, 0.26, 0.20), Kit.GLAZE, 7)
			k.box(Vector3(0, 0.030, 0.145), Vector3(0.034, 0.008, 0.10), Color(0.07, 0.07, 0.07), Kit.CLOTH, 0.003)
			for e: float in [-1.0, 1.0]:
				k.ball(Vector3(e * 0.038, 0.080, 0.03), Vector3(0.014, 0.030, 0.075), Color(0.07, 0.07, 0.07), Kit.CLOTH, 12)
				k.ball(Vector3(e * 0.024, 0.150, -0.080), Vector3.ONE * 0.006, Color(0.45, 0.08, 0.06), Kit.GLAZE, 7)
				k.limb([Vector3(e * 0.014, 0.045, 0.0), Vector3(e * 0.014, 0.0, -0.01)], 0.005, Color(0.35, 0.36, 0.40), Kit.CLOTH, 5)
		"warbler":
			var brown := Color(0.50, 0.38, 0.24)
			k.limb([Vector3(0, 0.03, 0.055), Vector3(0, 0.055, 0.01), Vector3(0, 0.090, -0.03)], [0.020, 0.032, 0.024], brown, Kit.CLOTH, 12)
			k.ball(Vector3(0, 0.050, -0.012), Vector3(0.026, 0.028, 0.030), Color(0.90, 0.84, 0.70), Kit.CLOTH, 12)
			k.ball(Vector3(0, 0.110, -0.040), Vector3(0.021, 0.021, 0.025), brown, Kit.CLOTH, 12)
			k.limb([Vector3(0, 0.110, -0.062), Vector3(0, 0.112, -0.088)], [0.006, 0.001], Color(0.30, 0.24, 0.20), Kit.GLAZE, 6)
			k.box(Vector3(0, 0.012, 0.095), Vector3(0.022, 0.006, 0.075), brown.darkened(0.2), Kit.CLOTH, 0.002)
			for e: float in [-1.0, 1.0]:
				k.ball(Vector3(e * 0.017, 0.114, -0.052), Vector3.ONE * 0.0045, Color(0.05, 0.04, 0.04), Kit.GLAZE, 7)
	k.put(n)
	return n


# ------------------------------------------------------------------ what there is to do
func offer(p: Vector3) -> Array:
	if Vector2(p.x, p.z).distance_to(OAK) < 7.5:
		return ["reserve:oak", "How big is this oak?", "Jak wielki jest ten dąb?"]
	return []


func use(what: String) -> void:
	if what == "oak":
		game("oak")


func talk(_who: String) -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get("olga", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	var cold: bool = int(town.life.Year.at(town.life.day)[0]) in [11, 12, 1, 2, 3]
	h.ask(["Pani Olga whispers", "Pani Olga szepcze"], ["Shhh... They're out there, more kinds than I've got fingers and toes." + (" I'll show you a film from the spring: in winter most of them are in Africa." if cold else "") + " Take the binoculars. I'll say who I'm looking for, and you find them!",
		"Ciii... Są tam, więcej gatunków, niż mam palców u rąk i nóg." + (" Pokażę ci film z wiosny: zimą większość jest w Afryce." if cold else "") + " Weź lornetkę. Ja mówię, kogo szukam, a ty go znajdujesz!"], [
		[mark.call(1) + "Big birds", mark.call(1) + "Duże ptaki", h.how.bind("hide", game.bind("hide", 1))], [mark.call(2) + "Those who hide", mark.call(2) + "Te, które się chowają", h.how.bind("hide", game.bind("hide", 2))],
		[mark.call(3) + "Quick, before they've gone", mark.call(3) + "Szybko, zanim odlecą", h.how.bind("hide", game.bind("hide", 3))]])


func game(which: String, level := 1) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which.trim_suffix(".gd").trim_suffix("_game")).new()
	g.level = level
	town.life.alight()
	town.hud.play(g, true)


func _process(dt: float) -> void:
	_t += dt
	for i in _pads.size():
		_pads[i].position.y = WATER + 0.006 * sin(_t * 1.1 + i)
