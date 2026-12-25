extends "res://tests/play.gd"
## What the reviews of 25 December found, so that it stays mended (--test=sense [--map=east] --profile=t_sense): keys that went through a page to the town, a horse, a car and a bicycle that vanished on the way through the map,
## the way to every missing food, the bed that asks, a save that's cut short, and Grandma's dinner. In a window (--shots) it takes pictures.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	Profile.data["life"] = {"day": 14, "money": 300, "told": {"letter": true, "how_all": true, "own_bike": true, "maluch": true, "dog": true}}
	l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.5)
	if Settings.arg("part") != "grandma":
		await leaks()
		await rides()
		await foods()
		if town.map == "centre":
			await bed()
			broken()
	if Settings.has_arg("shots"):
		h.open("settings")
		await wait(0.3)
		await pic("settings")
		await press("Thanks")
		await wait(0.3)
		await pic("thanks")
		h.close()
		h.open("now")
		await wait(0.3)
		await pic("now")
		h.close()
	if town.map == "centre":
		await grandma()
	_end()


func leaks() -> void:
	var who: String = "bolek" if town.map == "centre" else "ewa"
	w.place(l.folk[who].global_position + Vector3(1.4, 0.2, 0.6), 0.0)
	await wait(0.4)
	var g: Control = load("res://scripts/memory_game.gd").new()
	g.level = 1
	h.play(g, true)
	await wait(0.3)
	for k: Key in [KEY_F, KEY_E, KEY_N, KEY_B, KEY_J, KEY_K, KEY_P, KEY_M, KEY_ENTER, KEY_C]:
		await key(k)
		if h.page != "play" or h._page != g:
			ok(false, "%s went through the game to the town: %s" % [OS.get_keycode_string(k), h.page])
			h.close()
			break
	ok(true, "keys stay in the game")
	var g2: Control = load("res://scripts/react_game.gd").new()
	g2.level = 1
	h.play(g2, true)
	ok(h.page == "play" and h._page == g2, "one game after another")
	await key(KEY_ESCAPE)
	ok(h.page == "", "Esc: out")


func rides() -> void:
	town.bikes.own_now = false
	w.place(Vector3(20, town.floor_at(20, 30) + 0.2, 30) if town.map == "centre" else town.ranch.cell(1, 5) + Vector3.UP * 0.2, 0.0)
	await wait(0.2)
	town.bikes.get_on("rack")
	await wait(0.1)
	l.put_at(["", ["", ""], w.global_position.x + 30.0, w.global_position.z, 0.0])
	ok(w.ride == "" and town.bikes.left != null, "the bicycle waits where I left it")
	if town.map == "east":
		town.ranch.use("mount")
		await wait(0.2)
		ok(w.ride == "horse", "on the horse")
		l.put_at(["", ["", ""], -1050.0, 1610.0, 0.0])
		ok(w.ride == "" and town.ranch.horse.visible, "Kasztan's still there")
	elif town.maluch and town.maluch.mine():
		town.maluch.go_home()
		town.maluch.use("in")
		await wait(0.2)
		if w.ride == "maluch":
			h.go_home()
			ok(w.ride == "" and town.maluch.car.visible, "the car's still there")
		town.bikes.own_now = true
		town.bikes.get_on("mine")
		await wait(0.1)
		h.go_home()
		ok(w.ride == "" and town.bikes.left == null and town.bikes._mine.visible and town.bikes._mine.global_position.distance_to(town.flat.start()) < 12.0, "my own bicycle came home with me")


