extends "res://scripts/pool_game.gd"
## The slides (asked): 1 the green one with four lanes, 2 the Duo Racer, both against Nela; 3 the Boomerang, on a ring: how high up the wall do you swing? 4 Kamikaze, just for fun.
## You go down as you really would: the steeper, the faster, and rubbing along the side slows you. Wait for the green light, push off at once, and keep in the middle with A and D.

const IDS := ["", "green", "blue", "red", "yellow", "tube"]
const RUB := {"green": [0.55, 0.012], "blue": [0.28, 0.0085], "red": [0.22, 0.0045], "yellow": [0.40, 0.010], "tube": [0.34, 0.011]}
const MARK := 8.6                       # the Boomerang: the white line, so high over the bottom
var id := "green"
var phase := "light"
var clock := 0.0
var green_at := 2.0
var me := {}
var her := {}
var hers: Node3D
var mine: Node3D
var other: Node3D
var length := 0.0
var early := false
var top := 0.0
var fastest := 0.0
var lean := NAN                         # a test's own hands
var _shown := 0.0


func begin() -> void:
	id = IDS[clampi(level, 1, 5)]
	length = lido.curve(id).get_baked_length()
	green_at = randf_range(1.6, 3.2)
	me = {"s": 0.6, "v": 0.0, "x": 0.0, "vx": 0.0, "t": 0.0, "done": false}
	her = me.duplicate()
	var lanes: Dictionary = {"green": [-0.42, 0.42, 1.27], "blue": [-0.55, 0.55], "red": [0.0], "yellow": [0.0], "tube": [0.0]}
	me["lane"] = lanes[id][0]
	her["lane"] = lanes[id][-1] if id == "blue" else (lanes[id][1] if id == "green" else 0.0)
	mine = Node3D.new()
	put(mine)
	var k := Kit.new()
	var body := Folk.new()                                         # your own arms and legs, and on the Boomerang the ring you sit in
	body.setup("today", 41)
	body.hold("")
	Summer.wear(body, Color(0.80, 0.60, 0.48), Color(0.10, 0.30, 0.56), false, "bare")
	mine.add_child(body)
	Summer.sit_down(body)
	body._head.visible = false
	for n: Node3D in [body._torso, body._arm[0], body._arm[1]]:       # (you don't see your own neck)
		n.visible = false
	if id == "red":
		for i in 10:
			var pts: Array = []
			for j in 4:
				var a := TAU * (i + j / 3.0) / 10.0
				pts.append(Vector3(cos(a) * 0.50, 0.12, sin(a) * 0.50 - 0.05))
			k.tube(pts, 0.17, Color(0.98, 0.80, 0.12) if i % 2 == 0 else Color(0.16, 0.42, 0.80), Kit.GLAZE, 14)
		k.put(mine)
	if id in ["green", "blue"]:
		hers = friend("today_w", 27, Color(0.92, 0.36, 0.50), true, "suit")
	if id == "green":
		other = friend("today", 34, Color(0.24, 0.60, 0.40), true, "bare")
	if id == "red":                                                # the mark on the wall
		var s := length
		while s > length * 0.7 and lido.along(id, s).origin.y > 4.3 + MARK:
			s -= 0.1
		var t: Transform3D = lido.along(id, s)
		k = Kit.new()
		k.box(Vector3(0, 0.01, 0), Vector3(2.5, 0.02, 0.16), Color(1, 1, 1), Kit.PAINT, 0.005)
		var m := MeshInstance3D.new()
		m.mesh = k.mesh()
		put(m)
		m.global_transform = t
	leave = Vector3(-62.4, lido.Y, -686.0) if id != "red" else Vector3(-64.0, lido.Y, -703.4)
	leave_way = -PI * 0.5 if id != "red" else 0.0
	if id == "tube":
		leave = town.aqua.at(2.5, 0.0, -11.4)
		leave_way = PI * 0.5
	_place(0.0)


static func _bend(l: Node3D, which: String, s: float) -> float:
	var a: Vector3 = l.along(which, s - 0.8).basis.z
	var b: Vector3 = l.along(which, s + 0.8).basis.z
	return Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z)) / 1.6


