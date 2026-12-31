extends "res://tests/play6.gd"
## The game, filmed (asked, 31 December 2026: a highlight video, a longer one, one about building it): tests/film.sh. Every shot says on which picture it begins and ends ("FILM name from to").
##   --test=film --film=rynek,flat,... [--map=east] [--peek: one still from the middle of each instead -> shots/film_<name>.jpg]
## A square window is filmed so that its middle 16:9 looks as it does in the game: one film for both the wide and the tall video.

var _cam: Camera3D
var _fovs := {}                                                   # camera -> as the game wants it
var _name := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 2000
	w = town.walker
	l = town.life
	h = town.hud
	Profile.data["life"] = {"day": 1, "money": 60, "told": {"letter": true, "rules": true, "how_all": true, "camera": true}}
	l._load()
	l.been.assign(preload("res://scripts/data/places.gd").LIST.map(func(q: Array) -> String: return q[1][0]))
	_cam = Camera3D.new()
	_cam.far = 3000.0
	_cam.near = 0.05
	town.add_child(_cam)
	var first := Before.new()
	first.of = self
	first.process_mode = Node.PROCESS_MODE_ALWAYS
	first.process_priority = -2000
	add_child(first)
	if not Settings.has_arg("peek"):
		Settings.choose("ultra")
		get_tree().root.content_scale_factor = 1.2          # (the screen as it is at 1600 by 900)
		get_tree().root.scaling_3d_scale = 1.0
		get_tree().root.msaa_3d = Viewport.MSAA_4X
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), true)
	while not town.ways.ready_:
		await wait(0.1)
	await wait(1.0)
	for n: String in str(Settings.arg("film")).split(","):
		await call("s_" + n)
		while h.page != "":
			h.close()
			await get_tree().process_frame
	print("RESULT ALL GOOD")
	get_tree().quit()


## Before anybody moves: every camera as the game left it (some go gently from one angle to another)
class Before extends Node:
	var of: Node
	func _process(_dt: float) -> void:
		var c := get_viewport().get_camera_3d()
		if of._fovs.has(c):
			c.fov = of._fovs[c]


func _process(_dt: float) -> void:
	var c := get_viewport().get_camera_3d()
	var s := get_viewport().get_visible_rect().size
	if c == null or s.x > s.y * 1.1:
		return
	_fovs[c] = c.fov
	c.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(c.fov) * 0.5) * 16.0 / 9.0))


## One shot: say so, wait, say so again
func film(nm: String, secs: float) -> void:
	h._tell_t = 0.0
	h._tell.visible = false
	var a := Engine.get_process_frames()
	if Settings.has_arg("peek"):
		await wait(minf(secs * 0.5, 2.5))
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/film_%s.jpg" % nm, 0.88)
		return
	await wait(secs)
	print("FILM %s %d %d" % [nm, a, Engine.get_process_frames()])


## The camera by itself, from one place to another, looking from one thing to another; the walker comes along underneath, for the grass and the people
func glide(nm: String, secs: float, a: Vector3, b: Vector3, at_a: Vector3, at_b: Vector3, fov := 52.0) -> void:
	w.frozen = true
	h.visible = false
	w.hands.visible = false
	for who: String in l.folk:
		for c in l.folk[who].get_children():
			if c is Label3D:
				c.visible = false
	_cam.fov = fov
	_cam.current = true
	_move(secs, a, b, at_a, at_b)
	await wait(0.6)                                                 # (whatever has to turn up, turns up)
	_go = true
	await film(nm, secs)
	_go = false


var _go := false
func _move(secs: float, a: Vector3, b: Vector3, at_a: Vector3, at_b: Vector3) -> void:
	var t := 0.0
	while is_inside_tree() and t < secs:
		var k := t / secs
		k = lerpf(k, smoothstep(0.0, 1.0, k), 0.5)
		_cam.global_position = a.lerp(b, k)
		_cam.look_at(at_a.lerp(at_b, k), Vector3.UP)
		w.global_position = Vector3(_cam.global_position.x, minf(_cam.global_position.y - 1.6, town.floor_at(_cam.global_position.x, _cam.global_position.z) + 0.1), _cam.global_position.z)
		await get_tree().process_frame
		if _go:
			t += 1.0 / 30.0


func on(x: float, z: float, up: float) -> Vector3:
	return Vector3(x, town.floor_at(x, z) + up, z)


## Which of the thirty dates, and what time
func when(slot: int, minute: float) -> void:
	l.day += 1
	l.Year.base = [l.day, slot, 0]
	l.minute = minute
	l.paint_sky()
	town.feasts._day = -1
	await wait(1.2)
	while h.page != "":
		h.close()
		await get_tree().process_frame


