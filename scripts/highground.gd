extends Node3D
## Places you climb with F, to look at the town from above: a gallery hung under the belfry of the Assumption, and a timber lookout in the castle's yard. /root/Town/High.
## The netting that keeps you from falling is on a layer of its own.

const Brick := preload("res://scripts/brickwork.gd")
const Words := preload("res://scripts/data/words.gd")
## at: the middle of the wall it hangs on (or of the lookout's back edge); along: that wall; up: how high its floor is over the ground; foot: where you press F
const LOOKOUTS := [
	{"name": "the church tower", "at": Vector2(38.2, 87.05), "along": Vector2(0.992, 0.127), "up": 31.0, "wide": 5.6, "deep": 2.5, "foot": Vector2(28.9, 90.0), "door": Vector2(31.2, 90.3), "legs": false},
	{"name": "the lookout", "at": Vector2(83.4, -394.0), "along": Vector2(0.0, 1.0), "up": 9.6, "wide": 3.8, "deep": 3.6, "foot": Vector2(81.6, -392.8), "legs": true},
]
const WOOD := Color(0.40, 0.29, 0.19)
const RAIL := 16                                          # the layer of the netting: only walkers bump into it, bullets don't
var town: Node3D
var _dark: ColorRect


func _along(q: Dictionary) -> Vector2:
	return (q["along"] as Vector2).normalized()


## Out from the wall
func _out(q: Dictionary) -> Vector2:
	var a := _along(q)
	return Vector2(a.y, -a.x)


func floor_of(q: Dictionary) -> float:
	return town.height(q["foot"].x, q["foot"].y) + float(q["up"])


func deck(i: int) -> Vector3:
	var q: Dictionary = LOOKOUTS[i]
	var p: Vector2 = q["at"] + _out(q) * float(q["deep"]) * 0.5
	return Vector3(p.x, floor_of(q), p.y)


func build() -> void:
	for i in LOOKOUTS.size():
		_lookout(i)


func _lookout(i: int) -> void:
	var q: Dictionary = LOOKOUTS[i]
	var b := Brick.new()
	b.town = town
	add_child(b)
	b.frame(q["at"], _along(q), _out(q))
	b.begin()
	var y := floor_of(q)
	var w := float(q["wide"]) * 0.5
	var d := float(q["deep"])
	var n := int(float(q["wide"]) / 0.28)
	for k in n:                                              # planks
		var s0 := -w + 2.0 * w * k / n
		b.slab("paint", s0, s0 + 2.0 * w / n - 0.012, 0.0, d, y - 0.09, y, WOOD.lightened(0.05 * float(absi(hash([i, k])) % 4)))
	for s: float in [-w + 0.1, 0.0, w - 0.1]:
		b.slab("paint", s - 0.08, s + 0.08, -0.1, d, y - 0.30, y - 0.09, WOOD.darkened(0.2))
	if q["legs"]:
		var g: float = town.height(q["at"].x, q["at"].y) - 0.4
		for s: float in [-w + 0.14, w - 0.14]:
			for e: float in [0.14, d - 0.14]:
				b.slab("paint", s - 0.11, s + 0.11, e - 0.11, e + 0.11, g, y + 2.5, WOOD.darkened(0.1))
		for k in 3:
			var y0 := g + 0.6 + k * 3.0
			for e: float in [0.14, d - 0.14]:
				b.bar("soft", b.p3(-w + 0.14, e, y0), b.p3(w - 0.14, e, y0 + 2.8), 0.06, WOOD)
				b.bar("soft", b.p3(w - 0.14, e, y0), b.p3(-w + 0.14, e, y0 + 2.8), 0.06, WOOD)
			for s: float in [-w + 0.14, w - 0.14]:
				b.bar("soft", b.p3(s, 0.14, y0), b.p3(s, d - 0.14, y0 + 2.8), 0.06, WOOD)
		for s: float in [-1.0, 1.0]:                          # a roof of boards
			b.slab("soft", minf(0.0, s * (w + 0.35)), maxf(0.0, s * (w + 0.35)), -0.3, d + 0.35, y + 2.5, y + 2.58, WOOD.darkened(0.25))
		_ladder(b, w - 0.75, -0.12, g, y + 1.0)
	else:
		for s: float in [-w + 0.2, 0.0, w - 0.2]:            # struts down to the wall
			b.bar("soft", b.p3(s, d - 0.15, y - 0.2), b.p3(s, 0.0, y - 2.3), 0.09, WOOD.darkened(0.1))
		_ladder(b, -w + 0.5, 0.16, y - 14.0, y)
		b.bar("soft", b.p3(-w + 0.2, 0.0, y + 2.9), b.p3(-w + 0.2, 1.6, y + 2.3), 0.05, WOOD)          # and a lantern on an arm
	for s: float in [-w + 0.06, w - 0.06]:                   # railings
		for h: float in [0.55, 1.05]:
			b.bar("soft", b.p3(s, 0.05, y + h), b.p3(s, d - 0.06, y + h), 0.035, WOOD)
	for h: float in [0.55, 1.05]:
		b.bar("soft", b.p3(-w + 0.06, d - 0.06, y + h), b.p3(w - 0.06, d - 0.06, y + h), 0.035, WOOD)
	for k in int(w * 2.0 / 0.9) + 1:
		var s := lerpf(-w + 0.06, w - 0.06, float(k) / (int(w * 2.0 / 0.9)))
		b.bar("soft", b.p3(s, d - 0.06, y), b.p3(s, d - 0.06, y + 1.08), 0.04, WOOD)
	b.commit()
	# what keeps you from falling
	var body := StaticBody3D.new()
	body.collision_layer = RAIL
	body.collision_mask = 0
	var c := b.p3(0.0, d * 0.5, y + 1.6)
	var turn := Basis(Vector3(_along(q).x, 0, _along(q).y), Vector3.UP, Vector3(_out(q).x, 0, _out(q).y))
	for f: Array in [[Vector3(0, 0, d * 0.5 + 0.1), Vector3(2.0 * w + 0.6, 3.4, 0.3)], [Vector3(w + 0.1, 0, 0), Vector3(0.3, 3.4, d + 0.6)], [Vector3(-w - 0.1, 0, 0), Vector3(0.3, 3.4, d + 0.6)],
			[Vector3(0, 0, -d * 0.5 - 0.1), Vector3(2.0 * w + 0.6, 3.4, 0.3)]]:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = f[1]
		cs.shape = bx
		cs.transform = Transform3D(turn, c + turn * (f[0] as Vector3))
		body.add_child(cs)
	add_child(body)
	_sign(q)