## One step down: who, how they lean (-1 to 1), what else holds them back
func _step(q: Dictionary, hand: float, more: float, dt: float) -> void:
	if q["done"]:
		return
	q["t"] += dt
	var a: Vector3 = lido.along(id, q["s"] - 0.4).origin
	var b: Vector3 = lido.along(id, q["s"] + 0.4).origin
	var up := (b.y - a.y) / maxf(0.1, a.distance_to(b))
	var v: float = q["v"]
	var drift := 1.3 * sin(q["t"] * 2.1 + q["lane"] * 5.0) + _bend(lido, id, q["s"]) * v * absf(v) * 0.42
	q["vx"] += (hand * 8.5 + drift - q["x"] * 1.2 - q["vx"] * 3.0) * dt
	q["x"] = clampf(q["x"] + q["vx"] * dt, -1.0, 1.0)
	if absf(q["x"]) >= 1.0:
		q["vx"] = 0.0
	var hold: float = RUB[id][0] + RUB[id][1] * v * v + more + (1.5 if absf(q["x"]) > 0.72 else 0.0)
	if id != "red" and a.y < 4.6 and up > -0.09:                    # the water at the bottom stops you
		hold += 3.4
	if id == "red" and q["s"] > length * 0.55 and v < -0.5:          # (you've been up the wall: now it lets you come to rest)
		q["back"] = true
	if q.get("back", false):
		hold += 1.5
	v += -9.8 * up * dt
	v = move_toward(v, 0.0, hold * dt)
	q["v"] = v
	q["s"] = clampf(q["s"] + v * dt, 0.3, length - 0.4)
	if id != "red":
		q["done"] = q["s"] > length - 1.2 or (q["s"] > length * 0.75 and v < 0.5 and up > -0.09)
	elif q["s"] > length * 0.55:
		top = maxf(top, lido.along(id, q["s"]).origin.y - 4.3)
		q["done"] = absf(v) < 0.25 and lido.along(id, q["s"]).origin.y < 4.75


func _best(q: Dictionary) -> float:                                # how somebody who's good at it leans
	return clampf(-(q["x"] * 4.0 + q["vx"] * 1.2), -1.0, 1.0)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if over:
		return
	clock += dt
	if phase == "light":
		if clock >= green_at:
			phase = "ride"
			clock = 0.0
			Sfx.near("bikebell", -6.0)
			say("Go!", "Start!", 0.8)
	if phase == "ride":
		if clock > 0.42 and her["v"] == 0.0:
			her["v"] = 1.9
		if me["v"] == 0.0 and clock > 1.8:                          # (whoever sleeps is pushed gently)
			_go()
		var hand := lean if not is_nan(lean) else held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT)
		for i in 3:
			if me["v"] != 0.0:
				_step(me, hand, 0.0, dt / 3.0)
			else:
				me["t"] += dt / 3.0
			if hers and her["v"] != 0.0:
				_step(her, _best(her), 0.95 if level == 1 else 0.24, dt / 3.0)
			elif hers:
				her["t"] += dt / 3.0
		fastest = maxf(fastest, absf(me["v"]))
		if me["done"]:
			_end()
			return
	_place(dt)
	queue_redraw()


func _go() -> void:
	me["v"] = 2.2 if clock < 0.6 else 1.9
	Sfx.near("splash", -6.0)


func _place(dt: float) -> void:
	var t: Transform3D = lido.along(id, me["s"])
	var wide: float = {"green": 0.26, "blue": 0.34, "red": 0.75, "yellow": 0.22, "tube": 0.26}[id]
	var tilt: float = -me["x"] * 0.22
	mine.global_transform = t * Transform3D(Basis(Vector3.BACK, tilt), Vector3(me["lane"] + me["x"] * wide, 0.02 + 0.10 * absf(me["x"]), 0))
	var look := mine.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.80, 0.20))
	_shown += absf(me["v"]) * dt
	look.origin += look.basis.y * 0.012 * sin(_shown * 5.0)
	cam.global_transform = look if dt == 0.0 else cam.global_transform.interpolate_with(look, minf(1.0, dt * 22.0))
	cam.fov = 70.0 + minf(14.0, absf(me["v"]) * 1.1)
	if hers:
		hers.global_transform = lido.along(id, her["s"]) * Transform3D(Basis(), Vector3(her["lane"] + her["x"] * wide, 0.02, 0))
	if other:
		other.global_transform = lido.along(id, maxf(0.6, minf(me["s"], her["s"]) - 1.6)) * Transform3D(Basis(), Vector3(1.27, 0.02, 0))