## A page with its own camera, without its words
func bare() -> void:
	h.visible = false


# ------------------------------------------------------------------ the town
func _rynek(nm: String) -> void:
	await glide(nm, 4.0, on(-11, 56, 4.4), on(-6.5, 43, 4.0), on(-1, 0, 8.0), on(0, -10, 8.0), 60.0)

func s_rynek() -> void:
	for q: Array in [["winter", 4, 640.0], ["spring", 8, 640.0], ["summer", 14, 640.0], ["autumn", 21, 640.0]]:
		await when(q[1], q[2])
		await _rynek("rynek_" + q[0])
		await glide("pond_" + q[0], 4.0, on(-201, 765, 2.2), on(-207, 762, 2.6), on(-262, 800, 3), on(-270, 790, 3), 60.0)

func s_sights() -> void:
	await when(14, 620.0)
	await glide("over_rynek", 5.0, on(-60, 110, 42), on(-34, 74, 30), on(0, 10, 4), on(4, -10, 4), 55.0)
	await glide("castle", 5.0, on(24, -398, 3.0), on(36, -386, 3.4), on(62, -430, 7), on(52, -440, 8), 66.0)
	await glide("bridge", 4.5, on(120, -215, 20), on(140, -236, 24), on(215, -330, 0), on(215, -330, 0), 55.0)
	await glide("tower", 4.5, on(27.5, 327, 1.8), on(27, 321, 2.0), on(12, 316, 7), on(12, 316, 11), 70.0)
	await glide("church", 4.5, on(1, 88, 2.0), on(4, 97, 2.2), on(40, 108, 14), on(40, 108, 24), 60.0)
	await glide("park", 4.5, on(-201, 765, 2.2), on(-207, 762, 2.6), on(-262, 800, 3), on(-270, 790, 3), 60.0)
	await glide("station", 4.5, on(376, 252, 3.0), on(384, 246, 2.6), on(410, 226, 4), on(412, 232, 5), 62.0)

func s_playground() -> void:
	await when(14, 660.0)
	var P: Node3D = town.playground
	await glide("yard", 6.0, P.w(Vector2(-13.2, 4.6), 1.7), P.w(Vector2(-9.4, -5.6), 1.9), P.w(Vector2(0, 0), 1.0), P.w(Vector2(1, -1), 1.0), 62.0)
	await glide("yard2", 5.0, P.w(Vector2(4.4, 6.0), 1.5), P.w(Vector2(4.0, 1.8), 1.8), P.w(Vector2(8.4, -3.0), 1.4), P.w(Vector2(8.4, -3.0), 1.6), 58.0)
	P.game("ride", 1, "swing")
	h._page.angle = 0.9
	await get_tree().process_frame
	bare()
	await film("swing", 5.0)
	h.close()
	P.which = 2
	P.game("ride", 1, "slide")
	bare()
	await wait(2.0)
	h._page._go()
	await film("slide", 2.0)
	await wait(1.0)
	P.game("ride", 1, "spin")
	bare()
	P.spinning = 2.6
	await film("spin", 3.0)
	h.close()
	P.game("klasy", 1)
	bare()
	var g: Control = h._page
	g._stone.position = P.loc(P.square(3), 0.02)
	g.phase = "hop"
	_hops(g)
	await film("klasy", 4.0)
	h.close()

func _hops(g: Control) -> void:
	for i in 12:
		await wait(0.5)
		if is_instance_valid(g) and g.phase == "hop":
			g.press(g.need())

func s_flat() -> void:
	await when(4, 640.0)
	var f: Node3D = town.flat
	for q: Array in [["flat_empty", []], ["flat_full", l.Foods.ready()]]:
		l.home.assign(q[1])
		if q[0] == "flat_full":
			for id: String in ["vase", "armchair", "clock", "aquarium", "rug", "train", "plates", "cuckoo", "gramophone", "books", "teapot", "lamp"]:
				town.decor.get_it(id)
		h.refresh()
		f.refresh() if f.has_method("refresh") else null
		await wait(0.6)
		if q[0] == "flat_full":
			await glide("shelves", 4.5, f.to_global(Vector3(-0.6 * f.s, 1.55, -4.6)), f.to_global(Vector3(0.9 * f.s, 1.5, -4.6)), f.to_global(Vector3(-1.4 * f.s, 1.25, -8.0)), f.to_global(Vector3(0.6 * f.s, 1.25, -8.0)), 50.0)
		await glide(q[0], 5.0, f.to_global(Vector3(2.5 * f.s, 1.75, -1.2)), f.to_global(Vector3(1.5 * f.s, 1.70, -1.9)), f.to_global(Vector3(-2.4 * f.s, 1.05, -5.4)), f.to_global(Vector3(-2.6 * f.s, 1.10, -4.6)), 62.0)

