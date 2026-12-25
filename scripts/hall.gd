extends Node3D
## A house of our own you can go into (museum.gd, geo.gd): what they share. The node stands on its floor, x along the front, the door in the front (+z is outside). A house sets ROOM, DOOR, HIGH, EX in its build().
##   holds(p), floor_in(x, z), doorway(y) for ways.gd; offer/use for life.gd; an exhibit is a game with three levels (it pays through solved()), or something to read about ("look_...").

const Kit := preload("res://scripts/kit.gd")
const Lido := preload("res://scripts/lido.gd")
const Words := preload("res://scripts/data/words.gd")
var town: Node3D
var blocks: Array = []
var F := 0.0
var room := Rect2()                     # inside, x and z in its own directions
var high := 4.0
var door := Vector2()                   # where you go in: x, z of the doorway
var before := 3.0                       # how far outside it, and inside it, the trail begins
var games := {}                         # id -> [Vector2, file, en, pl]
var looks := {}                         # id -> [Vector2, title [en, pl], text [en, pl]]
var kind := ""                          # "museum": what use() and the stars are called by
var who := ""                           # whose stars
var marks := [2, 4, 6]                  # so many levels for one, two, three stars
var solid: Array = []
var _lamps: Array = []


func _local(p: Vector3) -> Vector3:
	return transform.affine_inverse() * p


func holds(p: Vector3) -> bool:
	var q := _local(p)
	return room.has_point(Vector2(q.x, q.z)) and q.y > -1.0 and q.y < high


func floor_in(x: float, z: float) -> float:
	var q := _local(Vector3(x, F, z))
	return F if room.grow(0.25).has_point(Vector2(q.x, q.z)) or absf(q.x - door.x) < 1.1 and absf(q.z - door.y) < 0.7 else _step(q)


func _step(_q: Vector3) -> float:                 # what's in front of the door
	return -999.0


func at(x: float, y: float, z: float) -> Vector3:
	return transform * Vector3(x, y, z)


func doorway(y: float) -> Array:
	var o := at(door.x, 0, door.y + before)
	var i := at(door.x, 0, door.y - 1.6)
	return [Vector3(o.x, y, o.z), Vector3(i.x, y, i.z)]


func inner(from: Vector3, to: Vector3) -> Array:
	return [from, to]


func wall(k: Kit, foot: Vector3, size: Vector3, col: Color, what := Kit.PAINT) -> void:
	k.box(foot, size, col, what, 0.01)
	solid.append([foot + Vector3.UP * size.y * 0.5, size])


func block(mid: Vector3, size: Vector3) -> void:
	solid.append([mid, size])


func close_up() -> void:                          # everything solid at once
	var b := StaticBody3D.new()
	for q: Array in solid:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		if q.size() > 2:
			c.basis = q[2]
		b.add_child(c)
	add_child(b)


func text(s: String, p: Vector3, turn: float, px: float, col := Color.WHITE, on: Node3D = null) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = p
	l.rotation.y = turn
	l.double_sided = false
	l.visibility_range_end = 40.0
	(on if on else self).add_child(l)
	return l


func lamp(p: Vector3, energy := 1.5, far := 9.0, col := Color(1.0, 0.92, 0.80)) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = far
	l.omni_attenuation = 0.8
	l.position = p
	add_child(l)
	_lamps.append(l)


func pane(p: Vector3, size: Vector3, col := Color(0.70, 0.84, 0.90, 0.16)) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	var m := Lido._shine(col, 0.04)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b.material = m
	mi.mesh = b
	mi.position = p
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 60.0
	add_child(mi)


## A name on a small stand
func sign_(k: Kit, s: String, p: Vector3, turn: float) -> void:
	k.tube([p, p + Vector3.UP * 0.95], 0.025, Color(0.30, 0.31, 0.34), Kit.METAL, 9)
	k.at_ = Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -0.6), p + Vector3.UP * 1.0)
	k.box(Vector3.ZERO, Vector3(0.62, 0.36, 0.025), Color(0.95, 0.93, 0.86), Kit.PAINT, 0.008)
	k.at_ = Transform3D()
	var l := text(s, p + Vector3.UP * 1.165 + Vector3(sin(turn), 0, cos(turn)) * -0.075, turn, 0.00125, Color(0.20, 0.12, 0.08))
	l.rotation = Vector3(-0.6, turn, 0)
	l.position = p + Vector3.UP * 1.0 + (Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, -0.6)) * Vector3(0, 0.18, 0.018)


func near_you() -> bool:
	if town.walker == null:
		return false
	var d: Vector3 = town.walker.global_position - position
	var yes := Vector2(d.x, d.z).length() < 60.0
	for l: OmniLight3D in _lamps:
		l.visible = yes
	return yes


# ------------------------------------------------------------------ what you do here
func offer(p: Vector3) -> Array:
	if not holds(p):
		return []
	var q := _local(p)
	var best := 2.7
	var out: Array = []
	for id: String in games:
		var d: float = Vector2(q.x, q.z).distance_to(games[id][0])
		if d < best:
			best = d
			out = ["%s:%s" % [kind, id], "Try it: %s" % (games[id][2] as String).to_lower(), "Wypróbuj: %s" % (games[id][3] as String).to_lower()]
	for id: String in looks:
		var d: float = Vector2(q.x, q.z).distance_to(looks[id][0])
		if d < best:
			best = d
			out = ["%s:%s" % [kind, id], "Look at: %s" % (looks[id][1][0] as String).to_lower(), "Obejrzyj: %s" % looks[id][1][1]]
	return out


func done(id: String) -> int:
	var d: Variant = town.life.told.get(kind, {})
	return clampi(int(d.get(id, 0)), 0, 3) if d is Dictionary else 0


func all_done() -> int:
	return games.keys().reduce(func(a: int, k: String) -> int: return a + done(k), 0)


func use(id: String) -> void:
	if looks.has(id):
		town.hud.card(looks[id][1], looks[id][2], "")
		return
	if not games.has(id):
		return
	var s := done(id)
	var ways: Array = []
	for i in range(1, 4):
		ways.append([("★  " if s >= i else "☆  ") + ["Easy", "Harder", "For experts"][i - 1], ("★  " if s >= i else "☆  ") + ["Łatwe", "Trudniejsze", "Dla mistrzów"][i - 1], town.hud.how.bind(id, play.bind(id, i))])
	town.hud.ask([games[id][2], games[id][3]], ["Which one would you like to try?", "Od czego zaczniesz?"], ways)


func play(id: String, level: int) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % games[id][1]).new()
	g.level = level
	town.hud.play(g, true)


## A level's been solved: what it pays (called by puzzle.gd)
func solved(id: String, level: int) -> int:
	var life: Node = town.life
	var d: Dictionary = life.told.get(kind, {}) if life.told.get(kind) is Dictionary else {}
	d[id] = maxi(int(d.get(id, 0)), level)
	life.told[kind] = d
	var n := all_done()
	return life.won(who, marks.filter(func(m: int) -> bool: return n >= m).size(), 4 + 2 * level)
