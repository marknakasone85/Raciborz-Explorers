extends "res://scripts/pool_game.gd"
## The watchman's round (walls.gd; Pan Baltazar at the prison tower; asked: "a guard's evening round with a lantern"): his room up in the tower, by the light of a lantern that goes where your mouse goes. Look at everything; he goes down to try the door, and when you look again, something's different. What?
## 1: three times, six things. 2: four times, nine. 3: five times, twelve, and a narrower light. Then up on the roof: the town at night, and the watchman's horn. level 0: only up on the roof, whatever the hour.
## True: towers had watchmen, and what they were afraid of was fire (Racibórz burnt in 1426, 1574 and 1637). The room, the things and the jackdaw are made up.

const Walls := preload("res://scripts/walls.gd")
const HALF := 2.9
const ROOM := 3.0
const NAMES := {"jug": ["the jug", "dzbanek"], "candle": ["the candle", "świeca"], "book": ["the thick book", "gruba księga"], "bread": ["the loaf", "bochenek chleba"], "apple": ["the apple", "jabłko"], "cat": ["the cat", "kot"], "boot": ["the boot", "but"], "bell": ["the bell", "dzwonek"], "cheese": ["the cheese", "ser"],
	"basket": ["the basket", "koszyk"], "glass": ["the hourglass", "klepsydra"], "horse": ["the wooden horse", "drewniany konik"], "bucket": ["the bucket", "wiadro"], "drum": ["the drum", "bębenek"], "pumpkin": ["the pumpkin", "dynia"], "keys": ["the keys", "klucze"], "hat": ["the hat", "kapelusz"], "horn": ["the horn", "róg"], "rope": ["the rope", "lina"]}
const HANG := ["keys", "hat", "horn", "rope"]
## Where things can stand: x to the right, y up, z towards you
const STAND := [Vector3(-0.62, 0.80, -0.75), Vector3(0.0, 0.80, -0.85), Vector3(0.62, 0.80, -0.75), Vector3(-2.35, 1.52, -2.66), Vector3(-1.75, 1.52, -2.66), Vector3(-1.15, 1.52, -2.66), Vector3(1.15, 1.52, -2.66), Vector3(1.75, 1.52, -2.66), Vector3(2.35, 1.52, -2.66),
	Vector3(-2.2, 0.0, -1.7), Vector3(-1.75, 0.0, -0.4), Vector3(2.2, 0.0, -1.7), Vector3(1.75, 0.0, -0.4)]
const HOOKS := [Vector3(-2.84, 1.86, -1.75), Vector3(-2.84, 1.86, -0.85), Vector3(2.84, 1.86, -1.75), Vector3(2.84, 1.86, -0.85)]
const ROUNDS := [0, 3, 4, 5]
const MANY := [0, 6, 9, 12]
const SECS := [0.0, 14.0, 16.0, 16.0]
const WHO := [["It was the jackdaw!", "To kawka!"], ["The cat walked through here...", "Tędy przeszedł kot..."], ["Mice! They work at night.", "Myszy! One pracują nocą."], ["The wind came in at the window.", "Wiatr wpadł przez okno."], ["Nobody knows who that was. Hm!", "Nikt nie wie, kto to był. Hm!"]]
var phase := "look"                    # look, dark, find, told, top
var clock := 0.0
var round_ := 0
var lives := 4
var right := 0
var things_ := {}                      # id -> {"spot": Vector3, "node": Node3D, "col": how it's coloured}
var answer: Array = []                 # the spots that are right now
var change: Array = ["", "", ""]       # kind, id, the other id
var where := Vector2.ZERO              # the light, on the screen
var yaw := 0.0
var pitch := -0.16
var _o := Transform3D()
var _t := 0.0
var _lamp := SpotLight3D.new()
var _own := OmniLight3D.new()
var _told := ["", ""]
var _env: Environment
var _sun_mask := 0
var _was_mood := -1.0
var _ring := Vector3.INF
var _good := false
var _rng := RandomNumberGenerator.new()
var _roof := 0.0


func home() -> Node3D:
	return town.walls


