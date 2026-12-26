extends "res://scripts/pool_game.gd"
## Birds through binoculars, from the hide at Łężczok (reserve.gd; Pani Olga): she says who she's looking for, you find them (mouse, or the arrows) and press Space or click when they're in the middle. 1: big ones, by name. 2: only what they look like, and some know how to hide.
## 3: ten seconds each and a bit, and they don't keep still. After every one a line about it. Its birds are its own: some from animal.gd, some from reserve.gd bird().

const Animal := preload("res://scripts/animal.gd")
const ASK := [[], ["swan", "mallard", "heron", "pochard"], ["heron", "bittern", "harrier", "oriole", "pochard"], ["warbler", "bittern", "oriole", "swan", "harrier", "pochard"]]
const NEED := [0, 3, 4, 4]
const SECS := [0.0, 0.0, 0.0, 16.0]
const EYE := 13.0                             # how much you see through them, in degrees
var here_: Array = []                         # [kind, node, where it belongs, a number of its own]
var round_ := 0
var right := 0
var phase := "look"                           # look, told
var clock := 0.0
var yaw := 0.0
var pitch := -0.03
var line_ := ["", ""]
var good := false
var _t := 0.0
var _eye := Vector3.ZERO
var _was: Node3D
var _order: Array = []
var _wrong_t := 0.0


func home() -> Node3D:
	return town.reserve


func begin() -> void:
	var R: Node3D = lido
	_eye = Vector3(R.HIDE.x, maxf(town.height(R.HIDE.x, R.HIDE.y), R.WATER + 0.35) + 1.40, R.HIDE.y + 1.32)
	cam.near = 0.3
	cam.fov = EYE
	leave = Vector3(R.HIDE.x + 1.2, 0, R.HIDE.y - 3.2)
	leave.y = town.floor_at(leave.x, leave.z)
	leave_way = PI
	_order = (ASK[level] as Array).duplicate()
	for i in range(_order.size() - 1, 0, -1):
		var j := randi() % (i + 1)
		var x: String = _order[i]
		_order[i] = _order[j]
		_order[j] = x
	if town.life.minute > 1100.0 or town.life.minute < 420.0 or town.life.Year.at(town.life.day)[2] != "summer":          # (her film from the spring: daylight)
		set_meta("minute", town.life.minute)
		set_meta("season", town.season)
		town.life.minute = 620.0
		town.set_season("summer")
		town.life.paint_sky()
	for q: Array in [["swan", 0], ["swan", 1], ["mallard", 2], ["mallard", 4], ["mallard", 6], ["heron", 0], ["pochard", 0], ["pochard", 1], ["bittern", 0], ["harrier", 0], ["oriole", 0], ["warbler", 0]]:
		if level == 1 and q[0] in ["bittern", "harrier", "oriole", "warbler"]:
			continue
		_place(q[0], q[1])
	_perch()
	_whole_trees(true)
	_next()


## Through a lens the simple trees far away look simple: whole ones all the way over the pond, while you're looking
func _whole_trees(on: bool) -> void:
	for g: Array in town._tree_groups:
		for mi: MultiMeshInstance3D in g:
			if not mi.has_meta("far"):
				mi.set_meta("far", mi.visibility_range_end)
			mi.visibility_range_end = 420.0 if on else float(mi.get_meta("far"))
	for mi: MultiMeshInstance3D in town._far_groups:
		if not mi.has_meta("from"):
			mi.set_meta("from", mi.visibility_range_begin)
		mi.visibility_range_begin = 330.0 if on else float(mi.get_meta("from"))


func _exit_tree() -> void:
	var after: Control = hud._page
	if is_instance_valid(town) and town.is_inside_tree() and (after == self or not is_instance_valid(after) or after.get("here_") == null):
		_whole_trees(false)
	if has_meta("minute") and is_instance_valid(town) and town.is_inside_tree():
		var next: Control = hud._page
		if next != self and is_instance_valid(next) and next.get("here_") != null:
			next.set_meta("minute", get_meta("minute"))
			next.set_meta("season", get_meta("season"))
		else:
			town.life.minute = get_meta("minute")
			town.set_season(get_meta("season"))
			town.life.paint_sky()
	super()


