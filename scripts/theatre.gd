extends Node3D
## Pan Gustaw's puppets in the old open-air theatre by the Oder (/root/Town/Theatre; asked: legends and creative games for children): the legend of how Racibórz got its name.
## The legend is real and old (Musäus wrote it down in the 1780s: the mountain spirit counts turnips while Emma runs away to Prince Ratibor); the theatre has been out of use for years, and Pan Gustaw is made up.
## The show and the counting are turnips_game.gd: level 0 is the story alone. life.told["turnips"]: you've seen it.

const Kit := preload("res://scripts/kit.gd")
const Folk := preload("res://scripts/folk.gd")
const STAGE := Vector2(-32.6, -355.8)
const FACE := Vector2(0.966, -0.259)               # which way it looks: to the rows
const ROWS := Vector2(-27.7, -357.1)               # what the rows go round
var town: Node3D
var _dolls: Array = []
var watchers: Array = []
var _t := 0.0


func build() -> void:
	if town.map != "centre":
		return
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(STAGE.x, town.height(STAGE.x + 0.5, STAGE.y) + 0.28, STAGE.y)
	n.rotation.y = atan2(FACE.x, FACE.y)
	var k := Kit.new()
	var red := Color(0.72, 0.12, 0.14)
	var gold := Color(0.93, 0.72, 0.22)
	var navy := Color(0.10, 0.16, 0.36)
	for x: float in [-0.95, 0.95]:
		for z: float in [-0.42, 0.42]:
			k.box(Vector3(x, 0, z), Vector3(0.07, 2.35, 0.07), Color(0.50, 0.33, 0.18), Kit.WOOD, 0.01)
	for i in 14:                                                         # striped cloth below, in folds
		var x := -0.91 + i * 0.14
		k.box(Vector3(x, 0.02, 0.43 + 0.012 * float(i % 2)), Vector3(0.14, 1.13, 0.03), red if i % 2 == 0 else Color(0.94, 0.90, 0.80), Kit.CLOTH, 0.012)
	for e: float in [-0.95, 0.95]:
		k.box(Vector3(e, 0.02, 0), Vector3(0.03, 2.28, 0.84), navy, Kit.CLOTH, 0.01)
	k.box(Vector3(0, 0.02, -0.43), Vector3(1.9, 2.28, 0.03), navy, Kit.CLOTH, 0.01)
	k.box(Vector3(0, 1.13, 0.40), Vector3(2.04, 0.06, 0.24), Color(0.56, 0.38, 0.20), Kit.WOOD, 0.012)          # the shelf they play on
	k.box(Vector3(0, 1.18, -0.36), Vector3(1.84, 0.95, 0.02), Color(0.50, 0.68, 0.84), Kit.PAINT, 0.004)          # sky, mountains, and a castle far away
	for q: Array in [[-0.55, 0.55, 0.50, Color(0.40, 0.48, 0.60)], [0.10, 0.46, 0.62, Color(0.34, 0.44, 0.52)], [0.62, 0.30, 0.44, Color(0.36, 0.54, 0.36)]]:
		k.at_ = Transform3D(Basis(), Vector3(q[0], 1.18, -0.345))
		k.turn(Vector3.ZERO, [[q[2], 0.0], [q[2] * 0.42, q[1] * 0.6], [0.0001, q[1]]], q[3], Kit.PAINT, 14, Vector2(1.0, 0.03))
		k.at_ = Transform3D()
	for e: float in [-1.0, 1.0]:                                          # curtains, drawn aside
		for i in 4:
			k.box(Vector3(e * (0.90 - i * 0.065), 1.19, 0.34 - 0.02 * float(i % 2)), Vector3(0.065, 0.92, 0.04), red.darkened(0.12 * float(i % 2)), Kit.CLOTH, 0.018)
		k.tube([Vector3(e * 0.64, 1.62, 0.37), Vector3(e * 0.94, 1.58, 0.38)], 0.018, gold, Kit.CLOTH, 8)
	for i in 9:                                                          # a frill along the top
		k.ball(Vector3(-0.84 + i * 0.21, 2.10, 0.40), Vector3(0.115, 0.10, 0.03), red if i % 2 == 0 else gold, Kit.CLOTH, 14)
	k.box(Vector3(0, 2.12, 0.42), Vector3(2.10, 0.34, 0.06), navy, Kit.PAINT, 0.02)
	k.box(Vector3(0, 2.44, 0.42), Vector3(2.20, 0.05, 0.09), gold, Kit.PAINT, 0.012)
	k.box(Vector3(0, 2.40, 0), Vector3(2.10, 0.04, 1.0), navy, Kit.CLOTH, 0.01)
	for i in 5:                                                          # a star on top
		var a := TAU * i / 5.0
		k.tube([Vector3(0, 2.66, 0.42), Vector3(sin(a) * 0.17, 2.66 + cos(a) * 0.17, 0.42)], [0.050, 0.004], gold, Kit.GLAZE, 6)
	k.put(n)
	var l := Label3D.new()
	l.text = "TEATRZYK „LICZYRZEPA”"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = 0.0024
	l.outline_size = 0
	l.modulate = Color(0.98, 0.86, 0.46)
	l.position = Vector3(0, 2.285, 0.455)
	l.visibility_range_end = 45.0
	n.add_child(l)
	_dolls = [_spirit(n, Vector3(-0.38, 1.17, 0.10)), _emma(n, Vector3(0.40, 1.17, 0.12))]
	k = Kit.new()
	for i in 4:                                                          # and what he's counting
		turnip(k, Vector3(-0.13 + 0.12 * i, 1.19, 0.36), 0.045)
	k.put(n)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(2.1, 2.4, 1.0)
	c.shape = x
	c.position.y = 1.2
	b.add_child(c)
	n.add_child(b)
	for i in 2:                                                          # two who never miss a show
		var f := Folk.new()
		f.setup("today_w" if i == 0 else "today", [6, 7][i])
		f.hold("")
		town.Playground.small(f)
		watchers.append(f)
		add_child(f)
		var d := (FACE as Vector2).rotated(-0.30 + 0.26 * i)
		var p := ROWS + d * 4.45
		f.position = Vector3(p.x, town.height(p.x, p.y) + 0.42, p.y)
		f.rotation.y = atan2(d.x, d.y)
		f.seated = true
		f.position.y += 0.06 - f._leg[0].position.y * 0.72
		f.state = "talk"


