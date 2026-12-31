extends Control
## Two big scenes on the Rynek, with their own camera (feasts.gd). "fireworks": New Year's Eve: everybody dances, you count down (Space, ten times, in time), and then fireworks of light, without a bang. "parade": the great parade at the end of the year (asked): hussars
## with wings, three kings, music, and everybody you've helped, by name; and at the end what your year was. Space goes on to the end.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Folk := preload("res://scripts/folk.gd")
var hud: CanvasLayer
var town: Node3D
var scene := "parade"
var cam := Camera3D.new()
var here: Array = []
var actors: Array = []                     # [node, how far behind the first, side, caption]
var line: Array = []                       # the way, corner by corner
var long := 0.0
var t := 0.0
var over := false
var said := ["", ""]
var count := 10
var _count_t := 0.0
var _bursts := 0.0
var _lit := false
var _hud_was := true
const SECS := 74.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	town.process_mode = Node.PROCESS_MODE_ALWAYS                        # (the page would stop the town, and everybody in it)
	town.add_child(cam)
	here.append(cam)
	cam.fov = 58.0
	cam.near = 0.1
	cam.far = 2500.0
	cam.current = true
	town.walker.frozen = true
	town.walker.velocity = Vector3.ZERO
	match scene:
		"parade": _parade()
		"fireworks": _party()
		_: _begin()


## (the beginning and the end of the story: journey.gd)
func _begin() -> void:
	pass


func _exit_tree() -> void:
	for n: Node in here:
		if is_instance_valid(n):
			n.queue_free()
	if is_instance_valid(town):
		town.process_mode = Node.PROCESS_MODE_INHERIT
		for who: String in town.life.folk:
			town.life.folk[who].visible = town.seasons == null or town.seasons.is_here(who)
		if is_instance_valid(town.walker) and town.walker.is_inside_tree():
			town.walker.frozen = false
			town.walker.cam.current = true


func _put(kind: String, n: int, age := "") -> Node3D:
	var f := Folk.new()
	f.setup(kind, n, age)
	town.add_child(f)
	here.append(f)
	return f


func _y(p: Vector2) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func _on(f: Node3D, bone: Node3D, what: Callable) -> void:
	var k := Kit.new()
	what.call(k)
	var n := Node3D.new()
	(bone if bone else f).add_child(n)
	k.put(n)


static func _crown(k: Kit) -> void:
	k.turn(Vector3(0, 0.206, -0.002), [[0.135, 0.0], [0.141, 0.05], [0.135, 0.05]], Color(0.95, 0.75, 0.25), Kit.METAL, 24, Vector2(0.84, 0.99))
	for i in 8:
		var a := TAU * i / 8.0
		k.limb([Vector3(cos(a) * 0.119, 0.246, sin(a) * 0.134), Vector3(cos(a) * 0.130, 0.350, sin(a) * 0.146)], [0.018, 0.004], Color(0.95, 0.75, 0.25), Kit.METAL, 6)
		k.ball(Vector3(cos(a) * 0.125, 0.231, sin(a) * 0.142), Vector3.ONE * 0.011, [Color(0.85, 0.1, 0.2), Color(0.1, 0.4, 0.85), Color(0.1, 0.65, 0.3)][i % 3], Kit.GLAZE, 8)


static func _star(k: Kit) -> void:                                    # a big star on a pole
	k.tube([Vector3(0.24, 0.6, -0.25), Vector3(0.24, 2.7, -0.30)], 0.022, Color(0.60, 0.42, 0.24), Kit.WOOD, 8)
	for i in 5:
		var a := TAU * i / 5.0 + PI * 0.5
		k.limb([Vector3(0.24, 2.95, -0.30), Vector3(0.24 + cos(a) * 0.46, 2.95 + sin(a) * 0.46, -0.30)], [0.15, 0.01], Color(1.0, 0.80, 0.25), Kit.GLOW, 8)


