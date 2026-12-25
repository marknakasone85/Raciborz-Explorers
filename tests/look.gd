extends Node
## Pictures of the flat and of every screen (--test=look [--only=flat,empty,hours,pages], a window) -> shots/look_*.jpg
var town: Node3D
var only: PackedStringArray


func _ready() -> void:
	only = Settings.arg("only", "empty,flat,pages,hours").split(",")
	await get_tree().create_timer(1.5).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	l.set_process(false)
	l.minute = float(Settings.arg("minute", "600"))
	l.paint_sky()
	town.hud._tell_t = 0.0
	if "empty" in only:
		town.hud.refresh()
		await shot("empty", Vector3(0.0, 1.6, 1.0), 0.0, -6.0)
	l.home = l.Foods.ready().slice(0, int(Settings.arg("foods", "12")))
	town.hud.refresh()
	if "flat" in only:
		town.hud.visible = false
		l.stars = {"krysia": 3, "walenty": 3, "bolek": 3}
		town.flat.fill(l.home)
		await shot("in", Vector3(1.6, 1.62, 0.9), 14.0, -7.0)
		await shot("shelf", Vector3(1.6, 1.5, 5.0), -90.0, -6.0)
		await shot("shelf2", Vector3(3.3, 1.45, 4.0), -90.0, -8.0)
		await shot("kitchen", Vector3(0.4, 1.6, 7.0), 0.0, -9.0)
		await shot("bed", Vector3(0.6, 1.7, 4.4), 122.0, -14.0)
		await shot("back", Vector3(0.0, 1.7, 9.2), 180.0, -8.0)
		town.hud.visible = true
	if "title" in only:                                       # the first screen's picture (then: cp shots/look_title.jpg art/title.jpg, and --import)
		await _title()
	if "hours" in only:
		for m: int in [345, 450, 780, 1170, 1240, 1310]:
			l.minute = m
			l.paint_sky()
			l._street_lamps()
			town.walker.look_from(Vector3(-6, town.floor_at(-6, 44) + 1.6, 44), 0.15, 0.06)
			await snap("hour_%d" % m)
	if "pages" in only:
		l.minute = 600
		l.paint_sky()
		town.walker.frozen = false
		town.walker.place(town.flat.start(), town.flat.start_way())
		l.home = ["flour", "roll"]
		l.bag = ["eggs", "ryebread", "milk"]
		town.hud.refresh()
		await get_tree().create_timer(0.6).timeout
		await snap("hud")
		for p: String in ["now", "map", "bag", "menu", "settings"]:
			town.hud.open(p)
			await snap("page_" + p)
			town.hud.close()
		town.hud.open("map")
		town.hud._page.choose(6)
		await snap("page_map2")
		town.hud.close()
		town.hud.open("shop", "bakery")
		await snap("page_shop")
		town.hud._choose("bakery", "ryebread" if false else "roll")
		await snap("page_shop2")
		town.hud.close()
		town.hud._show_food(["ryebread"], false)
		await snap("page_food")
		town.hud._then = Callable()
		town.hud.close()
		l.read_letter()
		await snap("page_letter")
		town.hud.close()
		town.walker.place(l.folk["ola"].global_position + Vector3(0.4, 0.1, 2.0), 0.2)
		await get_tree().create_timer(0.6).timeout
		l._talk("ola")
		await snap("say")
	if "wood" in only:
		await _wood()
	if "camera" in only:
		await _camera()
	if "lido" in only:
		await _lido()
	if "arms" in only:
		town.life.told["rules"] = true
		town.lido.game("swim", 2)
		var g: Control = town.hud._page
		g.clock = -0.1
		for i in 6:
			await get_tree().create_timer(0.18).timeout
			if i == 1:
				g.stroke(0)
			if i == 4:
				g.stroke(1)
			await snap("a_%d" % i)
		town.hud.close()
		town.lido.game("slide", 1)
		g = town.hud._page
		g.green_at = 0.1
		await get_tree().create_timer(0.3).timeout
		g._go()
		g.lean = 0.0
		await get_tree().create_timer(1.6).timeout
		await snap("a_slide")
		town.hud.close()
	if "how" in only:
		for id: String in ["slide1", "swim", "surf3", "zoo2", "camera"]:
			town.hud.how(id, func() -> void: pass, true)
			await snap("h_" + id)
			town.hud.close()
		town.hud.open("friends")
		await snap("h_friends")
		town.hud.close()
	if "party" in only:
		await _party()
	if "five" in only:
		await _five()
	if "close" in only:
		await _close()
	if "water" in only:
		await _water()
	if "beasts" in only:
		await _beasts()
	if "two" in only:
		await _two()
	print("RESULT ALL GOOD")
	get_tree().quit()


