extends Control
## The big reward for a full stamp book (asked): Racibórz from a hot-air balloon. It rises from the Rynek and drifts over the town for a minute and a half; you look round with the mouse or the arrows, and the names of what's below come up. As often as you like.
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Kit := preload("res://scripts/kit.gd")
const Places := preload("res://scripts/data/places.gd")
const LONG := 96.0
const WAY := [Vector3(4, 2, 40), Vector3(4, 45, 38), Vector3(30, 95, 10), Vector3(120, 120, -120), Vector3(110, 105, -300), Vector3(60, 100, -430), Vector3(-60, 110, -560), Vector3(-330, 125, -480), Vector3(-430, 120, -140), Vector3(-260, 110, 240), Vector3(-190, 95, 560), Vector3(-60, 100, 520), Vector3(60, 90, 250), Vector3(20, 55, 70), Vector3(4, 2, 44)]
var town: Node3D
var hud: CanvasLayer
var t := 0.0
var cam := Camera3D.new()
var craft := Node3D.new()
var turn := 0.0
var tilt := -0.20
var over := false
var said := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	town.process_mode = Node.PROCESS_MODE_ALWAYS
	town.walker.frozen = true
	town.walker.velocity = Vector3.ZERO
	town.add_child(craft)
	craft.add_child(cam)
	cam.position = Vector3(0, 1.86, 0)
	cam.fov = 66.0
	cam.near = 0.08
	cam.far = 3000.0
	cam.current = true
	_model()
	_go(0.0)
	Sfx.near("clap")


func _exit_tree() -> void:
	if is_instance_valid(craft):
		craft.queue_free()
	if is_instance_valid(town):
		town.process_mode = Node.PROCESS_MODE_INHERIT
		if is_instance_valid(town.walker) and town.walker.is_inside_tree():
			town.walker.frozen = false
			town.walker.cam.current = true


func _model() -> void:
	var k := Kit.new()
	var red := Color(0.84, 0.12, 0.18)
	var white := Color(0.96, 0.95, 0.93)
	var wicker := Color(0.62, 0.42, 0.22)
	for i in 4:                                                           # the basket round you
		var a := PI * 0.5 * i
		k.at_ = Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
		for j in 9:
			k.box(Vector3(0, 0.06 + j * 0.115, -0.72), Vector3(1.44, 0.10, 0.05), wicker.darkened(0.10 * float(j % 2)), Kit.WOOD, 0.02)
		k.tube([Vector3(-0.74, 1.12, -0.74), Vector3(0.74, 1.12, -0.74)], 0.045, Color(0.40, 0.22, 0.12), Kit.CLOTH, 12)
		k.tube([Vector3(-0.72, 1.1, -0.72), Vector3(-1.1, 4.4, -1.1)], 0.012, Color(0.3, 0.3, 0.3), Kit.METAL, 6)
	k.at_ = Transform3D()
	k.box(Vector3.ZERO, Vector3(1.44, 0.06, 1.44), wicker.darkened(0.2), Kit.WOOD, 0.01)
	for i in 24:                                                          # the balloon: stripes, white and red
		var a0 := TAU * i / 24.0
		var a1 := TAU * (i + 1) / 24.0
		var col := white if i % 2 == 0 else red
		for j in 14:
			var y := func(n: int) -> Vector2:                                  # [how far out, how high]
				var u := n / 14.0
				return Vector2(1.3 + 6.4 * sin(PI * pow(u, 0.80)) * (1.0 - 0.10 * u) if n < 14 else 0.01, 4.4 + 15.5 * u)
			var p: Vector2 = y.call(j)
			var q: Vector2 = y.call(j + 1)
			var m := Vector3(cos((a0 + a1) * 0.5), 0.1, sin((a0 + a1) * 0.5)).normalized()
			k.pane(Vector3(cos(a0) * p.x, p.y, sin(a0) * p.x), Vector3(cos(a1) * p.x, p.y, sin(a1) * p.x), Vector3(cos(a1) * q.x, q.y, sin(a1) * q.x), Vector3(cos(a0) * q.x, q.y, sin(a0) * q.x), m, col, Kit.CLOTH)
			k.pane(Vector3(cos(a0) * p.x, p.y, sin(a0) * p.x), Vector3(cos(a1) * p.x, p.y, sin(a1) * p.x), Vector3(cos(a1) * q.x, q.y, sin(a1) * q.x), Vector3(cos(a0) * q.x, q.y, sin(a0) * q.x), -m, col.darkened(0.12), Kit.CLOTH)
	k.put(craft)