func begin() -> void:
	_rng.randomize()
	var g: float = town.height(8.8, 310.1)
	_o = Transform3D(Basis(Vector3(0.979, 0, 0.203), Vector3.UP, Vector3(-0.203, 0, 0.979)), Vector3(8.8, g + 6.4, 310.1))
	_roof = g + 18.4
	var st: Vector2 = town.life.People.LIST["baltazar"]["at"] + Vector2(-0.4, -1.7)
	leave = Vector3(st.x, town.floor_at(st.x, st.y), st.y)
	leave_way = PI
	where = size * 0.5
	_was_mood = town.life.mood
	_sun_mask = town.sun.light_cull_mask
	if level == 0:
		_go_up()
		return
	town.life.mood = 1300.0                                                      # night, for as long as it lasts
	town.life.paint_sky()
	town.sun.light_cull_mask &= ~2
	_env = town._env.environment.duplicate()
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.42, 0.50, 0.80)
	_env.ambient_light_energy = 0.16
	_env.fog_enabled = false
	cam.environment = _env
	cam.keep_aspect = Camera3D.KEEP_WIDTH                                       # (both walls in the picture on every screen)
	cam.fov = 98.0
	cam.near = 0.06
	cam.global_transform = _o * Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 1.72, 2.55))
	_room()
	cam.add_child(_lamp)
	_lamp.position = Vector3(0.28, -0.16, 0.0)
	_lamp.light_color = Color(1.0, 0.80, 0.50)
	_lamp.light_energy = 7.5
	_lamp.spot_range = 11.0
	_lamp.spot_angle = [0, 27.0, 23.0, 17.0][level]
	_lamp.spot_angle_attenuation = 0.7
	_lamp.shadow_enabled = true
	put(_own)
	_own.global_position = _o * Vector3(0, 1.5, 1.6)
	_own.light_color = Color(1.0, 0.70, 0.42)
	_own.light_energy = 0.30
	_own.omni_range = 6.5
	_fill()
	_paint2(self.lido)
	Sfx.read(Words.two("Look at everything well. When I come back, something will be different!", "Dobrze się wszystkiemu przyjrzyj. Kiedy wrócę, coś będzie inaczej!"))


## Everything of the room only gets the light in the room
func _paint2(_n: Node) -> void:
	for n: Node in things:
		if is_instance_valid(n) and n is Node3D and n != cam:
			for m: Node in [n] + n.find_children("*", "VisualInstance3D", true, false):
				if m is MeshInstance3D:
					m.layers = 2


func _exit_tree() -> void:
	if is_instance_valid(town) and town.is_inside_tree():
		town.life.mood = _was_mood
		town.life.paint_sky()
		town.sun.light_cull_mask = _sun_mask
	super()


# ------------------------------------------------------------------ the room
func _room() -> void:
	var n := Node3D.new()
	put(n)
	n.global_transform = _o
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(1, 0, 0, 1))
	var wall := func(a: Vector3, b: Vector3, y0: float, y1: float, out: Vector3) -> void:
		var l := Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
		var s := a.x + a.z
		Walls._quad(st, [Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z)], out, [Vector2(s, y0), Vector2(s + l, y0), Vector2(s + l, y1), Vector2(s, y1)])
	const H := HALF
	wall.call(Vector3(-H, 0, -H), Vector3(-H, 0, H), 0.0, ROOM, Vector3.RIGHT)
	wall.call(Vector3(H, 0, -H), Vector3(H, 0, H), 0.0, ROOM, Vector3.LEFT)
	wall.call(Vector3(-H, 0, H), Vector3(H, 0, H), 0.0, ROOM, Vector3.FORWARD)
	wall.call(Vector3(-H, 0, -H), Vector3(-0.5, 0, -H), 0.0, ROOM, Vector3.BACK)          # the back wall, with a window onto the town
	wall.call(Vector3(0.5, 0, -H), Vector3(H, 0, -H), 0.0, ROOM, Vector3.BACK)
	wall.call(Vector3(-0.5, 0, -H), Vector3(0.5, 0, -H), 0.0, 1.05, Vector3.BACK)
	wall.call(Vector3(-0.5, 0, -H), Vector3(0.5, 0, -H), 2.45, ROOM, Vector3.BACK)
	for e: float in [-1.0, 1.0]:                                                # how thick it is
		wall.call(Vector3(e * 0.5, 0, -H - 0.8), Vector3(e * 0.5, 0, -H), 1.05, 2.45, Vector3(-e, 0, 0))
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Walls.brick()
	n.add_child(mi)
	var k := Kit.new()
	var wood := Color(0.36, 0.25, 0.16)
	for i in 20:                                                                # the floor, and beams overhead
		k.box(Vector3(-H + 0.145 + i * 0.29, -0.06, 0), Vector3(0.28, 0.06, H * 2.0), wood.lightened(0.05 * float(i % 3)), Kit.WOOD, 0.006)
	k.box(Vector3(0, -0.12, 0), Vector3(H * 2.0, 0.05, H * 2.0), Color(0.03, 0.025, 0.02), Kit.WOOD, 0.01)
	k.box(Vector3(0, 0.6, -H - 0.86), Vector3(1.6, 2.4, 0.04), Color(0.030, 0.045, 0.12), Kit.GLOW, 0.01)          # the night outside, a moon and stars
	k.ball(Vector3(0.24, 2.12, -H - 0.83), Vector3(0.10, 0.10, 0.008), Color(0.95, 0.92, 0.74), Kit.GLOW, 20)
	for i in 14:
		k.ball(Vector3(-0.46 + fposmod(i * 0.377, 0.92), 1.15 + fposmod(i * 0.531, 1.2), -H - 0.835), Vector3.ONE * (0.006 + 0.004 * float(i % 3)), Color(0.90, 0.92, 1.0), Kit.GLOW, 6)
	k.box(Vector3(0, ROOM, 0), Vector3(H * 2.0, 0.05, H * 2.0), wood.darkened(0.25), Kit.WOOD, 0.01)
	for i in 5:
		k.box(Vector3(0, ROOM - 0.20, -H + 0.5 + i * 1.2), Vector3(H * 2.0, 0.20, 0.20), wood.darkened(0.1), Kit.WOOD, 0.02)
	k.box(Vector3(0, 1.0, -H - 0.35), Vector3(1.02, 0.06, 0.95), wood.lightened(0.1), Kit.WOOD, 0.01)          # the sill, and the bars that are left from the prison
	for i in 3:
		k.tube([Vector3(-0.25 + i * 0.25, 1.05, -H - 0.55), Vector3(-0.25 + i * 0.25, 2.45, -H - 0.55)], 0.016, Color(0.12, 0.12, 0.13), Kit.METAL, 8)
	k.box(Vector3(0, 0.72, -0.8), Vector3(1.8, 0.07, 0.85), wood.lightened(0.16), Kit.WOOD, 0.015)          # table
	for x: float in [-0.78, 0.78]:
		for z: float in [-1.1, -0.5]:
			k.box(Vector3(x, 0, z), Vector3(0.09, 0.72, 0.09), wood.lightened(0.08), Kit.WOOD, 0.012)
	for e: float in [-1.0, 1.0]:                                                # two shelves
		k.box(Vector3(e * 1.75, 1.46, -H + 0.19), Vector3(1.75, 0.05, 0.38), wood.lightened(0.14), Kit.WOOD, 0.008)
		for x: float in [1.05, 2.45]:
			k.box(Vector3(e * x, 1.24, -H + 0.10), Vector3(0.05, 0.22, 0.20), wood, Kit.WOOD, 0.008)
	for q: Vector3 in HOOKS:
		var s := signf(-q.x)
		k.box(q + Vector3(-s * 0.03, 0.0, 0), Vector3(0.03, 0.10, 0.26), wood.lightened(0.1), Kit.WOOD, 0.008)
		k.tube([q + Vector3(0, 0.05, 0), q + Vector3(s * 0.09, 0.03, 0), q + Vector3(s * 0.11, 0.09, 0)], 0.011, Color(0.16, 0.16, 0.17), Kit.METAL, 8)
	k.box(Vector3(2.3, 0, 0.9), Vector3(0.8, 0.5, 1.3), wood.lightened(0.05), Kit.WOOD, 0.02)          # a chest, a stool
	k.box(Vector3(2.3, 0.5, 0.9), Vector3(0.84, 0.10, 1.34), wood.lightened(0.12), Kit.WOOD, 0.03)
	k.put(n)