# ------------------------------------------------------------------ the feasts
func _feast(id: String, minute: float) -> void:
	await when(1 + l.Year.DAYS.find_custom(func(q: Array) -> bool: return q[3] == id), minute)

func s_fireworks() -> void:
	await _feast("newyear", 1430.0)
	town.feasts._show_fireworks()
	bare()
	await wait(1.0)
	while h._page.count > 0:
		h._page.press_()
	await wait(1.6)
	await film("fireworks", 9.0)

func s_parade() -> void:
	await _feast("parade", 690.0)
	l.told["street"] = {"heniek": 5, "rudi": 5}
	town.feasts._show_parade()
	bare()
	await film("parade", 62.0 if not Settings.has_arg("peek") else 4.0)
	for i in 6 if Settings.has_arg("peek") else 0:
		h._page.t = 9.0 * (i + 1)
		await film("parade%d" % i, 1.0)

func s_supper() -> void:
	await _feast("eve", 1050.0)
	l.told["feast"] = {"id": "eve", "day": l.day, "step": 4, "left": []}
	town.feasts._show_supper()
	bare()
	await wait(0.8)
	await film("supper", 6.0)

func s_balloon() -> void:
	await when(14, 1000.0)
	town.stars.fly()
	bare()
	var g: Control = h._page
	g.set_process(true)
	await wait(0.4)
	await film("balloon", 16.0)

# ------------------------------------------------------------------ games
func s_pool() -> void:
	await when(14, 700.0)
	town.lido.game("slide", 4)
	bare()
	var g: Control = h._page
	while g.phase == "light":
		g.lean = 0.0
		await get_tree().process_frame
		if g.phase == "light" and g.get("clock") != null and g.clock > 6.0:
			break
	await wait(0.3)
	if g.has_method("_go"):
		g._go()
	_lean(g)
	await film("waterslide", 8.0)

func _lean(g: Control) -> void:
	await key(KEY_SPACE)
	while is_instance_valid(g) and not g.over:
		g.lean = g._best(g.me)
		await get_tree().process_frame

func s_snowpool() -> void:
	await when(4, 700.0)
	var A: Node3D = town.aqua
	await glide("snowpool", 5.0, A.at(4.2, 1.9, -47.4), A.at(-1.6, 1.8, -47.0), A.at(0.4, 0.3, -41.0), A.at(0.6, 0.6, -39.0), 62.0)
	await glide("aquahall", 5.0, A.at(-2.4, 1.9, -8.4), A.at(-1.2, 1.8, -10.6), A.at(3.0, 0.4, -24.0), A.at(4.0, 0.4, -26.0), 66.0)

func s_tale() -> void:
	await when(14, 640.0)
	town.theatre.play(1)
	bare()
	await film("puppets", 6.0)

func s_crane() -> void:
	await when(8, 640.0)
	town.sights.play("crane", 3)
	bare()
	var g: Control = h._page
	g.hook = float(g.parts[0]["lie"].x)
	g.angle = 0.0
	g.drop()
	await film("crane", 6.0)

func s_lantern() -> void:
	await when(21, 1150.0)
	town.walls.game("tower", 1)
	bare()
	var g: Control = h._page
	g.where = g.size * Vector2(0.42, 0.45)
	await film("lantern", 4.0)

func s_walenty() -> void:
	await when(14, 690.0)
	var p: Vector3 = l.folk["walenty"].global_position
	var d: Vector3 = -l.folk["walenty"].global_basis.z
	await glide("walenty", 5.0, p + d * 3.4 + Vector3(0.9, 1.35, 0), p + d * 2.5 + Vector3(0.3, 1.4, 0), p + Vector3.UP * 1.15, p + Vector3.UP * 1.2, 45.0)

func s_people() -> void:
	await when(14, 690.0)
	for who: String in ["ola", "zofia", "bronia", "kuba", "zuzia", "krysia"]:
		if not l.folk.has(who):
			continue
		var f: Node3D = l.folk[who]
		var p := f.global_position
		var d := -f.global_basis.z
		var up := 1.02 if who == "zuzia" else 1.52
		await glide("who_" + who, 2.6, p + d * 1.9 + f.global_basis.x * 0.5 + Vector3.UP * up, p + d * 1.55 + f.global_basis.x * 0.2 + Vector3.UP * up, p + Vector3.UP * (up - 0.08), p + Vector3.UP * (up - 0.04), 40.0)