static func _flag(k: Kit) -> void:
	k.tube([Vector3(0.24, 0.6, -0.25), Vector3(0.24, 3.2, -0.30)], 0.02, Color(0.86, 0.86, 0.84), Kit.PAINT, 8)
	for i in 9:
		var z := 0.07 * sin(i * 0.8)
		k.box(Vector3(0.24 + z, 2.72, -0.36 + i * 0.13 + 0.06), Vector3(0.012, 0.40, 0.135), Color(0.96, 0.96, 0.95), Kit.CLOTH, 0.002)
		k.box(Vector3(0.24 + z, 2.32, -0.36 + i * 0.13 + 0.06), Vector3(0.012, 0.40, 0.135), Color(0.86, 0.10, 0.20), Kit.CLOTH, 0.002)


# ------------------------------------------------------------------ the parade
func _parade() -> void:
	line = [Vector2(6, -84), Vector2(7, -56), Vector2(10.5, -36), Vector2(14.0, -21), Vector2(15.5, -4.8), Vector2(11.6, 10.7), Vector2(6.8, 30.2), Vector2(2.6, 46), Vector2(-11, 49), Vector2(-20.5, 42), Vector2(-24.0, 22), Vector2(-20.5, -5), Vector2(-14, -26), Vector2(-3, -34)]
	long = 0.0
	for i in line.size() - 1:
		long += line[i].distance_to(line[i + 1])
	var life: Node = town.life
	var P: Dictionary = life.People.LIST
	var at := [0.0]                                                        # (a list, because a function in here only gets a copy of a number)
	var add := func(f: Node3D, gap: float, side: float, cap: Array) -> void:
		at[0] += gap
		actors.append([f, at[0], side, cap])
	var you: Node3D = town.wardrobe.me() if town.wardrobe else _put("today", 27)          # (in whatever you're wearing)
	if you.get_parent() == null:
		town.add_child(you)
		here.append(you)
	you.scale = Vector3.ONE * 0.78
	_on(you, null, _star)
	add.call(you, 0.0, 0.0, ["You, with the star", "Ty, z gwiazdą"])
	for e: float in [-1.1, 1.1]:
		var f := _put("today", 31 + int(e * 3))
		_on(f, null, _flag)
		add.call(f, 1.3 if e < 0 else 0.0, e, ["", ""])
	for i in 4:
		var f := _put("hussar", i)
		add.call(f, 4.6 if i % 2 == 0 else 0.0, -1.3 if i % 2 == 0 else 1.3, ["The winged hussars, as at Vienna in 1683", "Husaria, jak pod Wiedniem w 1683 roku"])
	for i in 3:
		var f := _put(["kacper", "melchior", "baltazar"][i], i)
		_on(f, f._head, _crown)
		add.call(f, 4.4 if i == 0 else 1.9, 0.0, ["Caspar, Melchior and Balthazar", "Kacper, Melchior i Baltazar"])
	var w := _put(P["walenty"]["kind"], P["walenty"]["n"], "old")
	w.state = "play"
	var box: Node3D = preload("res://scripts/accordion.gd").new()
	w._body.add_child(box)
	box.position = Vector3(0, 1.17, -0.235)
	add.call(w, 2.6, 0.0, ["Pan Walenty, with a carol", "Pan Walenty gra kolędę"])
	var back: Array = ["heniek", "zbyszek", "lucyna", "rudi"].filter(func(k: String) -> bool: return town.wanderers and town.wanderers.state(k) >= 4)
	var side := -0.9
	for k: String in back:
		var f := _put(P[k]["kind"], P[k]["n"], str(P[k].get("age", "")))
		add.call(f, 2.0 if side < 0 else 0.0, side, ["%s: thank you!" % P[k]["name"], "%s dziękuje!" % P[k]["name"]])
		side = -side
	var them: Array = P.keys().filter(func(k: String) -> bool: return int(life.stars.get(k, 0)) > 0 and not k in back and k != "walenty")
	for k: String in ["zofia", "ola", "marysia", "tadek", "basia", "kazik", "maria", "lila"]:
		if them.size() < 16 and not k in them:
			them.append(k)
	for k: String in them.slice(0, 18):
		var f := _put(P[k]["kind"], P[k]["n"], str(P[k].get("age", "")))
		if P[k].has("kid"):
			town.Playground.small(f)
		if absi(hash(k)) % 4 == 0:
			_on(f, f._head, _crown)
		add.call(f, 1.9 if side < 0 else 0.0, side, [P[k]["name"], P[k]["name"]])
		side = -side
	for i in 22:                                                          # those who stand and watch
		var p := (line[2 + i / 3] as Vector2).lerp(line[3 + i / 3], (i % 3) / 3.0) + Vector2(-5.5 if i % 2 == 0 else 5.0, 0.6 * (i % 3))
		if town.pixel(3, p.x, p.y).r > 0.05 or town.ways and p.distance_to(Vector2(27.5, -13)) < 3.0:
			continue
		var f := _put("today_w" if i % 2 == 0 else "today", 20 + i * 7)
		f.global_position = _y(p)
		var q: Vector2 = (line[2 + i / 3] as Vector2).lerp(line[3 + i / 3], (i % 3) / 3.0)
		f.rotation.y = atan2(p.x - q.x, p.y - q.y)
		f.state = "talk"
	for who: String in life.folk:
		life.folk[who].visible = false
	Sfx.near("bell")
	said = ["The great parade!", "Wielka parada!"]