static func model(id: String, col := 0) -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	var tint := func(c: Color) -> Color: return c if col == 0 else Color.from_hsv(fposmod(c.h + 0.42, 1.0), maxf(c.s, 0.6), maxf(c.v, 0.5))
	match id:
		"jug":
			k.turn(Vector3.ZERO, [[0.075, 0.0], [0.115, 0.06], [0.120, 0.14], [0.075, 0.22], [0.070, 0.27], [0.085, 0.30], [0.075, 0.30], [0.055, 0.24], [0.0001, 0.20]], tint.call(Color(0.24, 0.42, 0.66)), Kit.GLAZE, 26)
			k.tube([Vector3(0.10, 0.17, 0), Vector3(0.175, 0.20, 0), Vector3(0.165, 0.27, 0), Vector3(0.075, 0.28, 0)], 0.014, tint.call(Color(0.24, 0.42, 0.66)), Kit.GLAZE, 9)
		"candle":
			k.turn(Vector3.ZERO, [[0.10, 0.0], [0.11, 0.015], [0.035, 0.025], [0.035, 0.05], [0.0001, 0.05]], Color(0.70, 0.56, 0.26), Kit.METAL, 22)
			k.turn(Vector3(0, 0.05, 0), [[0.026, 0.0], [0.026, 0.19], [0.018, 0.20], [0.0001, 0.195]], tint.call(Color(0.93, 0.89, 0.76)) if col == 0 else Color(0.80, 0.14, 0.14), Kit.SOFT, 16)
			k.tube([Vector3(0, 0.24, 0), Vector3(0.004, 0.27, 0)], 0.003, Color(0.08, 0.07, 0.06), Kit.CLOTH, 5)
		"book":
			k.box(Vector3.ZERO, Vector3(0.30, 0.025, 0.22), tint.call(Color(0.48, 0.12, 0.10)), Kit.CLOTH, 0.006)
			k.box(Vector3(0.006, 0.025, 0), Vector3(0.27, 0.055, 0.20), Color(0.86, 0.80, 0.66), Kit.PAINT, 0.004)
			k.box(Vector3(0, 0.080, 0), Vector3(0.30, 0.02, 0.22), tint.call(Color(0.48, 0.12, 0.10)), Kit.CLOTH, 0.006)
			k.box(Vector3(0, 0.098, 0), Vector3(0.09, 0.006, 0.09), Color(0.84, 0.68, 0.30), Kit.METAL, 0.003)
		"bread":
			k.ball(Vector3(0, 0.075, 0), Vector3(0.165, 0.085, 0.115), Color(0.62, 0.38, 0.17) if col == 0 else Color(0.22, 0.13, 0.08), Kit.BAKED, 24, 0.03)
			for i in 3:
				k.tube([Vector3(-0.07 + i * 0.07, 0.150, -0.05), Vector3(-0.05 + i * 0.07, 0.155, 0.05)], 0.010, Color(0.88, 0.74, 0.48), Kit.BAKED, 7)
		"apple":
			k.ball(Vector3(0, 0.065, 0), Vector3(0.070, 0.066, 0.070), Color(0.78, 0.13, 0.11) if col == 0 else Color(0.42, 0.66, 0.16), Kit.GLAZE, 22)
			k.tube([Vector3(0, 0.125, 0), Vector3(0.012, 0.165, 0)], 0.005, Color(0.30, 0.20, 0.11), Kit.WOOD, 6)
			k.ball(Vector3(0.035, 0.155, 0), Vector3(0.030, 0.006, 0.016), Color(0.24, 0.48, 0.16), Kit.SOFT, 8)
		"cat":                                                                    # asleep, rolled up
			var c: Color = Color(0.72, 0.42, 0.18) if col == 0 else Color(0.16, 0.16, 0.18)
			k.ball(Vector3(0, 0.085, 0), Vector3(0.185, 0.095, 0.145), c, Kit.SOFT, 24, 0.03)
			k.ball(Vector3(0.115, 0.10, 0.085), Vector3(0.072, 0.062, 0.066), c.lightened(0.06), Kit.SOFT, 18)
			for e: float in [-0.036, 0.036]:
				k.turn(Vector3(0.115 + e, 0.145, 0.080), [[0.026, 0.0], [0.0001, 0.045]], c.darkened(0.1), Kit.SOFT, 8)
			k.tube([Vector3(-0.17, 0.05, 0.03), Vector3(-0.15, 0.04, 0.14), Vector3(-0.02, 0.04, 0.17), Vector3(0.09, 0.04, 0.165)], 0.026, c.darkened(0.08), Kit.SOFT, 10)
		"boot":
			var c: Color = tint.call(Color(0.30, 0.18, 0.10))
			k.limb([Vector3(-0.05, 0.05, 0), Vector3(-0.05, 0.20, 0), Vector3(-0.055, 0.38, 0)], [0.062, 0.056, 0.075], c, Kit.GLAZE, 16)
			k.ball(Vector3(0.045, 0.048, 0), Vector3(0.135, 0.050, 0.060), c, Kit.GLAZE, 18)
			k.box(Vector3(-0.07, 0, 0), Vector3(0.10, 0.03, 0.10), c.darkened(0.5), Kit.WOOD, 0.006)
		"bell":
			k.turn(Vector3.ZERO, [[0.115, 0.0], [0.105, 0.015], [0.075, 0.07], [0.062, 0.13], [0.035, 0.165], [0.0001, 0.17]], Color(0.84, 0.64, 0.24) if col == 0 else Color(0.62, 0.65, 0.68), Kit.METAL, 26)
			k.turn(Vector3(0, 0.165, 0), [[0.014, 0.0], [0.016, 0.09], [0.022, 0.12], [0.0001, 0.135]], Color(0.36, 0.22, 0.12), Kit.WOOD, 12)
		"cheese":
			k.turn(Vector3.ZERO, [[0.145, 0.0], [0.155, 0.02], [0.155, 0.085], [0.145, 0.10], [0.0001, 0.10]], Color(0.94, 0.74, 0.26) if col == 0 else Color(0.74, 0.14, 0.12), Kit.SOFT, 28)
			for i in 6:
				k.ball(Vector3(cos(i * 1.9) * 0.09, 0.099, sin(i * 1.9) * 0.09), Vector3(0.020, 0.004, 0.016), Color(0.70, 0.50, 0.14), Kit.SOFT, 9)
		"basket":
			for i in 6:
				k.tube(range(17).map(func(j: int) -> Vector3: return Vector3(cos(TAU * j / 16.0) * (0.12 + i * 0.007), 0.015 + i * 0.026, sin(TAU * j / 16.0) * (0.12 + i * 0.007))), 0.014, Color(0.66, 0.46, 0.24).darkened(0.12 * float(i % 2)), Kit.WOOD, 7)
			k.tube(range(9).map(func(j: int) -> Vector3: return Vector3(cos(PI * j / 8.0) * 0.155, 0.15 + sin(PI * j / 8.0) * 0.15, 0)), 0.011, Color(0.56, 0.38, 0.20), Kit.WOOD, 8)
			for i in 5:
				k.ball(Vector3(cos(i * 2.4) * 0.06, 0.12, sin(i * 2.4) * 0.06), Vector3(0.045, 0.055, 0.045), Color(0.93, 0.87, 0.76) if col == 0 else Color(0.42, 0.18, 0.46), Kit.GLAZE, 14)
		"glass":
			for y: float in [0.0, 0.25]:
				k.turn(Vector3(0, y, 0), [[0.085, 0.0], [0.085, 0.02], [0.0001, 0.02]], Color(0.42, 0.26, 0.14), Kit.WOOD, 20)
			for i in 3:
				k.tube([Vector3(cos(i * TAU / 3.0) * 0.072, 0.02, sin(i * TAU / 3.0) * 0.072), Vector3(cos(i * TAU / 3.0) * 0.072, 0.25, sin(i * TAU / 3.0) * 0.072)], 0.007, Color(0.42, 0.26, 0.14), Kit.WOOD, 7)
			k.turn(Vector3(0, 0.02, 0), [[0.050, 0.0], [0.055, 0.04], [0.010, 0.115], [0.055, 0.19], [0.050, 0.23]], Color(0.94, 0.78, 0.40) if col == 0 else Color(0.36, 0.62, 0.86), Kit.GLAZE, 20)
		"horse":
			var c: Color = tint.call(Color(0.78, 0.24, 0.16))
			k.limb([Vector3(-0.09, 0.17, 0), Vector3(0.06, 0.17, 0)], [0.048, 0.050], c, Kit.PAINT, 14)
			k.limb([Vector3(0.06, 0.18, 0), Vector3(0.115, 0.27, 0), Vector3(0.175, 0.255, 0)], [0.040, 0.034, 0.020], c, Kit.PAINT, 12)
			for q: Vector2 in [Vector2(-0.09, -0.03), Vector2(-0.09, 0.03), Vector2(0.06, -0.03), Vector2(0.06, 0.03)]:
				k.tube([Vector3(q.x, 0.15, q.y), Vector3(q.x, 0.035, q.y)], 0.014, c, Kit.PAINT, 8)
			for z: float in [-0.055, 0.055]:                                       # on rockers
				k.tube([Vector3(-0.16, 0.055, z), Vector3(-0.08, 0.018, z), Vector3(0.05, 0.018, z), Vector3(0.15, 0.055, z)], 0.011, Color(0.86, 0.70, 0.32), Kit.PAINT, 8)
			k.tube([Vector3(-0.13, 0.19, 0), Vector3(-0.18, 0.15, 0), Vector3(-0.17, 0.09, 0)], 0.013, Color(0.94, 0.90, 0.80), Kit.CLOTH, 8)
		"bucket":
			k.turn(Vector3.ZERO, [[0.115, 0.0], [0.150, 0.27], [0.142, 0.27], [0.110, 0.02], [0.0001, 0.02]], Color(0.52, 0.36, 0.20) if col == 0 else Color(0.22, 0.44, 0.62), Kit.WOOD, 24)
			for y: float in [0.05, 0.20]:
				k.turn(Vector3(0, y, 0), [[0.123 + y * 0.13, 0.0], [0.127 + y * 0.13, 0.012], [0.124 + y * 0.13, 0.026]], Color(0.20, 0.20, 0.22), Kit.METAL, 24)
			k.tube(range(9).map(func(j: int) -> Vector3: return Vector3(cos(PI * j / 8.0) * 0.148, 0.26 + sin(PI * j / 8.0) * 0.12, 0)), 0.008, Color(0.20, 0.20, 0.22), Kit.METAL, 7)
		"drum":
			k.turn(Vector3.ZERO, [[0.125, 0.0], [0.130, 0.01], [0.130, 0.15], [0.125, 0.16], [0.0001, 0.158, Color(0.90, 0.85, 0.74)]], tint.call(Color(0.80, 0.14, 0.14)), Kit.PAINT, 26)
			for i in 10:
				k.tube([Vector3(cos(TAU * i / 10.0) * 0.133, 0.015, sin(TAU * i / 10.0) * 0.133), Vector3(cos(TAU * (i + 0.5) / 10.0) * 0.133, 0.145, sin(TAU * (i + 0.5) / 10.0) * 0.133)], 0.005, Color(0.95, 0.92, 0.84), Kit.CLOTH, 5)
			for e: float in [-0.05, 0.05]:
				k.tube([Vector3(e - 0.05, 0.168, 0.05), Vector3(e + 0.10, 0.172, -0.04)], 0.008, Color(0.62, 0.44, 0.24), Kit.WOOD, 7)
		"pumpkin":
			for i in 8:
				k.ball(Vector3(cos(TAU * i / 8.0) * 0.065, 0.095, sin(TAU * i / 8.0) * 0.065), Vector3(0.075, 0.095, 0.075), Color(0.90, 0.46, 0.10) if col == 0 else Color(0.32, 0.50, 0.24), Kit.GLAZE, 14)
			k.tube([Vector3(0, 0.17, 0), Vector3(0.01, 0.22, 0), Vector3(0.05, 0.24, 0)], 0.015, Color(0.36, 0.42, 0.18), Kit.WOOD, 8)
		"keys":                                                                    # (from here on: hanging from a hook, down from 0)
			k.tube(range(15).map(func(j: int) -> Vector3: return Vector3(cos(TAU * j / 14.0) * 0.075, -0.075 + sin(TAU * j / 14.0) * 0.075, 0)), 0.008, Color(0.30, 0.30, 0.32), Kit.METAL, 7)
			for i in 3:
				var a := -0.45 + i * 0.45
				var d := Vector3(sin(a), -cos(a), 0)
				var o := Vector3(0, -0.075, 0) + d * 0.075
				k.tube([o, o + d * 0.20], 0.010, Color(0.62, 0.48, 0.24) if col == 0 else Color(0.72, 0.74, 0.77), Kit.METAL, 8)
				k.box(o + d * 0.185 + Vector3(0.022, -0.012, 0), Vector3(0.045, 0.034, 0.010), Color(0.62, 0.48, 0.24) if col == 0 else Color(0.72, 0.74, 0.77), Kit.METAL, 0.002)
		"hat":
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.13, 0.0))
			k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.205, 0.0], [0.205, 0.012], [0.105, 0.018], [0.098, 0.12], [0.070, 0.145], [0.0001, 0.145]], tint.call(Color(0.20, 0.30, 0.20)), Kit.CLOTH, 28)
			k.turn(Vector3(0, 0.02, 0), [[0.107, 0.0], [0.107, 0.028], [0.1, 0.03]], Color(0.74, 0.58, 0.24), Kit.CLOTH, 26)
			k.at_ = Transform3D()
		"horn":
			k.limb([Vector3(0.13, -0.08, 0), Vector3(0.10, -0.20, 0), Vector3(0.0, -0.27, 0), Vector3(-0.12, -0.24, 0), Vector3(-0.17, -0.13, 0)], [0.012, 0.022, 0.034, 0.046, 0.060], Color(0.84, 0.76, 0.60) if col == 0 else Color(0.18, 0.15, 0.13), Kit.GLAZE, 14)
			k.tube([Vector3(0.12, -0.10, 0), Vector3(0.0, 0.0, 0), Vector3(-0.15, -0.16, 0)], 0.008, Color(0.60, 0.14, 0.14), Kit.CLOTH, 7)
		"rope":
			for i in 5:
				k.tube(range(17).map(func(j: int) -> Vector3: return Vector3(cos(TAU * j / 16.0) * (0.11 + 0.008 * float(i % 3)), -0.17 + sin(TAU * j / 16.0) * 0.17, (i - 2) * 0.018)), 0.013, (Color(0.74, 0.60, 0.38) if col == 0 else Color(0.70, 0.18, 0.16)).darkened(0.08 * float(i % 2)), Kit.CLOTH, 7)
	k.put(n)
	return n