## Out on the pond: way from straight ahead (degrees), how far
func _out(a: float, far: float) -> Vector3:
	var p := Vector2(_eye.x, _eye.z) + Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a))) * far
	return Vector3(p.x, lido.WATER, p.y)


## Among the reeds at the edge: the nearest of the shore's places in that direction
func _reeds(a: float) -> Vector3:
	var best := Vector3.INF
	var how := 1e9
	var d := Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a)))
	for i in 720:
		var p: Vector2 = lido.edge("Grabowiec", TAU * i / 720.0, 0.975)
		var v := p - Vector2(_eye.x, _eye.z)
		if v.length() < 14.0 or v.length() > 75.0:
			continue
		var off := absf(v.normalized().angle_to(d))
		if off < how:
			how = off
			best = Vector3(p.x, lido.WATER, p.y)
	return best


## So much nearer to you
func _before(p: Vector3, by: float) -> Vector3:
	if p == Vector3.INF:
		return p
	var d := _eye - p
	d.y = 0.0
	return p + d.normalized() * by


func _place(kind: String, i: int) -> void:
	var n: Node3D
	if kind in ["swan", "mallard", "heron"]:
		n = Animal.new()
		n.setup(kind, i)
		n.set("town", town)
		put(n)
		n.set_process(false)
	else:
		n = put(lido.bird(kind))
	var at_: Vector3
	match kind:
		"swan": at_ = _out([-14.0, -9.0][i], [46.0, 52.0][i])
		"mallard": at_ = _out([6.0, 16.0, 24.0][i / 2 - 1], [24.0, 38.0, 30.0][i / 2 - 1])
		"pochard": at_ = _out([-26.0, 11.0][i], [31.0, 27.0][i])
		"heron": at_ = _out(-36.0, 23.0) + Vector3.UP * 0.07                       # (on a bank of mud of its own, before the reeds)
		"bittern": at_ = _before(_reeds(-58.0), 0.7)
		"warbler": at_ = _out(43.0, 13.5)                                          # (in a clump that stands by itself)
		"oriole": at_ = _out(33.0, 25.0) + Vector3.UP * 5.1
		"harrier": at_ = _out(-4.0, 46.0) + Vector3.UP * 9.0
	if at_ == Vector3.INF:
		at_ = _out(randf_range(-40, 40), 30.0)
	n.global_position = at_
	var to := _eye - at_
	n.rotation.y = atan2(-to.x, -to.z) + [1.2, -0.9, 0.7][i % 3]
	if kind == "bittern":
		n.rotation.y = atan2(-to.x, -to.z)
		n.scale = Vector3.ONE * 1.15
	if kind == "heron":
		n.scale = Vector3.ONE * 1.1
	here_.append([kind, n, at_, here_.size() * 1.7])


## A dead tree in the water, for the oriole to sit on
func _perch() -> void:
	var o := _out(33.0, 25.0)
	var k := Kit.new()
	var grey := Color(0.46, 0.42, 0.37)
	k.limb([o + Vector3(0, -1.6, 0), o + Vector3(0.1, 2.4, 0), o + Vector3(-0.1, 4.6, 0.1), o + Vector3(0.0, 6.2, 0)], [0.22, 0.17, 0.10, 0.03], grey, Kit.BAKED, 12)
	k.limb([o + Vector3(0.05, 3.2, 0), o + Vector3(0.9, 4.4, 0.2), o + Vector3(1.3, 5.6, 0.2)], [0.09, 0.05, 0.015], grey, Kit.BAKED, 8)
	k.limb([o + Vector3(-0.05, 4.1, 0), o + Vector3(-0.8, 4.9, -0.1), o + Vector3(-1.4, 5.1, 0)], [0.07, 0.04, 0.012], grey, Kit.BAKED, 8)
	k.limb([o + Vector3(-0.45, 5.08, 0), o + Vector3(0.45, 5.08, 0)], [0.028, 0.028], grey, Kit.BAKED, 7)
	var mud := _out(-36.0, 23.0)
	k.ball(mud + Vector3(0, -0.20, 0), Vector3(1.7, 0.27, 1.05), Color(0.26, 0.21, 0.15), Kit.BAKED, 26, 0.06)
	k.put(put(Node3D.new()) as Node3D)
	var m: Mesh = lido.reed_mesh()
	for i in 6:
		var r := MeshInstance3D.new()
		r.mesh = m
		put(r)
		r.global_position = _out(43.0, 13.9) + Vector3(cos(i * 2.4), 0.0, sin(i * 2.4)) * 0.16 * i + Vector3.UP * 0.05
		r.rotation.y = i * 1.3


