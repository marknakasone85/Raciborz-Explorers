extends Node
## What the new puzzles look like (--test=screens [--map=east], a window) -> shots/look_q_*.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	l.money = 90
	l.set_process(false)
	town.hud._tell_t = 0.0
	for id: String in ["rod", "box", "net", "spoon"]:
		town.gear._all()[id] = "back"
	for q: Array in [["signs", 2], ["vase", 2], ["quake", 1], ["quake", 2], ["quake", 3], ["jugs", 2], ["order", 1], ["order", 2], ["order", 3], ["fish", 1], ["fish", 2], ["fish", 3], ["ice", 1], ["cups", 2], ["nim", 2], ["fib", 2], ["caps", 3], ["track", 2]]:
		if Settings.has_arg("only") and not q[0] in str(Settings.arg("only")).split(","):
			continue
		var g: Control = load("res://scripts/%s.gd" % (q[0] + "_game" if q[0] != "track" else "track_page").replace("ice_game", "fish_game")).new()
		if q[0] == "ice":
			g.ice = true
		g.level = q[1]
		town.hud.play(g, true)
		await get_tree().create_timer(0.3).timeout
		match q[0] + str(q[1]):
			"signs2":
				for i in 3: g.put(g.word[g.at_()])
			"vase2":
				for i in 6: g.tip()
			"quake3":
				for p: Vector2 in [Vector2(300, 200), Vector2(420, 330)]: g.guess(p)
			"jugs2":
				for i in 3: g.tip()
			"order2": g.order = [1, 1, 0, 0, 0, 1, 0, 0, 0]
			"quake1", "quake2": await get_tree().create_timer(3.4).timeout
			"ice1":
				g.bait = "worm"
				g.click(Vector2(600, 400), false)
				await get_tree().create_timer(1.0).timeout
			"fish1":
				g.bait = "worm"
				g.click(Vector2(600, 400), false)
				await get_tree().create_timer(1.0).timeout
			"fish2":
				g.who = 0
				g.stage = "reel"
				g.strain = 0.55
				g.pulls = true
				g._pull_t = 9.0
				g.set_process(false)
				g.queue_redraw()
			"fish3":
				g.catch_ = ["perch", 27]
				g.said = g.Fish.LIST["perch"]["say"]
				g.stage = "look"
				g.task = ["Perch, 27 cm. Keep it, or let it go?", "Okoń, 27 cm. Zabierasz czy wypuszczasz?"]
			"fib2":
				g.answer(1)
			"caps3":
				g.press_()
			"track2":
				g.track.clear()
				for i in 7: g.tip()
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_q_%s%d.jpg" % q, 0.9)
		town.hud.close()
		await get_tree().process_frame
	for p: Array in [["friends", ""], ["gearshop", "tackle"], ["chest", ""], ["fishbook", ""], ["map", ""], ["bus", ""], ["bag", ""], ["book", ""]]:
		if Settings.has_arg("only") and not p[0] in str(Settings.arg("only")).split(","):
			continue
		l.told["fishes"] = {"roach": 24, "carp": 61, "pike": 74, "perch": 27}
		town.hud.open(p[0], p[1])
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_q_%s.jpg" % p[0], 0.9)
		town.hud.close()
		await get_tree().process_frame
	print("RESULT ALL GOOD")
	get_tree().quit()