## So many things, each somewhere
func _fill() -> void:
	for id: String in things_:
		things_[id]["node"].queue_free()
	things_.clear()
	var ids: Array = _mix(NAMES.keys().filter(func(k: String) -> bool: return not k in HANG))
	var hang: Array = _mix(HANG.duplicate())
	var spots: Array = _mix(STAND.duplicate())
	var hooks: Array = _mix(HOOKS.duplicate())
	var h: int = [0, 1, 2, 3][level]
	for i in MANY[level]:
		if i < h:
			_stand(hang[i], hooks[i])
		else:
			_stand(ids[i], spots[i])


func _mix(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := _rng.randi() % (i + 1)
		var x: Variant = a[i]
		a[i] = a[j]
		a[j] = x
	return a


func _stand(id: String, spot: Vector3, col := 0) -> void:
	if things_.has(id):
		things_[id]["node"].queue_free()
	var n := model(id, col)
	put(n)
	n.global_transform = _o * Transform3D(Basis.from_scale(Vector3.ONE * (1.3 if spot in HOOKS else 1.5)) * Basis(Vector3.UP, (signf(-spot.x) * PI * 0.5) if spot in HOOKS else 0.35 * sin(spot.x * 7.0 + spot.z * 3.0)), spot + (Vector3(signf(-spot.x) * 0.10, 0.04, 0) if spot in HOOKS else Vector3.ZERO))
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		m.layers = 2
	things_[id] = {"spot": spot, "node": n, "col": col}


func _free(of: Array) -> Array:
	var used: Array = things_.values().map(func(q: Dictionary) -> Vector3: return q["spot"])
	return _mix(of.filter(func(p: Vector3) -> bool: return not p in used))


## Something changes while nobody's looking
func _alter() -> void:
	var kinds: Array = [["gone", "moved", "new"], ["gone", "moved", "new", "colour"], ["moved", "colour", "swap", "gone", "new", "colour"]][level - 1]
	var kind: String = kinds[(round_ + _rng.randi() % 2) % kinds.size()]
	if kind == change[0]:                                                       # (never the same twice running)
		kind = kinds[(kinds.find(kind) + 1) % kinds.size()]
	var ids: Array = _mix(things_.keys())
	var id: String = ids[0]
	var spot: Vector3 = things_[id]["spot"]
	change = [kind, id, ""]
	match kind:
		"gone":
			things_[id]["node"].queue_free()
			things_.erase(id)
			answer = [spot]
		"moved":
			var to: Array = _free(HOOKS if id in HANG else STAND).filter(func(p: Vector3) -> bool: return p.distance_to(spot) > 0.9)
			_stand(id, to[0] if not to.is_empty() else _free(HOOKS if id in HANG else STAND)[0])
			answer = [spot, things_[id]["spot"]]
		"new":
			var more: Array = _mix(NAMES.keys().filter(func(k: String) -> bool: return not things_.has(k) and not k in HANG))
			id = more[0]
			change[1] = id
			_stand(id, _free(STAND)[0])
			answer = [things_[id]["spot"]]
		"colour":
			_stand(id, spot, 1 - int(things_[id]["col"]))
			answer = [spot]
		"swap":
			var other := ""
			for k: String in ids.slice(1):
				if (k in HANG) == (id in HANG) and (things_[k]["spot"] as Vector3).distance_to(spot) > 0.7:
					other = k
			if other == "":
				_stand(id, spot, 1 - int(things_[id]["col"]))
				change[0] = "colour"
				answer = [spot]
			else:
				var b: Vector3 = things_[other]["spot"]
				_stand(other, spot, things_[other]["col"])
				_stand(id, b, things_[id]["col"])
				change[2] = other
				answer = [spot, b]


func _line() -> Array:
	var a: Array = NAMES[change[1]]
	match str(change[0]):
		"gone": return ["Right! Gone: %s." % a[0], "Dobrze! Zniknęło: %s." % a[1]]
		"moved": return ["Right! It's somewhere else now: %s." % a[0], "Dobrze! W innym miejscu jest teraz: %s." % a[1]]
		"new": return ["Right! It wasn't here before: %s." % a[0], "Dobrze! Przedtem tego nie było: %s." % a[1]]
		"colour": return ["Right! Another colour: %s." % a[0], "Dobrze! Inny kolor: %s." % a[1]]
	return ["Right! They've changed places: %s and %s." % [a[0], NAMES[change[2]][0]], "Dobrze! Zamieniły się miejscami: %s i %s." % [a[1], NAMES[change[2]][1]]]


# ------------------------------------------------------------------ playing it
func next() -> void:
	if phase == "look" and clock > 0.6:
		phase = "dark"
		clock = 0.0
		Sfx.near("step_wood")
	elif phase == "told" and clock > 0.6:
		round_ += 1
		if round_ >= ROUNDS[level]:
			_go_up()
			return
		phase = "look"
		clock = 0.0
		_ring = Vector3.INF


func on_screen(p: Vector3) -> Vector2:
	return cam.unproject_position(_o * (p + Vector3(0, 0.17 if not p in HOOKS else -0.13, 0)))


func pick(at_: Vector2) -> void:
	if phase != "find" or clock < 0.3:
		return
	var best := Vector3.INF
	for p: Vector3 in STAND + HOOKS:
		if best == Vector3.INF or on_screen(p).distance_to(at_) < on_screen(best).distance_to(at_):
			best = p
	if on_screen(best).distance_to(at_) > size.y * 0.13:
		return
	_ring = best
	if best in answer:
		right += 1
		_good = true
		_told = [_line(), WHO[_rng.randi() % WHO.size()]]
		phase = "told"
		clock = 0.0
		Sfx.near("glint")
		return
	lives -= 1
	clock = 0.31
	Sfx.near("hit", -10.0)
	if lives <= 0:
		_good = false
		_ring = answer[-1]
		finish(["The candle's burnt down!", "Świeca się wypaliła!"], ["It was here. A watchman's eyes need practice: everybody's do. Look again in peace, one shelf after the other.", "To było tutaj. Oczy strażnika muszą się wprawić, jak każde. Popatrz jeszcze raz na spokojnie, półka po półce."], false, "baltazar", 0)
		return
	say("Not that. Look again!", "To nie to. Popatrz jeszcze raz!", 1.8)


func _go_up() -> void:
	phase = "top"
	clock = 0.0
	if level > 0:
		Sfx.near("step_wood")
		cam.environment = null
	for n in things.duplicate():                                                   # (the room's done with)
		if not is_instance_valid(n):
			things.erase(n)
		elif n != cam:
			things.erase(n)
			n.queue_free()
	_lamp.visible = false
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.fov = 68.0
	cam.near = 0.2
	yaw = 0.35
	if level > 0:
		get_tree().create_timer(1.0, false).timeout.connect(func() -> void:
			if is_inside_tree():
				Sfx.near("horn", -2.0))
		Sfx.read(Words.two("People, put out your fires! All's quiet in the town.", "Ludzie, gaście ogień! W mieście spokój."))


func look(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clampf(pitch - dy, -0.9, 0.35)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	clock += dt
	queue_redraw()
	if phase == "top":
		var v := Vector2(held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT), held(KEY_W, KEY_S, KEY_UP, KEY_DOWN))
		look(v.x * dt * 0.9, v.y * dt * 0.6)
		if level > 0 and v == Vector2.ZERO:
			yaw -= dt * 0.10
		var b := Basis(Vector3.UP, yaw)
		cam.global_transform = Transform3D(b * Basis(Vector3.RIGHT, pitch), Vector3(8.8, _roof, 310.1) - b.z * 5.2)
		if level > 0 and clock > 7.0 and not over:
			finish(["All's well!", "Wszystko w porządku!"], ["What the watchmen up here feared most was fire. Racibórz burnt down in 1426, in 1574 and in 1637. Whoever saw smoke first blew the horn and saved a whole street. Good eyes!", "Strażnicy na wieżach najbardziej bali się ognia. Racibórz płonął w 1426, 1574 i 1637 roku. Kto pierwszy zobaczył dym i zadął w róg, ten ratował całą ulicę. Dobre oczy!"], true, "baltazar", [0, 6, 9, 12][level])
		return
	if over:
		return
	var v := Vector2(held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT), held(KEY_W, KEY_S, KEY_UP, KEY_DOWN))
	where = (where + v * dt * size.y * 0.75).clamp(Vector2.ZERO, size)
	_lamp.look_at(cam.project_position(where, 4.0))
	_lamp.light_energy = (7.5 + 0.5 * sin(_t * 9.0) + 0.4 * sin(_t * 23.0)) * (0.0 if phase == "dark" else 1.0)
	_own.light_energy = 0.0 if phase == "dark" else 0.30
	if phase == "look" and clock > SECS[level]:
		next()
	elif phase == "dark":
		if clock > 1.0 and clock - dt <= 1.0:
			_alter()
			Sfx.near("step_wood")
		if clock > 2.0:
			phase = "find"
			clock = 0.0
	elif phase == "told" and clock > 5.0:
		next()