func foods() -> void:
	const L := preload("res://scripts/larder.gd")
	var none: Array = []
	for d in [1, 14, 21]:
		l.day = d
		for f: String in l.Foods.LIST:
			var q := L.how(town, f)
			if q.size() != 3 or "Somebody in the town" in q[0] or q[0] == "" or q[1] == "" or "%" in q[0] + q[1]:
				none.append(f)
			elif d == 14:
				print("  ", f, ": ", q[0], " | ", q[1])
	l.day = 14
	ok(none.is_empty(), "how to get every food: %s" % str(none))
	if town.flat:
		w.place(town.flat.shelves() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
		await key(KEY_F)
		ok(h.page == "larder", "F at the shelves: what's missing (%s)" % str(l.offer()))
		for f: String in ["kefir", "painted", "cep", "flour"]:
			await press("Food_" + f)
			if Settings.has_arg("shots"):
				await pic("larder_" + f)
			ok(h.page == "larder" and (h._page.find_child("Way", true, false) != null) == (f != "painted"), f)
		await press("Way")
		ok(h.page == "" and not l.guide.is_empty(), "shown the way")


func bed() -> void:
	l.told.erase("how_all")
	l.minute = 500.0
	w.place(town.flat.bed() + Vector3.UP * 0.1, 0.0)
	await wait(0.3)
	var d: int = l.day
	await key(KEY_F)
	ok(h.page == "ask" and l.day == d, "in the morning the bed asks")
	await press("Way1")
	ok(h.page == "" and l.day == d, "not yet")
	l.told["how_all"] = true


func broken() -> void:
	for q: Array in [["5 złotych.", "5 złotych."], ["Masz 12 zł i 3 zł. To 1 zł!", "Masz 12 złotych i 3 złote. To 1 złoty!"], ["22 zł", "22 złote"]]:
		ok(Sfx._money(q[0], "pl") == q[1], "read out loud: %s" % Sfx._money(q[0], "pl"))
	ok(Sfx._money("3 zł, one złoty", "en") == "3 zloty, one złoty", "and in English")
	Profile.data["life"] = {"day": 5, "told": {"letter": true}, "home": l.Foods.LIST.keys(), "today": {"feast_done": 1}}
	l._load()
	ok(l.told.get("grandma") == "coming" and l.today["feast_done"] == 5, "an old save with full shelves: she's on her way")
	l.told.erase("grandma")
	l.told["how_all"] = true
	l.save()
	l.save()
	var was: int = Profile.data["life"]["money"]
	var f := FileAccess.open(Profile.path, FileAccess.WRITE)
	f.store_string("{\"name\": \"Al")
	f.close()
	var d: Variant = Profile._read()
	ok(d is Dictionary and int(d["life"]["money"]) == was, "a save that was cut short: the one before it")
	Profile.save()
	DirAccess.remove_absolute(Profile.path.get_basename() + ".broken.json")


func grandma() -> void:
	var F: Node3D = town.flat
	l.home.clear()
	l.bag.clear()
	for f: String in l.Foods.LIST:
		if f != "kefir":
			l.home.append(f)
	l.stars = {"walenty": 3, "bolek": 3, "wanda": 2, "roza": 2, "kuba": 2, "grzegorz": 1}
	F.fill(l.home)
	l.bag.append("kefir")
	w.place(F.shelves() + Vector3.UP * 0.1, 0.0)
	await wait(0.5)
	if Settings.has_arg("shots"):
		for q: Array in [["clock", F._w(0.8, 2.6), PI, 0.0], ["beam", F._w(0.0, 4.2), 0.0, 0.28], ["back", F._w(0.0, 5.0), 0.0, 0.0]]:
			w.place(q[1] + Vector3.UP * 0.1, F.start_way() + q[2])
			w.cam.rotation.x = q[3]
			await wait(0.6)
			await pic(q[0])
		w.cam.rotation.x = 0.0
		w.place(F.shelves() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
	await key(KEY_F)
	ok(l.home.size() == l.Foods.LIST.size() and str(l.told.get("grandma")) == "coming", "all sixty")
	var seen := 0
	for i in 14:
		await wait(0.5)
		if h.page != "card":
			break
		if not town.feasts._own.is_empty():
			seen += 1
			if Settings.has_arg("shots") and seen in [1, 2]:
				await wait(0.8)
				await pic("grandma%d" % seen)
		await key(KEY_F)
	ok(seen >= 5 and h.page == "full" and str(l.told["grandma"]) == "came", "Grandma came: %d cards, then %s" % [seen, h.page])
	if Settings.has_arg("shots"):
		await pic("full")
	await key(KEY_F)
	ok(h.page == "" and town.feasts._own.is_empty() and not w.frozen, "and on we go")


func pic(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/sense_%s.jpg" % nm, 0.88)