func s_car() -> void:
	await when(14, 700.0)
	l.told["maluch"] = true
	var c: Node3D = town.maluch.car
	w.frozen = false
	c.global_position = on(-60, 44, 0.0)
	c.rotation.y = 1.3
	await wait(0.4)
	await glide("maluch", 4.0, c.global_position + Vector3(-3.6, 1.2, -3.0), c.global_position + Vector3(-2.2, 1.1, -3.6), c.global_position + Vector3.UP * 0.6, c.global_position + Vector3.UP * 0.7, 48.0)

func s_night() -> void:
	await when(14, 1330.0)
	await glide("night", 5.0, on(-9, 52, 2.2), on(-5.5, 40, 2.6), on(-1, 0, 9.0), on(0, -10, 8.0), 60.0)

# ------------------------------------------------------------------ out of town
func s_east() -> void:
	await when(14, 660.0)
	var N: Node3D = town.ranch
	N.start(3, [["jump", 2, 4, 0], ["bales", 5, 4, 0], ["barrel", 7, 3, 0], ["poles", 5, 1, 0], ["water", 3, 1, 0], ["jump", 1, 2, 1]])
	await wait(0.4)
	N.use("mount")
	w.frozen = false
	w.place(N.cell(0, 5) + Vector3.UP * 0.1, -PI * 0.5)
	bare()
	_ride()
	await wait(1.0)
	await film("horse", 14.0)
	N.use("mount") if w.ride == "horse" else null
	if town.bison and town.bison.herd.size() > 0:
		var a: Node3D = town.bison.herd[0]
		await glide("bison", 4.5, a.global_position + Vector3(5.2, 1.5, 3.6), a.global_position + Vector3(4.2, 1.5, 4.2), a.global_position + Vector3.UP * 0.8, a.global_position + Vector3.UP * 0.9, 45.0)
	await glide("maze", 5.0, on(440, -1905, 26), on(462, -1910, 22), on(490, -1935, 0), on(490, -1935, 0), 55.0)
	await glide("dam", 5.0, on(-1150, 1590, 34), on(-1110, 1584, 28), on(-900, 1650, 2), on(-860, 1650, 2), 58.0)

func _ride() -> void:
	set_meta("riding", true)
	await _ride_it()

func s_north() -> void:
	await when(14, 660.0)
	town.rails.game("train", 1)
	bare()
	var g: Control = h._page
	g.self_ = true
	g.inside = false
	g.s = 40.0
	g.v = 7.0
	while g.next < g.plan.size() and float(g.plan[g.next][1]) < g.s:
		g.next += 1
	await wait(0.4)
	await film("train", 6.0)
	g.inside = true
	await wait(0.3)
	await film("traincab", 5.0)
	h.close()
	town.reserve.game("hide", 1)
	bare()
	g = h._page
	for q: Array in g.here_:
		if q[0] == g.kind_():
			var d: Vector3 = q[1].global_position - g._eye
			g.yaw = atan2(d.x, d.z)
			g.pitch = atan2(d.y + 0.3, Vector2(d.x, d.z).length())
	await wait(0.6)
	await film("heron", 4.0)
	h.close()
	town.reserve.game("oak")
	bare()
	await wait(1.2)
	h._page.answer(3)
	await film("oak", 8.0)

func s_south() -> void:
	await when(21, 1020.0)
	var C: Node3D = town.castle
	await glide("tworkow", 5.0, on(16, 74, 4), on(8, 62, 3), on(0, 0, 10), on(0, 0, 12), 58.0)
	C.start(1)
	C.here_ = 3
	C.lady.global_position = C._spot(3)
	C._look_t = -99.0
	var p: Vector3 = C.lady.global_position + Vector3.UP * 1.3
	await glide("lady", 5.0, Vector3(-31.6, C.Y + 1.6, 10.6), Vector3(-31.0, C.Y + 1.6, 12.0), p, p, 50.0)
	C.stop()


func s_mummy() -> void:
	await when(14, 660.0)
	var M: Node3D = town.museum
	await glide("mummy", 4.0, M.at(-12.4, 1.75, -1.2), M.at(-12.8, 1.7, -2.4), M.at(-14.6, 0.95, -4.9), M.at(-14.6, 0.95, -4.9), 60.0)
	await glide("mummy2", 4.0, M.at(-14.6, 1.75, -1.4), M.at(-14.6, 1.7, -2.4), M.at(-14.6, 0.9, -5.0), M.at(-14.6, 0.9, -5.0), 60.0)