static func turnip(k: Kit, p: Vector3, r: float) -> void:
	k.turn(p, [[0.0001, 0.0], [r * 0.35, r * 0.25], [r * 0.95, r * 0.9, Color(0.95, 0.93, 0.88)], [r, r * 1.2, Color(0.80, 0.52, 0.68)], [r * 0.7, r * 1.75, Color(0.62, 0.26, 0.50)], [r * 0.12, r * 1.95, Color(0.50, 0.55, 0.28)]], Color(0.95, 0.93, 0.88), Kit.GLAZE, 16)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		k.tube([p + Vector3(0, r * 1.9, 0), p + Vector3(cos(a) * r * 0.5, r * 2.7, sin(a) * r * 0.5), p + Vector3(cos(a) * r * 1.1, r * 3.1, sin(a) * r * 1.1)], [r * 0.10, r * 0.24, r * 0.05], Color(0.30, 0.54, 0.22), Kit.SOFT, 7)


## Glove puppets: a head, a wide frock, two mittens
func _doll(on: Node3D, p: Vector3, skin: Color, frock: Color) -> Array:
	var n := Node3D.new()
	on.add_child(n)
	n.position = p
	var k := Kit.new()
	k.turn(Vector3.ZERO, [[0.13, 0.0], [0.105, 0.12], [0.06, 0.24], [0.0001, 0.26]], frock, Kit.CLOTH, 20, Vector2(1.0, 0.8))
	k.ball(Vector3(0, 0.34, 0), Vector3(0.080, 0.095, 0.080), skin, Kit.SOFT, 20)
	k.ball(Vector3(0, 0.335, 0.085), Vector3(0.018, 0.016, 0.022), skin.darkened(0.10), Kit.SOFT, 10)
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.030, 0.360, 0.073), Vector3.ONE * 0.010, Color(0.08, 0.07, 0.07), Kit.GLAZE, 8)
		k.tube([Vector3(e * 0.06, 0.21, 0.01), Vector3(e * 0.14, 0.20, 0.07)], [0.035, 0.028], frock, Kit.CLOTH, 10)
		k.ball(Vector3(e * 0.155, 0.20, 0.08), Vector3.ONE * 0.028, skin, Kit.SOFT, 10)
	return [n, k]