func _end() -> void:
	lido.splash(mine.global_position, 1.5)
	var secs := "%.1f" % me["t"]
	var kmh := int(fastest * 3.6)
	match level:
		1, 2:
			var win: bool = not her["done"] or me["t"] <= her["t"]
			finish(["You won!", "Wygrana!"] if win else ["Nela was quicker", "Nela była szybsza"], ["%s seconds, and %d km an hour at the fastest." % [secs, kmh], "%s sekundy, a najszybciej %d km na godzinę." % [secs.replace(".", ","), kmh]] if win else ["Push off as soon as it's green, and keep away from the sides.", "Odepchnij się od razu, gdy zapali się zielone, i nie ocieraj się o boki."], win, "nela", [6, 8][level - 1])
		3:
			var win := top >= MARK
			finish(["Over the mark!", "Ponad kreskę!"] if win else ["Nearly!", "Prawie!"], ["%.1f metres up the wall. The deeper you fall, the higher you swing." % top, "Wysokość: %s m. Z im wyższego miejsca zjeżdżasz, tym wyżej się wzbijesz." % ("%.1f" % top).replace(".", ",")] if win else ["%.1f metres; the line's at %.1f. In the bends, lean so that you don't touch the side." % [top, MARK], "Wysokość: %s m, a kreska jest na %s m. Na zakrętach balansuj tak, żeby nie ocierać się o bok." % [("%.1f" % top).replace(".", ","), ("%.1f" % MARK).replace(".", ",")]], win, "nela", 10)
		5:
			finish(["Splash!", "Chlup!"], ["Once round the hall and into the water, in %s seconds." % secs, "Dookoła hali i do wody. Czas: %s s." % secs], true, "", 0)
		_:
			finish(["Whoosh!", "Ale jazda!"], ["Kamikaze: %d km an hour!" % kmh, "Kamikaze: %d km na godzinę!" % kmh], true, "", 0)


func _input(e: InputEvent) -> void:
	if over:
		return
	if pressed(e, [KEY_SPACE, KEY_W, KEY_UP, KEY_F, KEY_ENTER]) or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled()
		if phase == "light":
			early = true
			say("Wait for the green light!", "Czekaj na zielone światło!")
			green_at = maxf(green_at, clock + 1.0)
		elif me["v"] == 0.0:
			_go()


func _draw() -> void:
	if over:
		return
	var o := Vector2(size.x - 90, 150)                              # the traffic light
	if phase == "light" or clock < 2.0:
		draw_style_box(UI.style(Color(0.10, 0.11, 0.13), 22, 0.0, Color(0.6, 0.6, 0.62), 4), Rect2(o - Vector2(46, 90), Vector2(92, 180)))
		draw_circle(o - Vector2(0, 42), 34, Color(1.0, 0.18, 0.12) if phase == "light" else Color(0.28, 0.08, 0.07))
		draw_circle(o + Vector2(0, 42), 34, Color(0.20, 1.0, 0.36) if phase == "ride" else Color(0.06, 0.24, 0.10))
	if phase == "light":
		big(Words.two("Red: wait!", "Czerwone: czekaj!"), size.y * 0.22, 44)
	elif me["v"] == 0.0:
		big(Words.two("Green! Push off: Space", "Zielone! Odepchnij się: spacja"), size.y * 0.22, 44, Color("5fe08a"))
	else:
		big("%d km/h" % int(absf(me["v"]) * 3.6), 74, 44)
		if id == "red" and top > 0.0:
			big("%s m" % ("%.1f" % top).replace(".", "," if Words.lang() == "pl" else "."), 130, 44, UI.GOLD if top >= MARK else Color.WHITE)
		var c := Vector2(size.x * 0.5, size.y - 104)                  # how near the side you are
		draw_style_box(UI.style(Color(UI.INK, 0.7), 14, 0.0), Rect2(c - Vector2(170, 14), Vector2(340, 28)))
		for s: float in [-1.0, 1.0]:
			draw_rect(Rect2(c + Vector2(s * 146 - 22, -10), Vector2(44, 20)), Color(0.9, 0.25, 0.2, 0.8))
		draw_circle(c + Vector2(me["x"] * 152.0, 0), 15, UI.GOLD)
	if hers and phase == "ride" and me["v"] != 0.0:                    # who's ahead
		var y := 26.0
		draw_style_box(UI.style(Color(UI.INK, 0.6), 8, 0.0), Rect2(size.x * 0.5 - 300, 92, 600, 12))
		draw_circle(Vector2(size.x * 0.5 - 300 + 600 * her["s"] / length, 98), 13, Color(0.92, 0.36, 0.50))
		draw_circle(Vector2(size.x * 0.5 - 300 + 600 * me["s"] / length, 98), 13, UI.GOLD)
		draw_string_outline(get_theme_default_font(), Vector2(size.x * 0.5 - 300 + 600 * her["s"] / length - 24, 98 + y + 14), "Nela", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, UI.INK)
		draw_string(get_theme_default_font(), Vector2(size.x * 0.5 - 300 + 600 * her["s"] / length - 24, 98 + y + 14), "Nela", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	_draw_say(get_process_delta_time())
	keys_line([[["Space"], Words.two("Push off", "Odepchnij się")], [["A", "D"], Words.two("Keep in the middle", "Trzymaj się środka")], [["Esc"], Words.two("Leave", "Wyjdź")]])