func _at(k: float) -> Vector3:
	var u := clampf(k, 0.0, 0.9999) * (WAY.size() - 1)
	var i := int(u)
	return (WAY[i] as Vector3).cubic_interpolate(WAY[mini(i + 1, WAY.size() - 1)], WAY[maxi(i - 1, 0)], WAY[mini(i + 2, WAY.size() - 1)], u - i)


func _go(dt: float) -> void:
	t += dt
	var k := smoothstep(0.0, 1.0, t / LONG) * 0.35 + 0.65 * clampf(t / LONG, 0.0, 1.0)
	var p := _at(k)
	p.y += town.height(4.0, 40.0)
	p.y = maxf(p.y, town.floor_at(p.x, p.z) + 0.3)
	craft.global_position = p
	craft.rotation = Vector3(0.012 * sin(t * 0.7), 0, 0.014 * sin(t * 0.55))
	var far := _at(minf(1.0, k + 0.03)) - _at(k)
	var way := atan2(-far.x, -far.z) if Vector2(far.x, far.z).length() > 0.5 else 0.0
	craft.set_meta("way", lerp_angle(craft.get_meta("way", way), way, minf(1.0, dt * 0.6)))
	cam.rotation = Vector3(tilt, craft.get_meta("way") + turn, 0)
	var best := 150.0
	said = ""
	for q: Array in Places.LIST:
		if q[0] == town.map:
			var d := Vector2(q[2], q[3]).distance_to(Vector2(p.x, p.z))
			if d < best and p.y > 40.0:
				best = d
				said = Words.pick(q[1])


func _process(dt: float) -> void:
	if over:
		return
	var x := float(Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
	var y := float(Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S))
	turn -= x * dt * 1.3
	tilt = clampf(tilt + y * dt * 0.8, -1.35, 0.6)
	_go(dt)
	queue_redraw()
	if t >= LONG:
		land()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		turn += e.relative.x * 0.004
		tilt = clampf(tilt + e.relative.y * 0.003, -1.35, 0.6)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		land()


func land() -> void:
	if over:
		return
	over = true
	queue_redraw()
	hud.close()
	hud.tell("What a view! The balloon's waiting on the Rynek whenever you like: open your stamp book (J).", "Ale widok! Balon czeka na ciebie, kiedy tylko chcesz: otwórz klaser (J).")


func _draw() -> void:
	if over:
		return
	var f := get_theme_default_font()
	if said != "":
		draw_style_box(UI.style(Color(UI.PAPER, 0.92), 18, 0.0, UI.GOLD, 4), Rect2(size.x * 0.5 - 260, size.y - 118, 520, 62))
		draw_string(f, Vector2(size.x * 0.5 - 250, size.y - 77), said, HORIZONTAL_ALIGNMENT_CENTER, 500, 30, UI.INK)
	draw_string_outline(f, Vector2(0, size.y - 22), Words.two("Look round: arrows, or hold the mouse button.   Space: down", "Rozglądaj się strzałkami albo z wciśniętym przyciskiem myszy.   Spacja: na ziemię"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, 8, Color(0, 0, 0, 0.6))
	draw_string(f, Vector2(0, size.y - 22), Words.two("Look round: arrows, or hold the mouse button.   Space: down", "Rozglądaj się strzałkami albo z wciśniętym przyciskiem myszy.   Spacja: na ziemię"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color.WHITE)