func _along(d: float) -> Array:                                          # [where, which way]
	d = clampf(d, 0.0, long - 0.01)
	for i in line.size() - 1:
		var l: float = line[i].distance_to(line[i + 1])
		if d <= l:
			return [line[i].lerp(line[i + 1], d / l), (line[i + 1] - line[i]).normalized()]
		d -= l
	return [line[-1], (line[-1] - line[-2]).normalized()]


const PACE := 1.55
func _walk(dt: float) -> void:
	var head := t * PACE + 52.0
	for a: Array in actors:
		var d: float = head - float(a[1])
		var f: Node3D = a[0]
		f.visible = d > 0.0
		if d <= 0.0:
			continue
		var q := _along(d)
		var n := Vector2(-q[1].y, q[1].x)
		var p: Vector2 = q[0] + n * float(a[2])
		var y: Vector3 = _y(p)
		if f.global_position.distance_to(y) > 6.0:
			f.global_position = y
			f.rotation.y = atan2(-q[1].x, -q[1].y)
		else:
			f.global_position = f.global_position.lerp(y, minf(1.0, dt * 6.0))
			f.rotation.y = lerp_angle(f.rotation.y, atan2(-q[1].x, -q[1].y), minf(1.0, dt * 4.0))
		f.pace = PACE if d < long - 0.1 else 0.0


func _film() -> void:                                                    # who the camera's with: from the front to the back
	var i := int(clampf((t - 5.0) / (SECS - 12.0), 0.0, 1.0) * (actors.size() - 1))
	if t < 6.0:
		var p := _y(Vector2(-2, 24)) + Vector3(0, 8.0 - t * 0.7, 0)
		cam.look_at_from_position(p, _y(Vector2(8, -24)) + Vector3.UP * 2.0)
		return
	var a: Array = actors[i]
	var f: Node3D = a[0]
	if not f.visible:
		return
	var fw := -f.global_basis.z
	fw.y = 0.0
	fw = fw.normalized()
	var tall := 1.2 if not "horse" in f or f.get("horse") == null else 2.0
	var s := sin(t * 0.35)
	var want := f.global_position + fw * (4.6 if tall < 1.5 else 6.5) + fw.cross(Vector3.UP) * (1.9 * s + 0.6) + Vector3.UP * (1.55 + 0.3 * s if tall < 1.5 else 2.2)
	if cam.global_position.distance_to(want) > 9.0:
		cam.global_position = want
	else:
		cam.global_position = cam.global_position.lerp(want, 0.05)
	cam.global_position.y = maxf(cam.global_position.y, town.floor_at(cam.global_position.x, cam.global_position.z) + 0.6)
	cam.look_at(f.global_position + Vector3.UP * tall)
	if a[3][0] != "":
		said = a[3]