func _spirit(on: Node3D, p: Vector3) -> Node3D:
	var q := _doll(on, p, Color(0.80, 0.62, 0.48), Color(0.30, 0.42, 0.26))
	var k: Kit = q[1]
	var grey := Color(0.86, 0.86, 0.84)
	k.turn(Vector3(0, 0.10, 0.062), [[0.0001, 0.0], [0.035, 0.09], [0.068, 0.20], [0.050, 0.235], [0.0001, 0.24]], grey, Kit.CLOTH, 16, Vector2(1.0, 0.55))          # his beard
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.032, 0.388, 0.076), Vector3(0.024, 0.009, 0.010), grey, Kit.CLOTH, 8)
	k.turn(Vector3(0, 0.385, 0), [[0.135, 0.0], [0.130, 0.012], [0.070, 0.018], [0.040, 0.13], [0.0001, 0.20]], Color(0.36, 0.24, 0.14), Kit.CLOTH, 20)
	k.tube([Vector3(0.17, -0.02, 0.09), Vector3(0.165, 0.42, 0.08)], 0.011, Color(0.42, 0.28, 0.15), Kit.WOOD, 8)
	k.put(q[0])
	return q[0]


func _emma(on: Node3D, p: Vector3) -> Node3D:
	var q := _doll(on, p, Color(0.94, 0.76, 0.64), Color(0.78, 0.30, 0.44))
	var k: Kit = q[1]
	var hair := Color(0.88, 0.66, 0.26)
	k.ball(Vector3(0, 0.365, -0.022), Vector3(0.092, 0.098, 0.082), hair, Kit.CLOTH, 18)
	for e: float in [-1.0, 1.0]:
		k.tube([Vector3(e * 0.078, 0.35, 0.0), Vector3(e * 0.095, 0.26, 0.05), Vector3(e * 0.085, 0.16, 0.08)], [0.026, 0.022, 0.012], hair, Kit.CLOTH, 9)
	for i in 7:
		var a := TAU * i / 7.0
		k.turn(Vector3(cos(a) * 0.055, 0.440, sin(a) * 0.050 - 0.01), [[0.018, 0.0], [0.0001, 0.055]], Color(0.95, 0.76, 0.24), Kit.METAL, 6)
	k.put(q[0])
	return q[0]


func offer(_p: Vector3) -> Array:
	return []


func use(_what: String) -> void:
	pass


func talk(_who: String) -> void:
	var life: Node = town.life
	if not life.told.has("turnips"):                                     # (the story comes first)
		play(0)
		return
	var h: CanvasLayer = town.hud
	var s := int(life.stars.get("gustaw", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	h.ask(["Pan Gustaw's puppets", "Teatrzyk pana Gustawa"], ["Liczyrzepa's counting again! You be Emma's helper: count quicker than he does, and she'll reach Racibórz. Which field?", "Liczyrzepa znowu liczy! Pomóż Emmie: policz szybciej niż on, a dojedzie do Raciborza. Które pole?"], [
		[mark.call(1) + "Straight rows", mark.call(1) + "Równe rzędy", h.how.bind("turnips", play.bind(1))], [mark.call(2) + "Rows with molehills", mark.call(2) + "Rzędy z kretowiskami", h.how.bind("turnips", play.bind(2))],
		[mark.call(3) + "Two fields at once", mark.call(3) + "Dwa pola naraz", h.how.bind("turnips", play.bind(3))], ["Tell me the story once more", "Opowiedz mi to jeszcze raz", play.bind(0)]])


func play(level: int) -> void:
	var g: Control = preload("res://scripts/turnips_game.gd").new()
	g.level = level
	town.hud.play(g, true)


func _process(dt: float) -> void:
	if _dolls.is_empty() or town.walker == null or town.walker.global_position.distance_squared_to(_dolls[0].global_position) > 3600.0:
		return
	_t += dt
	for i in 2:                                                          # he counts, she listens
		var d: Node3D = _dolls[i]
		d.position.y = 1.17 + 0.03 * absf(sin(_t * (3.1 if i == 0 else 1.4) + i))
		d.rotation = Vector3(0.10 * sin(_t * 2.3 + i * 2.0), (0.35 if i == 0 else -0.45) + 0.25 * sin(_t * 0.9 + i), 0.08 * sin(_t * 1.7 + i))