func _input(e: InputEvent) -> void:
	if over:
		return
	if e is InputEventMouseMotion:
		if phase == "top":
			if e.button_mask & MOUSE_BUTTON_MASK_LEFT:
				look(-e.relative.x * 0.003, -e.relative.y * 0.003)
		else:
			where = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if phase == "find":
			pick(e.position)
		elif phase == "told":
			next()
	elif pressed(e, [KEY_SPACE, KEY_F, KEY_ENTER]):
		get_viewport().set_input_as_handled()
		if phase == "top":
			if level == 0:
				hud.close()
		elif phase == "find":
			pick(where)
		else:
			next()


func _draw() -> void:
	if over:
		return
	if phase == "top":
		if level == 0:
			big(Words.two("Racibórz from above", "Racibórz z góry"), 74, 38)
			keys_line([[["A", "D", "W", "S"], Words.two("look round", "rozejrzyj się")], [["Space"], Words.two("down again", "na dół")]])
		elif clock > 0.6:
			big(Words.two("\"People, put out your fires!  All's quiet in the town.\"", "„Ludzie, gaście ogień!  W mieście spokój.”"), 90, 38, UI.GOLD)
		return
	if phase == "dark":
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, clampf(minf(clock * 4.0, (2.0 - clock) * 4.0), 0.0, 1.0)))
		big(Words.two("Down to try the door, and up again...", "Na dół sprawdzić drzwi i z powrotem na górę..."), size.y * 0.5, 38)
		return
	big({"look": Words.two("Remember where everything is!", "Zapamiętaj, co gdzie jest!"), "find": Words.two("What's different? Click it!", "Co się zmieniło? Kliknij!"), "told": Words.pick(_told[0]) if _told[0] is Array else ""}[phase], 70, 38, UI.GOLD if phase == "told" else Color.WHITE)
	if phase == "told":
		big(Words.pick(_told[1]), 118, 28)
	if phase == "look":                                                              # a candle that burns down
		var k := clampf(1.0 - clock / float(SECS[level]), 0.0, 1.0)
		draw_style_box(UI.style(UI.PAPER, 5), Rect2(size.x - 74, 60 + 130.0 * (1.0 - k), 26, 130.0 * k + 4.0))
		draw_circle(Vector2(size.x - 61, 48 + 130.0 * (1.0 - k)), 9.0 + 1.5 * sin(_t * 14.0), UI.GOLD)
	for i in 4:                                                                      # the lanterns you've left
		draw_circle(Vector2(52 + i * 38, 54), 14.0, UI.GOLD if i < lives else Color(1, 1, 1, 0.25))
		draw_arc(Vector2(52 + i * 38, 54), 15.0, 0, TAU, 24, UI.INK, 3.0, true)
	big("%d / %d" % [mini(round_ + 1, ROUNDS[level]), ROUNDS[level]], size.y - 96, 30)
	if _ring != Vector3.INF and (phase == "told" or phase == "find" and clock < 1.4):
		draw_arc(on_screen(_ring), size.y * 0.075, 0, TAU, 40, UI.GREEN if phase == "told" else UI.RED, 6.0, true)
	draw_arc(where, 22.0, 0, TAU, 24, Color(1, 0.9, 0.6, 0.8), 3.0, true)
	keys_line([[["Space"], Words.two("I'm ready", "Już wiem")]] if phase == "look" else ([[["left"], Words.two("that's it", "to jest to")]] if phase == "find" else [[["Space"], Words.two("go on", "dalej")]]))
	_draw_say(get_process_delta_time())