# ------------------------------------------------------------------ New Year's Eve
func _party() -> void:
	town.life.minute = town.life.LATE - 6.0
	town.life.paint_sky()
	for i in 26:
		var p := Vector2(-2, 14) + Vector2(cos(i * 2.4), sin(i * 2.4)) * (3.0 + 0.62 * i)
		if town.pixel(3, p.x, p.y).r > 0.05:
			continue
		var f := _put("today_w" if i % 2 == 0 else "today", 11 + i * 5)
		f.global_position = _y(p)
		f.set_meta("p", p)
		f.set_meta("s", 0.7 + 0.05 * (i % 7))
		actors.append([f, 0.0, 0.0, ["", ""]])
	for who: String in town.life.folk:
		town.life.folk[who].visible = false
	cam.look_at_from_position(_y(Vector2(-4, 44)) + Vector3.UP * 3.2, _y(Vector2(0, 0)) + Vector3.UP * 7.0)
	said = ["Ten seconds to midnight! Press Space in time and count!", "Dziesięć sekund do północy! Naciskaj Spację w rytmie i odliczaj!"]
	_count_t = 1.6


func _dance(dt: float) -> void:
	for a: Array in actors:
		var f: Node3D = a[0]
		var s: float = f.get_meta("s")
		var p: Vector2 = f.get_meta("p") + Vector2(cos(t * s * 1.6), sin(t * s * 1.6)) * 0.7
		var q := _y(p)
		q.y += absf(sin(t * 5.2 + s * 9.0)) * 0.10
		f.global_position = q
		f.rotation.y += dt * 1.7 * (1.0 if s > 0.85 else -1.0)
		f.pace = 1.1