## The Rynek with the column, and a table full of good things (asked)
func _title() -> void:
	var l: Node = town.life
	l.minute = 1035
	l.paint_sky()
	town.hud.visible = false
	var x := -4.6
	var z := 29.5
	var y: float = town.floor_at(x, z)
	town.walker.look_from(Vector3(x, y + 1.55, z), deg_to_rad(4.0), deg_to_rad(7.0))
	town.walker.cam.fov = 58.0
	var t := Node3D.new()
	add_child(t)
	t.global_position = Vector3(x + 0.62, y, z - 1.72)
	t.rotation.y = -0.16
	var K := load("res://scripts/kit.gd")
	var k = K.new()
	k.box(Vector3(0, 0.93, 0), Vector3(1.75, 0.05, 0.86), Color(0.72, 0.52, 0.32), K.WOOD, 0.014)
	k.box(Vector3(0, 0.982, 0), Vector3(1.60, 0.004, 0.80), Color(0.97, 0.96, 0.93), K.CLOTH, 0.001)
	for e: float in [-1.0, 1.0]:
		k.box(Vector3(0, 0.9865, e * 0.36), Vector3(1.60, 0.002, 0.035), Color(0.82, 0.16, 0.16), K.CLOTH, 0.0008)
		k.box(Vector3(e * 0.76, 0.9865, 0), Vector3(0.035, 0.002, 0.80), Color(0.82, 0.16, 0.16), K.CLOTH, 0.0008)
	k.put(t)
	var Food := load("res://scripts/food.gd")
	for q: Array in [["pierogi", -0.30, 0.17, 1.7, 0.2], ["ryebread", 0.14, 0.02, 1.35, 0.5], ["linden", -0.58, -0.10, 1.35, 0.35], ["roll", 0.48, 0.18, 1.25, 0.0], ["milk", 0.02, -0.26, 1.3, 0.1], ["chicken", 0.56, -0.17, 1.3, 0.4],
			["krowki", -0.66, 0.26, 1.0, 0.0], ["twarog", -0.27, -0.22, 1.1, 0.0], ["eggs", 0.13, 0.31, 1.0, -0.2]]:
		var m: Node3D = Food.model(q[0])
		m.position = Vector3(q[1], 0.986, q[2])
		m.scale = Vector3.ONE * float(q[3])
		m.rotation.y = q[4]
		t.add_child(m)
	await snap("title")


func shot(nm: String, p: Vector3, yaw: float, pitch: float) -> void:
	var f: Node3D = town.flat
	town.walker.look_from(f.to_global(Vector3(p.x * f.s, p.y, -p.z)), f.global_rotation.y + deg_to_rad(yaw) * f.s, deg_to_rad(pitch))
	await snap(nm)