func kind_() -> String:
	return _order[mini(round_, _order.size() - 1)]


func _next() -> void:
	phase = "look"
	clock = 0.0
	good = false
	var B: Array = lido.BIRDS[kind_()]
	line_ = ["I'm looking for: %s. %s" % [(B[0][0] as String).to_lower(), B[1][0]], "Szukam: %s. %s" % [(B[0][1] as String).to_lower(), B[1][1]]] if level == 1 else B[1]
	Sfx.read(Words.pick(line_))


## How far something is from the middle of what you see, in degrees
func off(n: Node3D) -> float:
	var p := n.global_position + Vector3.UP * (0.55 if n.scale.y > 1.05 else 0.12)
	return rad_to_deg((-cam.global_basis.z).angle_to(p - cam.global_position))


func shoot() -> void:
	if phase != "look" or clock < 0.4:
		return
	var best: Array = []
	for q: Array in here_:
		if off(q[1]) < 2.6 and (best.is_empty() or off(q[1]) < off(best[1])):
			best = q
	Sfx.near("shutter")
	if best.is_empty():
		say("Nobody there. Get them into the middle!", "Nikogo tu nie ma. Ustaw ptaka na środku!", 1.6)
		set_meta("miss", float(get_meta("miss", 0)) + 0.34)                  # (nine times at nobody: she shows you)
		if float(get_meta("miss")) >= 3.0:
			_told(false)
		return
	_was = best[1]
	if best[0] != kind_():
		_wrong_t = 2.4
		var B: Array = lido.BIRDS[best[0]]
		say("That's a %s!" % (B[0][0] as String).to_lower(), "To %s!" % (B[0][1] as String).to_lower(), 2.0)
		set_meta("miss", float(get_meta("miss", 0)) + 1.0)
		if float(get_meta("miss")) >= 3.0:                                        # (three wrong ones, and she shows you)
			_told(false)
		return
	_told(true)


func _told(yes: bool) -> void:
	set_meta("miss", 0)
	good = yes
	right += int(yes)
	phase = "told"
	clock = 0.0
	var B: Array = lido.BIRDS[kind_()]
	line_ = [("Yes! " if yes else "Look, here: ") + "%s. %s" % [B[0][0], B[2][0]], ("Tak! " if yes else "Popatrz, tutaj: ") + "%s. %s" % [B[0][1], B[2][1]]]
	Sfx.near("glint" if yes else "thunk", -4.0)
	Sfx.read(Words.pick(line_))


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	clock += dt
	_wrong_t -= dt
	if over:
		return
	for q: Array in here_:
		_move(q, dt)
	if phase == "look":
		if SECS[level] > 0.0 and clock > SECS[level]:
			_told(false)
		var turn := held(KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D)
		var tilt := held(KEY_DOWN, KEY_UP, KEY_S, KEY_W)
		look(turn * 26.0 * dt, tilt * 16.0 * dt)
	else:
		for q: Array in here_:                                                 # (whoever it was, in the middle)
			if q[0] == kind_() and (not good or _was == null or q[1] == _was):
				var d: Vector3 = (q[1] as Node3D).global_position + Vector3.UP * 0.3 - _eye
				yaw = lerp_angle(yaw, atan2(d.x, d.z), minf(1.0, dt * 4.0))
				pitch = lerpf(pitch, atan2(d.y, Vector2(d.x, d.z).length()), minf(1.0, dt * 4.0))
				break
		if clock > 2.6 + Words.pick(line_).length() * 0.055:
			_on()
			if over:
				return
	var breath := Vector2(sin(_t * 0.9), cos(_t * 1.3)) * 0.0011                 # (your hands are never quite still)
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(pitch + breath.y, yaw + PI + breath.x, 0)), _eye)
	cam.fov = EYE
	queue_redraw()


