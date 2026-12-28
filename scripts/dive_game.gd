extends "res://scripts/pool_game.gd"
## Diving for rings in the deep lanes (PLAN: "left for later"): 1 five of them, no hurry; 2 seven in ninety seconds; 3 seven in the order of the rainbow. Hold Space and you go down, let go and you come up; under water your breath runs out.

const COLOURS := [["red", "czerwony", Color(0.92, 0.12, 0.12)], ["orange", "pomarańczowy", Color(1.0, 0.48, 0.08)], ["yellow", "żółty", Color(1.0, 0.86, 0.10)], ["green", "zielony", Color(0.14, 0.72, 0.24)], ["light blue", "błękitny", Color(0.30, 0.78, 1.0)], ["dark blue", "granatowy", Color(0.10, 0.16, 0.62)], ["violet", "fioletowy", Color(0.62, 0.22, 0.84)]]
const TIME := [0.0, 0.0, 90.0, 120.0]
const REACH := 0.95
var at_ := Vector3(7.2, -0.1, -11.5)        # in the hall's own directions
var turn := 0.0
var pitch := 0.0
var v := Vector3.ZERO
var breath := 100.0
var clock := 0.0
var rings: Array = []                      # [node, which colour, where, found]
var got := 0
var drive := {}                            # a test's own hands: {"go": 1, "turn": .., "down": bool}
var _env: Environment
var _was_under := false
var _sun: OmniLight3D


func home() -> Node3D:
	return town.houses.filter(func(h: Node3D) -> bool: return h.kind == "aqua")[0]


func begin() -> void:
	leave = lido.at(2.5, 0.0, -17.0)
	leave_way = lido.rotation.y - PI * 0.5
	var pool: Rect2 = lido.POOLS["lanes"][0]
	var g := RandomNumberGenerator.new()
	g.randomize()
	if Settings.has_arg("test"):
		g.seed = level
	var n := 5 if level == 1 else 7
	var spots: Array = []
	while spots.size() < n:
		var p := Vector2(g.randf_range(pool.position.x + 0.7, pool.end.x - 0.7), g.randf_range(pool.position.y + 1.0, pool.end.y - 1.5))
		if spots.all(func(q: Vector2) -> bool: return q.distance_to(p) > 2.6):
			spots.append(p)
	for i in n:
		var k := Kit.new()
		var c: Color = COLOURS[i][2]
		k.turn(Vector3.ZERO, [[0.10, 0.0], [0.17, 0.0], [0.19, 0.03], [0.17, 0.06], [0.10, 0.06], [0.08, 0.03], [0.10, 0.0]], c, Kit.GLAZE, 26)
		var mi := MeshInstance3D.new()
		mi.mesh = k.mesh()
		put(mi)
		mi.position = Vector3(spots[i].x, -float(lido.POOLS["lanes"][1]) + 0.03, spots[i].y)
		mi.rotation = Vector3(0.0, g.randf() * TAU, 0.0)
		rings.append([mi, i, mi.position, false])
	_env = (town.get_world_3d().environment as Environment).duplicate()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.05, 0.34, 0.50)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.40, 0.78, 0.92)
	_env.ambient_light_energy = 1.0
	_env.fog_enabled = true
	_env.fog_light_color = Color(0.06, 0.40, 0.58)
	_env.fog_light_energy = 1.0
	_env.fog_density = 0.055
	_env.fog_aerial_perspective = 0.0
	_env.volumetric_fog_enabled = false
	_sun = OmniLight3D.new()
	_sun.light_color = Color(0.80, 0.95, 1.0)
	_sun.omni_range = 9.0
	_sun.light_energy = 0.9
	put(_sun)
	_place(0.0)


func under() -> bool:
	return at_.y < -0.16


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if over:
		return
	clock += dt
	var go: float = drive.get("go", float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)) - 0.6 * float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)))
	turn -= float(drive.get("turn", held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT))) * 1.7 * dt
	var down: bool = drive.get("down", Input.is_physical_key_pressed(KEY_SPACE)) and breath > 0.0
	if breath <= 0.0:                                              # up for air, whether you like it or not
		_gasp = true
	if _gasp:
		down = false
		if breath > 40.0:
			_gasp = false
	var way := Vector3(-sin(turn), 0, -cos(turn)) * go * 1.9
	v.x = lerpf(v.x, way.x, minf(1.0, 2.6 * dt))
	v.z = lerpf(v.z, way.z, minf(1.0, 2.6 * dt))
	v.y = lerpf(v.y, -1.35 if down else 1.15, minf(1.0, 3.0 * dt))
	at_ += v * dt
	var r: Rect2 = (lido.POOLS["lanes"][0] as Rect2).grow(-0.45)
	at_.x = clampf(at_.x, r.position.x, r.end.x)
	at_.z = clampf(at_.z, r.position.y, r.end.y)
	at_.y = clampf(at_.y, -float(lido.POOLS["lanes"][1]) + 0.42, 0.16)
	if under() != _was_under:
		_was_under = under()
		Sfx.near("splash", -8.0)
	breath = clampf(breath + (-7.5 if under() else 34.0) * dt, 0.0, 100.0)
	if breath < 22.0 and under():
		say("Up for air! Let go of Space", "Po powietrze! Puść spację", 0.6)
	for q: Array in rings:
		(q[0] as Node3D).rotation.y += dt * 0.5
		if q[3] or at_.distance_to(q[2]) > REACH + 0.25:
			continue
		if level == 3 and int(q[1]) != got:
			if _no_t <= 0.0:
				_no_t = 2.0
				say("Not yet! First: %s" % COLOURS[got][0], "Jeszcze nie! Najpierw %s" % COLOURS[got][1], 1.6)
			continue
		q[3] = true
		got += 1
		(q[0] as Node3D).visible = false
		Sfx.near("coin", -4.0)
		say("%s! %d of %d" % [(COLOURS[q[1]][0] as String).capitalize(), got, rings.size()], "%s! %d z %d" % [(COLOURS[q[1]][1] as String).left(1).to_upper() + (COLOURS[q[1]][1] as String).substr(1), got, rings.size()], 1.3)
	_no_t = maxf(0.0, _no_t - dt)
	_place(dt)
	queue_redraw()
	if got == rings.size():
		finish(["All of them!", "Wszystkie!"], [["Five rings, and not one's left at the bottom.", "Pięć krążków i żaden nie został na dnie."], ["Seven rings in %d seconds!" % int(clock), "Siedem krążków. Czas: %d s!" % int(clock)], ["A whole rainbow, from red to violet!", "Cała tęcza, od czerwonego po fioletowy!"]][level - 1], true, "beata", [0, 6, 9, 13][level])
	elif TIME[level] > 0.0 and clock > TIME[level]:
		finish(["Time's up", "Koniec czasu"], ["%d of %d rings. Beata's laughing: \"The fish have the rest!\"" % [got, rings.size()], "Krążki: %d z %d. Pani Beata się śmieje: „Resztę mają ryby!”" % [got, rings.size()]], false, "beata", 0)