func _burst() -> void:
	var c := CPUParticles3D.new()
	c.one_shot = true
	c.explosiveness = 0.97
	c.amount = 190
	c.lifetime = 2.6
	c.direction = Vector3.UP
	c.spread = 180.0
	c.gravity = Vector3(0, -3.4, 0)
	c.initial_velocity_min = 13.0
	c.initial_velocity_max = 19.0
	c.damping_min = 2.0
	c.damping_max = 3.0
	var g := Gradient.new()
	var col := Color.from_hsv(randf(), 0.85, 1.0)
	g.colors = PackedColorArray([Color(1, 1, 1), col, Color(col, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.06, 1.0])
	c.color_ramp = g
	var m := SphereMesh.new()
	m.radius = 0.26
	m.height = 0.52
	m.radial_segments = 6
	m.rings = 3
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.vertex_color_use_as_albedo = true
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.albedo_color = Color(1.35, 1.35, 1.35)
	m.material = s
	c.mesh = m
	town.add_child(c)
	here.append(c)
	c.global_position = _y(Vector2(randf_range(-34, 36), randf_range(-90, -40))) + Vector3.UP * randf_range(30, 50)
	c.emitting = true
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 5.0
	l.omni_range = 60.0
	c.add_child(l)
	create_tween().tween_property(l, "light_energy", 0.0, 1.6)
	Sfx.near("glint" if randf() < 0.5 else "coin", -14.0)


func press_() -> void:
	if scene == "fireworks" and count > 0:
		count -= 1
		_count_t = 1.0
		Sfx.near("tick")
		said = ["%d!" % count, "%d!" % count] if count > 0 else ["Happy New Year!", "Szczęśliwego Nowego Roku!"]
		if count == 0:
			_lit = true
			t = 0.0
			Sfx.near("bell")
			Sfx.near("clap")


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		if scene == "fireworks":
			press_()
		elif t > 3.0:
			t = SECS


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and scene == "fireworks" and not over:
		press_()


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	t += dt
	queue_redraw()
	if over:
		return
	if scene == "parade":
		_walk(dt)
		_film()
		if t >= SECS:
			_book()
	else:
		_dance(dt)
		if not _lit:
			_count_t -= dt
			if _count_t < -1.4:                                               # (nobody's pressing: it counts by itself)
				press_()
		else:
			_bursts -= dt
			if _bursts <= 0.0 and t < 17.0:
				_bursts = randf_range(0.25, 0.7)
				_burst()
			cam.fov = lerpf(cam.fov, 74.0, dt * 0.4)
			if t > 20.0:
				over = true
				hud.close()
				town.feasts.step_done()


## What you've done so far (larder.gd shows it too)
static func tally(town: Node3D) -> Array:
	var life: Node = town.life
	var stars: int = life.stars.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	var d: Variant = life.told.get("feasts")
	var parade: int = int(town.feasts.step().get("scene", "") == "parade" and not (d is Dictionary and d.has("parade")))
	var helped: int = (d.size() if d is Dictionary else 0) + parade
	return [["Feasts you helped with: %d of %d" % [helped, 19], "Święta z twoją pomocą: %d z %d" % [helped, 19]], ["On your shelves: %d of %d" % [life.home.size(), life.Foods.LIST.size()], "Na twoich półkach: %d z %d" % [life.home.size(), life.Foods.LIST.size()]],
		["Stars from your friends: %d" % stars, "Gwiazdki od przyjaciół: %d" % stars], ["Neighbours you helped: %d" % int(life.told.get("helped", 0)), "Prośby sąsiadów, spełnione: %d" % int(life.told.get("helped", 0))], ["Places you know: %d" % life.been.size(), "Znane miejsca: %d" % life.been.size()], ["Animals in your book: %d     Kinds of fish: %d" % [life.seen.size(), town.fishing.kinds().size()], "Zwierzęta w atlasie: %d     Gatunki ryb: %d" % [life.seen.size(), town.fishing.kinds().size()]],
		["Animals brought to safety: %d" % (int(life.told.get("rescued", 0)) + town.critters.saved_cats()), "Uratowane zwierzęta: %d" % (int(life.told.get("rescued", 0)) + town.critters.saved_cats())], ["People who are on their feet again: %d" % town.wanderers.helped(), "Ludzie, którzy stanęli na nogi: %d" % town.wanderers.helped()]]


## What your year was
func _book() -> void:
	over = true
	var life: Node = town.life
	var v := UI.column(12)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(c)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 34.0, UI.GOLD, 6))
	p.custom_minimum_size.x = 880
	c.add_child(p)
	p.add_child(v)
	v.add_child(UI.text(Words.two("Your year in Racibórz", "Twój rok w Raciborzu"), 44, UI.RED))
	for q: Array in tally(town):
		v.add_child(UI.text(Words.pick(q), 27, UI.INK))
	v.add_child(UI.text(Words.two("Thank you for playing. And now: a new year!", "Dziękujemy za wspólny rok. A teraz: nowy!"), 24, UI.SKY))
	var b := UI.button(Words.two("On we go!", "Gramy dalej!"), func() -> void:
		hud.close()
		town.feasts.step_done(), UI.GREEN, 30, 72)
	b.name = "Bye"
	v.add_child(b)
	Sfx.near("clap")


func _draw() -> void:
	if over:
		return
	var f := get_theme_default_font()
	var s := Words.pick(said)
	draw_rect(Rect2(0, size.y - 118, size.x, 118), Color(0.03, 0.05, 0.12, 0.72))
	draw_string(f, Vector2(40, size.y - 46), s, HORIZONTAL_ALIGNMENT_CENTER, size.x - 80, 40, Color(1.0, 0.92, 0.66))
	if scene == "fireworks" and count > 0 and count < 11:
		draw_string(f, Vector2(0, size.y * 0.42), str(count), HORIZONTAL_ALIGNMENT_CENTER, size.x, 190, Color(1, 1, 1, clampf(_count_t + 0.5, 0.25, 0.95)))
	if scene == "parade" and t > 3.0:
		draw_string(f, Vector2(0, size.y - 12), Words.two("Space: to the end", "Spacja: na koniec"), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 24, 17, Color(1, 1, 1, 0.6))