func _on() -> void:
	round_ += 1
	if round_ < _order.size():
		_next()
		return
	var win := right >= int(NEED[level])
	finish(["You found %d of %d!" % [right, _order.size()], "Znalezione ptaki: %d z %d!" % [right, _order.size()]], [["", ""], ["Łężczok has eight ponds. Monks dug them in the 13th century, to have fish on fast days; and the birds moved in.", "W Łężczoku jest osiem stawów. Wykopano je już w XIII wieku, żeby hodować ryby, a ptaki wprowadziły się same."],
		["More than half of all the kinds of birds in Poland have been seen here.", "Widziano tu ponad połowę wszystkich gatunków ptaków, jakie żyją w Polsce."], ["Whoever studies birds is called an ornithologist. You've got the eyes for it!", "Kto bada ptaki, ten jest ornitologiem. Oczy już do tego masz!"]][level] if win else
		["It takes patience. Look slowly along the edge of the reeds, and up as well.", "Tu trzeba cierpliwości. Patrz powoli wzdłuż trzcin, i w górę też."], win, "olga", [0, 6, 8, 10][level])


func look(turn: float, tilt: float) -> void:
	yaw = clampf(yaw - deg_to_rad(turn), -1.25, 1.25)
	pitch = clampf(pitch + deg_to_rad(tilt), -0.22, 0.42)


func _move(q: Array, dt: float) -> void:
	var n: Node3D = q[1]
	var a: float = _t * 0.5 + q[3]
	var lively := 1.0 if level < 3 else 1.7
	match q[0]:
		"swan", "mallard", "pochard":
			var p: Vector3 = q[2] + Vector3(sin(a * 0.35 * lively) * 3.4, 0, cos(a * 0.27 * lively) * 2.2)
			var d := p - n.global_position
			p.y = lido.WATER + 0.008 * sin(_t * 2.0 + q[3])
			if q[0] == "pochard" and sin(a * 0.8) > 0.93:                       # it dives
				p.y -= 0.42
			n.global_position = p
			if Vector2(d.x, d.z).length() > 0.0005:
				n.rotation.y = lerp_angle(n.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 1.5))
		"harrier":
			var p: Vector3 = q[2] + Vector3(sin(a * 0.42) * 17.0, sin(a * 0.9) * 1.4, cos(a * 0.42) * 9.0)
			var d := p - n.global_position
			n.global_position = p
			if d.length() > 0.001:
				n.rotation = Vector3(0, atan2(-d.x, -d.z), 0.30)
			n.scale = Vector3.ONE * 1.8
		"warbler":
			var step := floorf(_t * (0.5 if level < 3 else 0.8) + q[3])
			var to: Vector3 = q[2] + Vector3(sin(step * 2.4) * 0.8, 1.95 + 0.30 * sin(step * 1.7), cos(step * 3.1) * 0.5)
			n.global_position = n.global_position.lerp(to, minf(1.0, dt * 7.0))
			n.rotation.y += sin(_t * 3.0) * dt * 1.4
			n.scale = Vector3.ONE * 2.1
		"oriole":
			n.global_position = q[2] + Vector3(0, 0.02 * maxf(0.0, sin(_t * 3.0)), 0)
			n.rotation.y = 0.9 + 0.7 * sin(a * 0.9)
			n.scale = Vector3.ONE * 1.9
		"bittern":
			n.global_position = q[2] + Vector3(0.03 * sin(_t * 0.9), -0.12, 0)          # it sways with the reeds