var _gasp := false
var _no_t := 0.0


func _place(dt: float) -> void:
	var bob := 0.03 * sin(clock * 2.0) if not under() else 0.012 * sin(clock * 1.3)
	pitch = lerpf(pitch, -0.55 if under() else -0.12, minf(1.0, dt * 2.5)) if dt > 0.0 else -0.12
	cam.position = at_ + Vector3(0, bob, 0)
	cam.rotation = Vector3(pitch, turn, 0.03 * sin(clock * 1.1))
	cam.environment = _env if under() else null
	_sun.position = at_ + Vector3(0, 0.5, 0)
	_sun.visible = under()


func _input(e: InputEvent) -> void:
	if not over and pressed(e, [KEY_SPACE]):
		get_viewport().set_input_as_handled()


func _draw() -> void:
	if over:
		return
	if under():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.30, 0.48, 0.14))
	var f := get_theme_default_font()
	var x := size.x * 0.5 - rings.size() * 27.0
	draw_style_box(UI.style(Color(UI.INK, 0.65), 20, 0.0), Rect2(x - 18, 40, rings.size() * 54.0 + 36, 66))
	for i in rings.size():                                           # the rings you've got, in their colours
		var c := Vector2(x + 27 + i * 54, 73)
		var have: bool = rings[i][3]
		draw_arc(c, 16, 0, TAU, 30, COLOURS[i][2] if have or level == 3 else Color(1, 1, 1, 0.35), 9.0 if have else 3.0, true)
		if level == 3 and i == got:
			draw_arc(c, 25, 0, TAU, 30, UI.GOLD, 4.0, true)
	if TIME[level] > 0.0:
		big("%d s" % maxi(0, ceili(TIME[level] - clock)), 150, 36, UI.GOLD if TIME[level] - clock > 15.0 else Color(1.0, 0.45, 0.35))
	if not under() and got < rings.size():
		big(Words.two("Hold Space: down you go!", "Przytrzymaj spację i nurkuj!"), size.y * 0.24, 34)
	var near_ := INF                                                  # the way to the next one: a dot at the edge of the picture
	var goal := Vector3.INF
	for q: Array in rings:
		if not q[3] and (level != 3 or int(q[1]) == got) and at_.distance_to(q[2]) < near_:
			near_ = at_.distance_to(q[2])
			goal = q[2]
	if goal != Vector3.INF:
		var d := goal - at_
		var a := wrapf(atan2(-d.x, -d.z) - turn, -PI, PI)
		var p := Vector2(size.x * 0.5 - clampf(a / 0.9, -1.0, 1.0) * size.x * 0.40, size.y - 190)
		draw_circle(p, 15, UI.GOLD)
		draw_string_outline(f, p + Vector2(-60, 44), "%d m" % roundi(near_), HORIZONTAL_ALIGNMENT_CENTER, 120, 22, 7, UI.INK)
		draw_string(f, p + Vector2(-60, 44), "%d m" % roundi(near_), HORIZONTAL_ALIGNMENT_CENTER, 120, 22, Color.WHITE)
	var b := Vector2(40, size.y - 200)
	draw_string_outline(f, b, Words.two("Breath", "Oddech"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UI.INK)
	draw_string(f, b, Words.two("Breath", "Oddech"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_style_box(UI.style(Color(UI.INK, 0.75), 12, 0.0), Rect2(b + Vector2(0, 12), Vector2(260, 30)))
	if breath > 2.0:
		draw_style_box(UI.style(Color(0.35, 0.75, 1.0) if breath > 30.0 else Color(1.0, 0.35, 0.25), 9, 0.0), Rect2(b + Vector2(5, 17), Vector2(maxf(18.0, 250.0 * breath / 100.0), 20)))
	_draw_say(get_process_delta_time())
	keys_line([[["W"], Words.two("Swim", "Płyń")], [["A", "D"], Words.two("Turn", "Skręć")], [["Space"], Words.two("Hold: dive. Let go: up", "Przytrzymaj: nurkuj. Puść: w górę")], [["Esc"], Words.two("Leave", "Wyjdź")]])
