extends "res://tests/film.gd"
## The longer video: somebody playing, with the game's own screen (tests/film.sh with SIZE=1920x1080 and WHO=filmplay). The robot looks about and walks as a person does.
##   --film=arrive (with --story), wish,music,map,swing,tag,surf,dive,pierogi,pong,horse (east),train (north),lady (south),calendar,...

func _ready() -> void:
	if str(Settings.arg("film")).begins_with("arrive"):
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = 2000
		w = town.walker
		l = town.life
		h = town.hud
		w.set_process_unhandled_input(true)
		if not Settings.has_arg("peek"):
			Settings.choose("ultra")
			get_tree().root.content_scale_factor = 1.2          # (the screen as it is at 1600 by 900)
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), true)
		await s_arrive()
		print("RESULT ALL GOOD")
		get_tree().quit()
		return
	super()


## As it is on the screen
func seen(nm: String, secs: float) -> void:
	h.visible = true
	await film(nm, secs)


## A new place: the walker's own eyes, the screen back on, nothing left over from the last scene
func stand(p: Vector3, to: Vector3) -> void:
	h.visible = true
	w.frozen = false
	w.hands.visible = true
	w.cam.current = true
	w.set_process_unhandled_input(true)
	h._tell_t = 0.0
	h._tell.visible = false
	w.place(p + Vector3.UP * 0.1, atan2(-(to.x - p.x), -(to.z - p.z)))
	await wait(0.6)


func _turn(to: Vector3, dt: float, how := 3.5) -> float:
	var d: Vector3 = to - w.cam.global_position
	var want := atan2(-d.x, -d.z)
	w.rotation.y = lerp_angle(w.rotation.y, want, minf(1.0, dt * how))
	w._pitch = lerpf(w._pitch, clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.5, 0.35), minf(1.0, dt * how * 0.7))
	w.cam.rotation.x = w._pitch
	return absf(angle_difference(w.rotation.y, want))


func look_at_(p: Vector3, secs := 1.0) -> void:
	var t := 0.0
	while t < secs:
		t += 1.0 / 30.0
		_turn(p, 1.0 / 30.0)
		await get_tree().process_frame


func stroll(p: Vector3, near_ := 2.0, fast := 3.6, eyes := Vector3.INF) -> void:
	var way: Array = town.ways.route(w.global_position, p) + [p]
	var t := 0.0
	for q: Vector3 in way:
		while Vector2(q.x - w.global_position.x, q.z - w.global_position.z).length() > (near_ if q == p else 1.1) and t < 60.0:
			var d := Vector3(q.x - w.global_position.x, 0, q.z - w.global_position.z)
			_turn((q if eyes == Vector3.INF else eyes) + Vector3.UP * 1.5 if q != p or eyes != Vector3.INF else p + Vector3.UP * 1.45, 1.0 / 60.0, 3.0)
			w.drive = d.normalized() * minf(fast, 0.8 + d.length() * 1.6 if q == p else fast)
			t += 1.0 / 60.0
			await get_tree().physics_frame
	w.drive = Vector3.INF


func mark(nm: String, a: int) -> void:
	print("FILM %s %d %d" % [nm, a, Engine.get_process_frames()])


func now_() -> int:
	return Engine.get_process_frames()