func _ladder(b: Node3D, s: float, d: float, y0: float, y1: float) -> void:
	for t: float in [-0.24, 0.24]:
		b.bar("soft", b.p3(s + t, d, y0), b.p3(s + t, d, y1), 0.035, WOOD.lightened(0.1))
	for k in int((y1 - y0) / 0.34):
		b.bar("soft", b.p3(s - 0.24, d, y0 + 0.2 + k * 0.34), b.p3(s + 0.24, d, y0 + 0.2 + k * 0.34), 0.022, WOOD.lightened(0.15))


## A board at the foot, so that you know: WIEŻA, and an arrow up
func _sign(q: Dictionary) -> void:
	var p: Vector2 = q["foot"]
	var to: Vector2 = q.get("door", q["at"])
	var way := (to - p).normalized()
	var at := p + way * (minf(p.distance_to(to) - 0.35, 1.7) if q.has("door") else 1.35)
	var l := Label3D.new()
	l.text = "WIEŻA  ↑"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = 0.0042
	l.outline_size = 10
	l.modulate = Color(0.98, 0.93, 0.80)
	l.outline_modulate = Color(0.10, 0.07, 0.05)
	l.double_sided = false
	add_child(l)
	l.position = Vector3(at.x, town.height(p.x, p.y) + 2.05, at.y)
	l.rotation.y = atan2(-way.x, -way.y)
	var m := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(1.55, 0.46, 0.05)
	bx.material = town._paintbox(WOOD.darkened(0.25), 0.8)
	m.mesh = bx
	m.position = Vector3(0, 0, -0.04)
	l.add_child(m)
	if not q.has("door"):                                    # (nailed to a post)
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.1, 2.4, 0.1)
		pm.material = bx.material
		post.mesh = pm
		post.position = Vector3(0, -1.0, -0.10)
		l.add_child(post)


# ------------------------------------------------------------------ up and down
func _which_deck(p: Vector3) -> int:
	for i in LOOKOUTS.size():
		var c := deck(i)
		if absf(p.y - c.y) < 2.5 and Vector2(p.x - c.x, p.z - c.z).length() < float(LOOKOUTS[i]["wide"]) * 0.5 + 1.0:
			return i
	return -1


## Up on one of them?
func up(p: Vector3) -> bool:
	return _which_deck(p) >= 0


## What F would do here, or nothing
func offer() -> String:
	var w: CharacterBody3D = town.walker
	if w.ride != "" or w.flying or w.lying:
		return ""
	var p := w.global_position
	if up(p):
		return "F   Climb down"
	for q: Dictionary in LOOKOUTS:
		if Vector2(p.x, p.z).distance_to(q["foot"]) < 2.6 and p.y < town.height(p.x, p.z) + 2.0:
			return "F   Climb up to %s" % q["name"]
	return ""


func use() -> void:
	var w: CharacterBody3D = town.walker
	var i := _which_deck(w.global_position)
	w.collision_mask |= RAIL
	_blink()
	Sfx.near("step_wood")
	if i >= 0:
		var f: Vector2 = LOOKOUTS[i]["foot"]
		w.place(Vector3(f.x, town.floor_at(f.x, f.y) + 0.15, f.y), w.rotation.y)
		return
	for k in LOOKOUTS.size():
		if Vector2(w.global_position.x, w.global_position.z).distance_to(LOOKOUTS[k]["foot"]) < 3.0:
			var o := _out(LOOKOUTS[k])
			w.place(deck(k) + Vector3.UP * 0.12, atan2(-o.x, -o.y))
			return


## A moment of dark while you climb
func _blink() -> void:
	if _dark == null:
		var l := CanvasLayer.new()
		l.layer = 5
		add_child(l)
		_dark = ColorRect.new()
		_dark.color = Color(0, 0, 0, 1)
		_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.add_child(_dark)
	_dark.modulate.a = 1.0
	_dark.create_tween().tween_property(_dark, "modulate:a", 0.0, 0.7)