func snap(nm: String) -> void:
	await get_tree().create_timer(0.7, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_%s.jpg" % nm, 0.9)


## Step two: what hangs in the flat, the bicycles, the golden trail, Pan Walenty and Figa, Pan Bolek and the board
func _two() -> void:
	var l: Node = town.life
	var w: CharacterBody3D = town.walker
	l.minute = 650
	l.paint_sky()
	town.hud.visible = false
	await shot("t_wall", Vector3(0.1, 1.6, 3.0), 180.0, 8.0)
	await shot("t_flag", Vector3(0.0, 1.6, 6.6), 0.0, 14.0)
	var f: Node3D = l.folk["walenty"]
	var out: Vector3 = -f.global_basis.z
	w.look_from(f.global_position + out * 3.4 + Vector3.UP * 1.5, atan2(out.x, out.z), -0.12)
	l.figa.dance(0.9)
	await snap("t_walenty")
	w.look_from(f.global_position + out * 1.5 + out.cross(Vector3.UP) * -0.75 + Vector3.UP * 1.0, atan2(out.x, out.z), -0.15)
	await snap("t_figa")
	var b: Node3D = l.folk["bolek"]
	out = -b.global_basis.z
	w.look_from(b.global_position + out * 2.6 + out.cross(Vector3.UP) * 1.0 + Vector3.UP * 1.6, atan2(out.x, out.z) + 0.35, -0.24)
	await snap("t_bolek")
	w.frozen = false
	w.place(town.bikes.stands()[0][1] + Vector3(1.9, 0.2, 2.6), 0.6)
	await get_tree().create_timer(0.4).timeout
	await snap("t_rack")
	l.set_process(true)
	town.hud.visible = true
	w.place(town.bikes.stands()[0][1] + Vector3.UP * 0.2, 0.0)
	await get_tree().create_timer(0.4).timeout
	town.bikes.get_on("rack")
	w.place(Vector3(-4, town.floor_at(-4, 40) + 0.2, 40), -2.4)
	l.round_ = ["renata"]
	l.warm = 60.0
	l.warm_all = 90.0
	town.hud.refresh()
	l._lead_on()
	w.auto = Vector2(0, 1)
	await get_tree().create_timer(1.3).timeout
	town.hud._tell_t = 0.0
	await snap("t_ride")
	w.auto = Vector2.INF
	w.speed = 0.0
	l.round_ = []
	town.bikes.get_off()
	w.place(f.global_position - f.global_basis.z * 2.2 + Vector3.UP * 0.2, atan2(-f.global_basis.z.x, -f.global_basis.z.z))
	await get_tree().create_timer(0.4).timeout
	l._talk("walenty")
	await snap("t_tunes")
	var g: Control = town.hud._page
	g.begin(1)
	for i in 60:
		await get_tree().create_timer(0.1).timeout
		for q: Array in g.balls:
			if q[3] == 0 and absf(q[0] - g.now) < 0.12:
				g.press(q[1])
	await snap("t_play")
	town.hud.close()
	l._talk("bolek")
	await get_tree().create_timer(0.8).timeout
	g = town.hud._page
	g.pick(12)
	await snap("t_chess")
	g.pick(28)
	await get_tree().create_timer(1.6).timeout
	g.help()
	await snap("t_chess2")
	town.hud.close()
	town.hud.open("friends")
	await snap("t_friends")
	town.hud.close()


func _see(from: Vector3, at: Vector3, nm: String, tall := 1.6) -> void:
	var y: float = town.floor_at(from.x, from.z) + tall
	var d := at - Vector3(from.x, y, from.z)
	town.walker.look_from(Vector3(from.x, y, from.z), atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
	town.life._eyes(9.0)
	await snap(nm)


## Step three in the arboretum (--map=east)
func _wood() -> void:
	var l: Node = town.life
	var f: Node3D = town.forest
	var w: CharacterBody3D = town.walker
	l.minute = 700
	l.paint_sky()
	town.hud.visible = false
	var g := func(x: float, z: float, up := 0.6) -> Vector3: return f.ground(x, z) + Vector3.UP * up
	await _see(Vector3(405, 0, -1628), g.call(428, -1650), "w_zoo", 3.4)
	await _see(Vector3(436, 0, -1629), g.call(415, -1652), "w_zoo2", 5.0)
	await _see(Vector3(414.5, 0, -1635.5), g.call(410.5, -1639, 1.1), "w_machine")
	await _see(Vector3(409.5, 0, -1646.3), g.call(409.5, -1650.5, 0.3), "w_hutch", 1.3)
	l.pocket["feed"] = 5
	w.frozen = false
	w.place(f.ground(420, -1642) + Vector3.UP * 0.2, -1.2)
	await get_tree().create_timer(4.0).timeout
	town.hud.visible = true
	l._look_round()
	await snap("w_feed")
	town.hud.visible = false
	await _see(Vector3(449.5, 0, -1669), g.call(452, -1672, 1.2), "w_hela")
	for k: String in ["cep", "fly", "chanterelle", "bay"]:
		for c: Array in f.caps:
			if c[0] == k:
				await _see(c[1] + Vector3(0.7, 0, 0.9), c[1] + Vector3(0, 0.1, 0), "w_cap_" + k, 0.75)
				break
	for q: Array in f.PATCHES:
		await _see(Vector3(q[1].x + 1.6, 0, q[1].y + 1.8), g.call(q[1].x, q[1].y, 0.3), "w_" + q[0], 1.5)
	f.maze(1)
	town.hud._tell_t = 0.0
	await _see(Vector3(466, 0, -1913), g.call(474, -1912, 1.2), "w_maze")
	await _see(Vector3(503.5, 0, -1914.6), g.call(500, -1916, 1.2), "w_stone")
	f._maze_over()
	town.hud.visible = true
	f.basket = ["bay", "fly", "cep", "chanterelle", "bitter"]
	town.hud.play(load("res://scripts/mushroom_game.gd").new())
	await snap("w_page_cap")
	town.hud._page.choose(true)
	await snap("w_page_cap2")
	town.hud.close()
	town.hud.play(load("res://scripts/quiz_game.gd").new())
	await snap("w_page_quiz")
	town.hud.close()
	l.seen = {"goat": 1, "sheep": 1, "pony": 1, "peacock": 1, "pigeon": 1, "hedgehog": 1}
	town.hud.open("book")
	town.hud._book("peacock")
	await snap("w_page_book")
	town.hud.close()


## Step three in the town: birds, hedgehogs, strays, the bus
func _beasts() -> void:
	var l: Node = town.life
	var c: Node3D = town.critters
	var w: CharacterBody3D = town.walker
	l.minute = 640
	l.paint_sky()
	town.hud.visible = false
	var y := func(p: Vector2, up := 0.3) -> Vector3: return Vector3(p.x, town.floor_at(p.x, p.y) + up, p.y)
	await _see(Vector3(c.PIGEONS.x - 4.5, 0, c.PIGEONS.y + 3.5), y.call(c.PIGEONS), "b_pigeons", 1.3)
	await _see(Vector3(-184, 0, 770), Vector3(-204, 4.6, 776), "b_ducks", 1.6)
	await _see(Vector3(-181, 0, 768.4), y.call(Vector2(-178.5, 764), 1.1), "b_lila")
	await _see(Vector3(-32, 0, 240.5), y.call(Vector2(-35.5, 239), 1.1), "b_magda")
	for s: Array in c.strays:
		await _see(Vector3(s[2][0] + 1.5, 0, s[2][1] + 1.7), s[0].global_position + Vector3(0, 0.3, 0), "b_stray%d" % s[1], 1.2)
	for a: Node3D in c.beasts:
		if a.kind == "heron":
			await _see(a.global_position + Vector3(-3.0, 0, 2.5), a.global_position + Vector3(0, 0.6, 0), "b_heron", 1.5)
			break
	c._house(c.CORNERS[0])
	l.minute = 1240
	l.paint_sky()
	c._night()
	await _see(Vector3(c.CORNERS[0].x + 1.0, 0, c.CORNERS[0].y - 1.9), y.call(c.CORNERS[0], 0.2), "b_house", 1.0)
	for h: Node3D in c.hogs:
		await _see(h.global_position + Vector3(0.5, 0, 0.6), h.global_position + Vector3(0, 0.06, 0), "b_hog", 0.45)
		break
	l.minute = 700
	l.paint_sky()
	town.hud.visible = true
	w.frozen = false
	w.place(town.bus.front(town.bus.nearest(town.head["stops"], -6, 44)) + Vector3.UP * 0.2, 0.0)
	await get_tree().create_timer(0.5).timeout
	town.hud.open("bus")
	await snap("b_page_bus")
	town.hud.close()
	town.bus.ride(town.bus.TO[2])
	await get_tree().create_timer(4.5).timeout
	await snap("b_bus")
	var cam := Camera3D.new()                                     # and from outside
	add_child(cam)
	cam.global_position = town.bus._bus.global_transform * Vector3(-7.5, 2.4, -9.0)
	cam.look_at(town.bus._bus.global_position + Vector3.UP * 1.3)
	cam.current = true
	await snap("b_bus2")
	town.bus.arrive()
	town.hud.open("friends")
	await snap("b_page_friends")
	town.hud.close()
	l.told["dog"] = true
	town.flat.fill(l.home)
	town.hud.visible = false
	await shot("b_dog", Vector3(0.2, 1.4, 5.6), -40.0, -14.0)


## The camera, the album, Pan Edek's shop (either map)
func _take(from: Vector2, at: Vector3, nm: String, minute: float, z := 1.0, tall := 0.0) -> void:
	var w: CharacterBody3D = town.walker
	town.life.minute = minute
	town.life.paint_sky()
	w.frozen = false
	w.place(Vector3(from.x, town.floor_at(from.x, from.y) + tall + 0.05, from.y), 0.0)
	var d: Vector3 = at - w.cam.global_position
	w.rotation.y = atan2(-d.x, -d.z)
	w._pitch = atan2(d.y, Vector2(d.x, d.z).length())
	w.cam.rotation.x = w._pitch
	town.snaps.toggle()
	await get_tree().create_timer(0.5).timeout
	town.snaps.zoom = z
	town.snaps._fov()
	town.life._eyes(9.0)
	town.snaps.now = town.snaps.judge()
	await snap("c_finder_" + nm)
	await town.snaps.snap()
	await get_tree().create_timer(0.4).timeout
	await snap("c_shot_" + nm)
	print("PHOTO ", nm, " ", town.snaps.album[-1] if not town.snaps.album.is_empty() else {})
	town.snaps.lower()


func _camera() -> void:
	var l: Node = town.life
	l.told["camera"] = true
	town.hud.visible = true
	for a: Node3D in town.critters.beasts + (town.forest.beasts if town.forest else []):
		a.calm = true
	if town.map == "east":
		for a: Node3D in town.forest.beasts:
			if a.kind in ["pony", "goat", "peacock"] and not l.told.has("p" + a.kind):
				l.told["p" + a.kind] = true
				var p := a.global_position
				await _take(Vector2(p.x - 2.0, p.z + 2.4), p + Vector3(0, 0.5, 0), a.kind, 760.0 if a.kind != "goat" else 1165.0, 1.7)
		return
	var c: Node3D = town.critters
	for a: Node3D in c.beasts:
		if a.kind == "pigeon":
			await _take(Vector2(a.global_position.x - 1.6, a.global_position.z + 1.2), a.global_position + Vector3(0, 0.13, 0), "pigeon", 700.0, 3.0)
			break
	await _take(Vector2(-6, 44), Vector3(-6, 8, -30), "rynek", 1165.0)
	l.minute = 1165.0
	l.paint_sky()
	var sun: Vector3 = town.sun.global_basis.z
	await _take(Vector2(172, -262), Vector3(172, town.floor_at(172, -262) + 1.7, -262) + sun * 100.0 - Vector3.UP * 6.0, "sunset", 1165.0)
	c._night()
	l.minute = 1290.0
	l.paint_sky()
	c._night()
	await get_tree().create_timer(0.3).timeout
	c.hogs[0].calm = true
	await _take(Vector2(c.hogs[0].global_position.x + 0.9, c.hogs[0].global_position.z + 1.0), c.hogs[0].global_position + Vector3(0, 0.08, 0), "hog", 1290.0, 2.0)
	l.minute = 700.0
	l.paint_sky()
	town.snaps._day = l.day
	for q: Dictionary in town.snaps.album:
		town.snaps.hang(q["id"])
	town.hud.open("photos")
	await snap("c_page_shop")
	town.hud.open("album")
	town.hud.Photos.album(town.hud, 2)
	await snap("c_page_album")
	town.hud.close()
	town.hud.visible = false
	await shot("c_wall", Vector3(1.4 * town.flat.s, 1.6, 2.3), 90.0 * town.flat.s, -6.0)
	var p: Vector3 = town.rooms._counter("photo")
	town.walker.look_from(p + Vector3(1.6, 1.6, 0.4), PI * 0.5, -0.05)
	await snap("c_shop_in")
	town.walker.look_from(Vector3(-14, town.floor_at(-14, -20) + 1.6, -20), PI * 0.5 + 0.1, 0.05)
	await snap("c_shop_out")


## The pools (--only=lido: the place; --only=water: the games)
func _lido() -> void:
	var l: Node = town.life
	l.minute = 760
	l.paint_sky()
	town.hud.visible = false
	for q: Array in [["air", Vector3(-6, 0, -668), Vector3(-52, 4, -676), 22.0], ["air2", Vector3(-50, 0, -712), Vector3(-42, 4, -660), 19.0], ["gate", Vector3(-9, 0, -622), Vector3(-24, 5, -660), 1.7], ["big", Vector3(-20, 0, -646), Vector3(-45, 4.5, -678), 1.7], ["big2", Vector3(-49, 0, -668), Vector3(-26, 4.5, -650), 1.7],
			["rec", Vector3(-49.5, 0, -642.5), Vector3(-60, 4.4, -656), 1.7], ["slides", Vector3(-55, 0, -676), Vector3(-38, 8, -694), 1.7], ["tower", Vector3(-19, 0, -678), Vector3(-30, 9, -694), 1.7], ["red", Vector3(-79.5, 0, -704), Vector3(-52, 9, -713), 1.7], ["castle", Vector3(-63, 0, -683.5), Vector3(-74, 5.5, -692), 1.7],
			["wave", Vector3(-41, 0, -722.5), Vector3(-53, 5.4, -731), 1.7], ["kiosk", Vector3(-14, 0, -634), Vector3(-9, 5, -651), 1.7], ["people", Vector3(-18.4, 0, -667), Vector3(-20.4, 5.0, -664.4), 1.6], ["stop", Vector3(63, 0, -621), Vector3(68, 6.5, -627), 1.7]]:
		await _see(q[1], q[2], "p_" + q[0], q[3])
	var w: CharacterBody3D = town.walker
	w.frozen = false
	w.place(Vector3(-40, 2.6, -652.5), 0.9)
	await get_tree().create_timer(1.2).timeout
	town.hud.visible = true
	await snap("p_swim")


func _water() -> void:
	var L: Node3D = town.lido
	town.life.told["rules"] = true
	town.life.minute = 760
	town.life.paint_sky()
	town.walker.place(Vector3(-20, 4.0, -680), 0.0)
	for q: Array in [["slide", 1, 3.0], ["slide", 2, 4.0], ["slide", 3, 3.2], ["slide", 3, 6.5], ["slide", 4, 1.5], ["swim", 2, 5.0], ["swim", 2, 5.5], ["surf", 3, 7.0]]:
		L.game(q[0], q[1])
		var g: Control = town.hud._page
		if q[0] == "slide":
			g.green_at = 0.2
			await get_tree().create_timer(0.25).timeout
			if q[1] == 1:
				await snap("p_g_light")
			g._go()
			g.lean = 0.0
		elif q[0] == "swim":
			g.clock = -0.1
		else:
			g.clock = -0.1
			g.hand = Vector2.ZERO
		var t := 0.0
		while t < q[2] and is_instance_valid(g):
			await get_tree().process_frame
			t += get_process_delta_time()
			if q[0] == "slide":
				g.lean = g._best(g.me)
			elif q[0] == "swim" and roundi(g.clock / g.beat()) != g._beat_n and absf(g.clock - roundi(g.clock / g.beat()) * g.beat()) < 0.05:
				g.stroke(roundi(g.clock / g.beat()) % 2)
			elif q[0] == "surf" and t > q[2] - 0.4 and g.h <= 0.0:
				g.jump()
		await snap("p_g_%s%d_%d" % [q[0], q[1], int(q[2] * 10.0)])
		town.hud.close()
		await get_tree().create_timer(0.2).timeout


## The pools from very near: people, paving, slides, concrete (--only=close)
func _close() -> void:
	var L: Node3D = town.lido
	var l: Node = town.life
	l.minute = 700
	l.paint_sky()
	town.hud.visible = false
	var P := func(p: Vector3, d: Vector3, up: float, at_: float, nm: String) -> void:
		var from := p + d
		var y := p.y + up
		var a := Vector3(p.x - from.x, p.y + at_ - y, p.z - from.z)
		town.walker.look_from(Vector3(from.x, y, from.z), atan2(-a.x, -a.z), atan2(a.y, Vector2(a.x, a.z).length()))
		await snap(nm)
	town.walker.place(Vector3(-24, 4.0, -646), 0.0)
	for who: String in ["tomek", "nela", "igor", "hania"]:
		var f: Node3D = l.folk[who]
		await P.call(f.global_position, -f.global_basis.z * 1.5, 1.45, 1.15, "q_" + who)
	await P.call(l.folk["tomek"].global_position, l.folk["tomek"].global_basis.z * 1.7, 1.5, 1.1, "q_back")
	var i := 0
	for b: Array in L._bathers:
		i += 1
		if i in [1, 2, 4, 7]:
			var n: Node3D = b[0]
			await P.call(Vector3(n.global_position.x, L.W, n.global_position.z), -n.global_basis.z * 1.7 + n.global_basis.x * (0.4 if i != 7 else 1.6), 0.75 if i != 7 else 1.2, 0.12, "q_bather%d" % i)
	await P.call(Vector3(-48.5, 3.9, -654), Vector3(1.0, 0, 1.2), 1.5, 0.0, "q_paving")
	await P.call(L.along("blue", 8.0).origin, Vector3(-1.5, 0, 3.0), 1.3, 0.2, "q_chute")
	await P.call(Vector3(-31.0, 5.2, -713), Vector3(3.0, 0, 3.2), 0.6, 0.4, "q_concrete")
	await P.call(Vector3(-36, 5.0, -640.6), Vector3(1.0, 0, -4.0), 0.6, 0.3, "q_building")


## Step five: the science centre (the town's map) or the dam (--map=east), and their puzzles
func _five() -> void:
	var l: Node = town.life
	l.minute = 700
	l.paint_sky()
	var w: CharacterBody3D = town.walker
	var g := func(which: String, lv: int, theme: String, nm: String, secs := 1.0) -> void:
		var p: Control = load("res://scripts/%s_game.gd" % which).new()
		p.level = lv
		if theme != "":
			p.theme_ = theme
		town.hud.play(p, true)
		if which == "birds":
			await get_tree().process_frame
			p.clock = 1.2
			secs = 0.1
		elif which == "flood":
			await get_tree().process_frame
			p.fill = 0.55
			p.clock = 22.0
		elif which == "react":
			await get_tree().process_frame
			p.clock = 0.1
			secs = 2.4
		await get_tree().create_timer(secs).timeout
		if which in ["pipes", "mirror"]:
			for k in 6:
				p.tip()
			await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_f_g_%s.jpg" % nm, 0.92)
		town.hud.close()
		await get_tree().process_frame
	if town.sowa:
		town.hud.visible = false
		for q: Array in [["front", Vector3(-1058, 0, 880), Vector3(-1030, 14.5, 867), 1.7], ["in1", Vector3(-1035, 0, 868.6), Vector3(-1012, 12.6, 867), 1.7], ["in2", Vector3(-1013.4, 0, 865), Vector3(-1036, 12.8, 870), 1.7], ["owls", Vector3(-1026, 0, 870.6), Vector3(-1025, 12.2, 876), 1.6], ["table", Vector3(-1019, 0, 864), Vector3(-1015.5, 12.1, 861.2), 1.6]]:
			await _see(q[1], q[2], "f_" + q[0], q[3])
		town.hud.visible = true
		await g.call("mirror", 2, "", "mirror")
		await g.call("pipes", 2, "wire", "wire")
		await g.call("balance", 3, "", "balance")
		await g.call("memory", 1, "", "memory", 1.1)
		await g.call("react", 2, "", "react")
	else:
		town.hud.visible = false
		var D: Node3D = town.dam
		for q: Array in [["air", Vector3(-1080, 0, 1690), Vector3(-1230, 8, 1612), 38.0], ["down", Vector3(-1205, 0, 1562), Vector3(-1240, 12, 1612), 4.0], ["hub", Vector3(-1062, 0, 1608), Vector3(-1118, 18.5, 1600), 1.7], ["crest", Vector3(-900, 0, 1588), Vector3(-560, 17, 1563), 1.7], ["bridge", Vector3(-1150, 0, 1607.4), Vector3(-1300, 19, 1618), 1.7],
				["hide", Vector3(-566, 0, 1558), Vector3(-559, 18.2, 1569), 1.7], ["lakes", Vector3(-552, 0, 1570), Vector3(-560, 6, 1850), 1.8]]:
			await _see(q[1], q[2], "f_" + q[0], q[3])
		var had := {}
		for a: Node3D in town.critters.beasts:
			if a.kind in ["swan", "beaver", "hare", "lapwing", "roe"] and not had.has(a.kind):
				had[a.kind] = true
				a.calm = true
				var d: float = {"swan": 3.4, "beaver": 1.9, "hare": 1.7, "lapwing": 1.1, "roe": 3.2}[a.kind]
				var p := a.global_position
				var from := p + Vector3(1, 0, -0.5).normalized() * d
				var y: float = maxf(town.floor_at(from.x, from.z), 4.3) + 0.5 + d * 0.15
				var v := p + Vector3.UP * 0.25 * d * 0.6 - Vector3(from.x, y, from.z)
				w.look_from(Vector3(from.x, y, from.z), atan2(-v.x, -v.z), atan2(v.y, Vector2(v.x, v.z).length()))
				await snap("f_a_" + a.kind)
		D.start_ride(1)
		await _see(Vector3(-1000, 0, 1595.6), Vector3(-960, 18, 1593), "f_ride", 1.7)
		D.stop_ride()
		town.hud.visible = true
		await g.call("pipes", 3, "water", "water")
		await g.call("flood", 2, "", "flood")
		await g.call("birds", 2, "", "birds")


## Dinner with guests, step by step
func _party() -> void:
	var l: Node = town.life
	var P: Node3D = town.party
	l.told["party"] = {"dish": 2, "have": ["beef", "potatoes_"], "guests": ["museum", "ola", "walenty"], "cooked": true}
	l.told["letter"] = true
	l.minute = 1090
	l.paint_sky()
	var ui := func(nm: String) -> void:
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_d_%s.jpg" % nm, 0.92)
	P.use("list")
	await ui.call("list")
	town.hud.close()
	for q: Array in [["cook", 2, 0], ["cook", 2, 1], ["cook", 1, 2]]:
		P._game("cook", q[1])
		await get_tree().process_frame
		var g: Control = town.hud._page
		g.have = [5, 3, 2]
		while g.stage < q[2]:
			g._next_stage()
		g.strokes = 5
		g.fire = 2
		g.heat = 0.6
		g.brown = 0.7
		await ui.call("cook%d" % q[2])
		town.hud.close()
	P._game("seat", 2)
	await get_tree().process_frame
	for k in 2:
		town.hud._page.tip()
	await ui.call("seat")
	town.hud.close()
	P._game("cards", 2)
	await ui.call("cards")
	town.hud.close()
	P.begin()
	await ui.call("begin")
	town.hud.close()
	await get_tree().create_timer(0.4).timeout
	town.hud.visible = false
	await shot("d_table", Vector3(1.9, 1.55, 3.6), 32.0, -14.0)
	await shot("d_table2", Vector3(-2.3, 1.6, 7.6), -125.0, -14.0)
	P.over()