## A key that stays quick: the tests' own waits a quarter of a second
func tapk(k: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame


func still(nm: String) -> void:
	if Settings.has_arg("peek"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/film_%s.jpg" % nm, 0.88)


func s_arrive() -> void:
	await wait(0.6)
	var a := now_()
	await wait(3.0)
	await still("arrive1")
	await wait(1.0)
	await tapk(KEY_SPACE)
	await wait(4.5)
	await tapk(KEY_SPACE)
	await wait(4.0)
	await tapk(KEY_SPACE)
	await wait(1.0)
	mark("arrive", a)
	a = now_()
	await stroll(town.flat.table(), 0.9, 2.0)
	await wait(0.6)
	await tapk(KEY_F)
	await wait(1.0)
	await still("arrive2")
	await wait(5.0)
	mark("letter", a)
	await tapk(KEY_F)


func s_wish() -> void:
	await when(4, 640.0)
	l.told["errand"] = {}
	var z: Node3D = l.folk["zofia"]
	await stand(z.global_position - z.global_basis.z * 9.0, z.global_position)
	var a := now_()
	await stroll(z.global_position, 2.1, 2.6)
	await wait(0.4)
	town.hud.ask(["Pani Zofia", "Pani Zofia"], town.errands.Data.LIST["snow"]["hello"], [["Of course!", "Jasne!", func() -> void: town.errands.begin("snow")], ["Not now", "Nie teraz", func() -> void: pass]])
	await wait(3.6)
	await still("wish1")
	h.close()
	town.errands.begin("snow")
	await wait(0.4)
	for i in 2:
		var to: Array = town.errands.target()
		if to.is_empty():
			break
		await stroll(to[1], 1.25, 2.8, to[1] - Vector3.UP * 1.2)
		await tapk(KEY_F)
		await wait(1.3)
	await still("wish2")
	mark("wish", a)
	town.errands.drop()


func s_music() -> void:
	await when(14, 660.0)
	var f: Node3D = l.folk["walenty"]
	await stand(f.global_position - f.global_basis.z * 6.0, f.global_position)
	var a := now_()
	await stroll(f.global_position, 2.2, 2.4)
	await wait(0.3)
	await tapk(KEY_F)
	await wait(0.8)
	await press("Tune3")                                  # (not "Silent Night" in July)
	var g: Control = h._page
	var t := 0.0
	while t < 14.0 and not g._over:
		t += 1.0 / 30.0
		await get_tree().process_frame
		for q: Array in g.balls:
			if q[3] == 0 and absf(q[0] - g.now) < 0.04:
				tapk((KEY_1 + q[1]) as Key)
				break
		if absf(t - 6.0) < 0.02:
			await still("music")
	mark("music", a)


func s_map() -> void:
	await when(14, 660.0)
	l.stars.merge({"walenty": 2, "zuzia": 3, "bolek": 1})
	l.told["met"] = l.People.LIST.keys()
	await stand(on(-9, 48, 0), on(0, 0, 2))
	await wait(0.4)
	var a := now_()
	await tapk(KEY_M)
	await wait(2.0)
	var m: Control = h._page
	for i in m._pins.size():
		if m._pins[i][1][0] == "The playground":
			m.choose(i)
	await wait(3.0)
	await still("map1")
	m.choose(-1)
	for i in 3:
		m.zoom(1)
		await wait(0.9)
	for i in 40:
		m._big.middle += Vector2(-1.6, 5.0)
		m._big.queue_redraw()
		await get_tree().process_frame
	await wait(1.2)
	await still("map2")
	mark("map", a)


func s_play() -> void:
	await when(14, 660.0)
	var P: Node3D = town.playground
	await stand(P.w(P.SWINGS + Vector2(-0.85, -3.4)), P.w(P.SWINGS))
	var a := now_()
	await stroll(P.w(P.SWINGS + Vector2(-0.85, -1.0)), 0.5, 2.4, P.w(P.SWINGS + Vector2(-0.85, 0)))
	await tapk(KEY_F)
	var g: Control = h._page
	var t := 0.0
	while t < 11.0:
		t += 1.0 / 30.0
		if absf(g.where()) < 0.25 and g.clock - g._last > 1.5:
			tapk(KEY_SPACE)
		await get_tree().process_frame
	await still("play_swing")
	mark("play_swing", a)
	await tapk(KEY_F)
	await wait(0.5)
	await stand(P.w(P.SAW + Vector2(2.0, 1.2)), P.w(P.SAW))
	a = now_()
	P.game("ride", 1, "saw")
	g = h._page
	t = 0.0
	while t < 7.0:
		t += 1.0 / 30.0
		await get_tree().process_frame
		if P.tilt * g._end <= -g.LOW + 0.001 and g._lean == 0.0 and g._down > 0.15:
			tapk(KEY_SPACE)
	await still("play_saw")
	mark("play_saw", a)
	h.close()
	await stand(P.w(Vector2(3.8, -5.7)), P.w(Vector2(0, 3)))
	P.start_tag(2)
	a = now_()
	t = 0.0
	while P.task > 0 and t < 11.0:
		var best: Dictionary = {}
		for r: Dictionary in P.runners:
			if not r["held"] and (best.is_empty() or r["p"].distance_to(P.into(Vector2(w.global_position.x, w.global_position.z))) < best["p"].distance_to(P.into(Vector2(w.global_position.x, w.global_position.z)))):
				best = r
		if not best.is_empty():
			var to: Vector3 = P.w(best["p"], 0.9)
			_turn(to, 1.0 / 60.0, 6.0)
			var d := Vector3(to.x - w.global_position.x, 0, to.z - w.global_position.z).normalized()
			for q: Array in P.ROUND:
				var o: Vector3 = w.global_position - P.w(q[0])
				if Vector2(o.x, o.z).length() < float(q[1]) + 0.7:
					d += Vector3(o.x, 0, o.z).normalized() * 0.9
			w.drive = d.normalized() * 6.0
		t += 1.0 / 60.0
		await get_tree().physics_frame
	w.drive = Vector3.INF
	await still("play_tag")
	mark("play_tag", a)
	P.stop_tag()


func s_water() -> void:
	await when(14, 700.0)
	town.lido.game("surf", 2)
	var g: Control = h._page
	var a := now_()
	var t := 0.0
	while not g.over and t < 12.0:
		t += 1.0 / 30.0
		await get_tree().process_frame
		var to := Vector2(0.0, 0.45)
		var best := 9.0
		for q: Array in g.items:
			if q[0] != "ball" and q[2] > g.v - 0.05 and absf(q[1] - g.u) + (q[2] - g.v) < best:
				best = absf(q[1] - g.u) + (q[2] - g.v)
				to = Vector2(q[1], 0.40)
		var way := Vector2(clampf((to.x - g.u) * 5.0 - g.vu, -1, 1), clampf((to.y - g.v) * 5.0, -1, 1))
		for q: Array in g.items:
			if q[0] == "ball" and absf(q[1] - g.u) < 0.26 and q[2] - g.v < 0.28 and q[2] > g.v - 0.08:
				way.x = -1.0 if q[1] > g.u or g.u > 0.7 else 1.0
		g.hand = way
	await still("water_surf")
	mark("water_surf", a)
	h.close()
	town.aqua.game("dive", 1)
	g = h._page
	a = now_()
	t = 0.0
	while not g.over and t < 13.0:
		t += 1.0 / 30.0
		var goal := Vector3.INF
		var d := INF
		for q: Array in g.rings:
			if not q[3] and g.at_.distance_to(q[2]) < d:
				d = g.at_.distance_to(q[2])
				goal = q[2]
		if goal != Vector3.INF:
			var way: Vector3 = goal - g.at_
			var turn := wrapf(atan2(-way.x, -way.z) - g.turn, -PI, PI)
			var flat := Vector2(way.x, way.z).length()
			g.drive = {"go": 1.0 if absf(turn) < 0.5 and flat > 0.35 else 0.0, "turn": clampf(-turn * 3.0, -1.0, 1.0), "down": flat < 3.2}
		await get_tree().process_frame
	await still("water_dive")
	mark("water_dive", a)


func _open(nm: String, level: int) -> Control:
	var g: Control = load("res://scripts/%s_game.gd" % nm).new()
	g.level = level
	h.visible = true
	h.play(g, true)
	await wait(0.5)
	return g


func s_table() -> void:
	await when(14, 700.0)
	var g := await _open("pierogi", 1)
	var a := now_()
	while g.stage == 0:
		var p: Vector2 = g.best_spot()
		if p == Vector2.INF:
			break
		g.click(p, false)
		await wait(0.35)
	var t := 0.0
	var slow := 0.0
	while not g.over and t < 9.0:
		t += 1.0 / 30.0
		slow -= 1.0 / 30.0
		for i in g.marks.size():
			if not g.marks[i] and absf(g.mark_at(i) - g.thumb) < 0.03 and g.miss <= 0.0 and g._shut_t <= 0.0 and slow <= 0.0:
				g.pinch()
				slow = 0.15
		await get_tree().process_frame
	await still("table_pierogi")
	mark("table_pierogi", a)
	h.close()
	g = await _open("pong", 1)
	a = now_()
	t = 0.0
	while not g.over and t < 9.0:
		t += 1.0 / 30.0
		if g.dir < 0:
			var bat: float = float(g.get_meta("bat", 0.0))
			g.set_meta("bat", lerpf(bat, g.to - (0.14 if g.foe < 0.0 else -0.14), 0.25))
		await get_tree().process_frame
	await still("table_pong")
	mark("table_pong", a)
	h.close()
	for q: Array in [["bees", 1], ["letters", 1]]:
		g = await _open(q[0], q[1])
		await seen("table_" + q[0], 5.0)
		h.close()
	town.theatre.play(1)
	h.visible = true
	await seen("puppets_play", 6.0)
	h.close()
	town.walls.game("tower", 1)
	h.visible = true
	g = h._page
	a = now_()
	for i in 120:
		g.where = g.size * Vector2(0.28 + 0.45 * (0.5 - 0.5 * cos(i * 0.05)), 0.46 + 0.08 * sin(i * 0.09))
		await get_tree().process_frame
	await still("table_lantern")
	mark("table_lantern", a)
	h.close()
	town.sights.play("crane", 1)
	h.visible = true
	g = h._page
	g.hook = float(g.parts[0]["lie"].x)
	g.angle = 0.0
	g.drop()
	await seen("table_crane", 6.0)


func s_calendar() -> void:
	await when(14, 1300.0)
	const Mem := preload("res://scripts/memories.gd")
	Mem.keep(["You saved it.", "Zapis zrobiony przez ciebie."], false)
	h.visible = true
	h.open("calendar")
	await seen("calendar", 5.0)
	h.close()
	h.open("now")
	await seen("now", 4.0)
	h.close()
	l.told.erase("how_all")
	l._tomorrow()
	await seen("tomorrow", 4.0)


func s_clothes() -> void:
	await when(14, 700.0)
	town.wardrobe._all()["own"] = ["rain", "sport", "fan", "silesia", "krakow", "mountain", "hussar"]
	h.visible = true
	h.open("wear")
	await seen("clothes", 6.0)
	h.close()
	l.home.assign(l.Foods.ready())
	h.refresh()
	h.open("shelves") if h.has_method("_shelves") else null
	await wait(0.2)


func s_horse() -> void:
	await when(14, 660.0)
	var N: Node3D = town.ranch
	N.start(3, [["jump", 2, 4, 0], ["bales", 5, 4, 0], ["barrel", 7, 3, 0], ["poles", 5, 1, 0], ["water", 3, 1, 0], ["jump", 1, 2, 1]])
	await stand(N.horse.global_position + Vector3(1.6, 0, 0.6), N.horse.global_position)
	N.use("mount")
	w.place(N.cell(0, 5) + Vector3.UP * 0.1, -PI * 0.5)
	h.visible = true
	_ride()
	await wait(0.5)
	await film("horse_play", 16.0)


func s_train() -> void:
	await when(14, 660.0)
	town.rails.game("train", 1)
	h.visible = true
	var g: Control = h._page
	g.set("inside", true)
	var a := now_()
	var t := 0.0
	while t < 16.0 and not g.over:
		t += 1.0 / 30.0
		g.hands = signf(g.auto()) if absf(g.auto()) > 0.25 else 0.0
		await get_tree().process_frame
	await still("train_play")
	mark("train_play", a)


func s_hide() -> void:
	await when(21, 1020.0)
	var C: Node3D = town.castle
	C.start(1)
	C.here_ = 3
	C.lady.global_position = C._spot(3)
	C._look_t = -99.0
	await stand(Vector3(-31.8, C.Y, 7.0), C.lady.global_position)
	var a := now_()
	await stroll(C.lady.global_position, 2.0, 2.2)
	await wait(1.6)
	await still("hide_play")
	mark("hide_play", a)
	C.stop()