func _input(e: InputEvent) -> void:
	if over:
		return
	if e is InputEventMouseMotion:
		var k: float = Settings.mouse * 16.0
		look(e.relative.x * k, -e.relative.y * k)
	elif pressed(e, [KEY_SPACE, KEY_F, KEY_ENTER]) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		if phase == "look":
			shoot()
		elif clock > 0.8:
			_on()


func _draw() -> void:
	if over:
		return
	var c := size * 0.5 + Vector2(0, -14)                                     # two round windows on a dark picture
	var r := size.y * 0.41
	var gap := r * 0.62
	var dark := Color(0.02, 0.03, 0.03)
	for side: float in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		var edge_x := c.x + side * size.x
		for i in 33:                                                            # the rim of one side, from the top to the bottom
			var a := -PI * 0.5 + PI * i / 32.0
			pts.append(c + Vector2(side * (gap + cos(a) * r), sin(a) * r))
		pts.append(Vector2(edge_x, c.y + r))
		pts.append(Vector2(edge_x, c.y - r))
		draw_colored_polygon(pts, dark)
		var notch := PackedVector2Array([c + Vector2(side * gap, -r)])           # between the two, above and below
		for i in 13:
			var a := PI * 0.5 + acos(gap / r) * (1.0 - i / 12.0) if false else lerpf(PI * 0.5, acos(clampf(gap / r, -1.0, 1.0)), i / 12.0)
			notch.append(c + Vector2(side * (gap - cos(a) * r), -sin(a) * r))
		notch.append(c + Vector2(0, -r))
		draw_colored_polygon(notch, dark)
		var low := PackedVector2Array()
		for p in notch:
			low.append(Vector2(p.x, 2.0 * c.y - p.y))
		draw_colored_polygon(low, dark)
	draw_rect(Rect2(0, 0, size.x, c.y - r + 1.0), dark)
	draw_rect(Rect2(0, c.y + r - 1.0, size.x, size.y), dark)
	var ring := UI.GOLD if phase == "look" else (UI.GREEN if good else UI.SKY)
	draw_arc(c, 62, 0, TAU, 48, Color(ring, 0.85), 3.0, true)
	for i in 4:
		var d := Vector2.from_angle(PI * 0.5 * i)
		draw_line(c + d * 62, c + d * 76, Color(ring, 0.85), 3.0, true)
	var f := get_theme_default_font()
	var text := Words.pick(line_)
	var fs := 27
	while fs > 17 and f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 120.0:
		fs -= 1
	draw_style_box(UI.style(UI.PAPER, 16, 0.0, ring, 4), Rect2(40, 14, size.x - 80, 56))
	draw_string(f, Vector2(60, 42 + fs * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 120, fs, UI.INK)
	draw_string(f, Vector2(50, 104), Words.two("Bird %d of %d" % [mini(round_ + 1, _order.size()), _order.size()], "Ptak %d z %d" % [mini(round_ + 1, _order.size()), _order.size()]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_string(f, Vector2(size.x - 150, 104), "✓ %d" % right, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("7fe09a"))
	if SECS[level] > 0.0 and phase == "look":
		var k := clampf(1.0 - clock / float(SECS[level]), 0.0, 1.0)
		draw_style_box(UI.style(Color(1, 1, 1, 0.2), 6, 0.0), Rect2(size.x * 0.5 - 200, 82, 400, 10))
		draw_style_box(UI.style(UI.GREEN if k > 0.35 else UI.RED, 6, 0.0), Rect2(size.x * 0.5 - 200, 82, 400 * k, 10))
	_draw_say(get_process_delta_time())
	keys_line([[["←", "→"], Words.two("Look round (or the mouse)", "Rozglądaj się (albo myszą)")], [["Space"], Words.two("That one!", "To ten!")], [["Esc"], Words.two("Leave", "Wyjdź")]])
