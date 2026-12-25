extends Node
## Pictures of step eight (--test=makerpics --part=places|pages|games|car, a window) -> shots/look_mk_*.jpg
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	l.money = 300
	town.hud._tell_t = 0.0
	l.minute = 700
	l.paint_sky()
	for id: String in ["vase", "armchair", "clock", "aquarium", "rug", "train", "plates", "cuckoo", "gramophone", "books", "teapot", "lamp"]:
		town.decor.get_it(id)
	town.makers.jars()["cherries"] = 4
	town.makers.jars()["plums"] = 2
	l.told["plates"] = 2
	town.wardrobe._all()["own"] = ["rain", "sport", "fan", "silesia", "krakow", "mountain", "hussar"]
	match str(Settings.arg("part")):
		"places":
			town.hud.visible = false
			for q: Array in [["yard", 54.5, 36.5, -0.62, -0.05], ["roza", 50.5, 17.6, PI - 0.05, -0.08], ["market", -94.0, 78.0, PI, -0.02], ["stall1", -100.5, 81.5, PI + 0.1, -0.05], ["stall2", -88.5, 81.5, PI, -0.05], ["van", -94.0, 77.5, 0.45, -0.02], ["garden", -110.5, 761.0, PI + 0.05, -0.05], ["garden2", -114.0, 768.0, PI - 0.6, -0.10]]:
				town.walker.look_from(Vector3(q[1], town.floor_at(q[1], q[2]) + 1.65, q[2]), q[3], q[4])
				await snap(q[0], 0.8)
		"flat":
			town.hud.visible = false
			for i in 4:
				var f: Node3D = town.flat
				var p: Vector3 = f.to_global(f.at([0.0, 2.2, -2.2, -f.s * 0.6][i], 1.65, [2.9, 9.0, 9.0, 2.6][i]))
				town.walker.look_from(p, f.global_rotation.y + [0.0, PI - 0.5, PI + 0.5, -f.s * 1.25][i], -0.12)
				await snap("flat%d" % (i + 1), 0.8)
		"pages":
			for q: Array in [["wear", ""], ["clothshop", ""], ["decor", ""], ["decorshop", "gosia"], ["decorshop", "hubert"], ["swap", ""], ["chest", ""], ["bag", ""]]:
				if q[0] == "swap":
					town.decor._all().erase("gramophone")
					town.decor._all().erase("train")
				town.hud.open(q[0], q[1])
				await snap("p_" + q[0] + q[1], 0.7)
				town.hud.close()
				await get_tree().process_frame
		"games":
			for q: Array in [["van", 1], ["van", 3], ["pong", 1], ["pong", 3], ["pierogi", 1], ["pierogi", 2], ["jar", 1], ["jar", 3]]:
				var g: Control = load("res://scripts/%s_game.gd" % q[0]).new()
				g.level = q[1]
				town.hud.play(g, true)
				await get_tree().create_timer(0.4).timeout
				match q[0] + str(q[1]):
					"pong1", "pong3":
						g.set_meta("bat", 0.0)
						await get_tree().create_timer(2.4).timeout
					"pierogi1":
						for i in 2: g.tip()
					"pierogi2":
						for i in 6: g.tip()
						g.now = 2
						g.clock = 30.0
						g.marks[0] = true
						g.marks[1] = true
						g.marks[2] = true
						g.thumb = g.mark_at(3)
						g._shut_t = 0.0
						g.set_process(false)
						g.queue_redraw()
					"jar1":
						g.jars = [4, 2, 0]
						await get_tree().create_timer(3.0).timeout
					"jar3":
						g.jars = [4, 4, 4, 4, 4]
						g._sugar()
				await snap("g_%s%d" % q, 0.3)
				town.hud.close()
				await get_tree().process_frame
		"car":
			l.told["maluch"] = true
			var c: Node3D = town.maluch.car
			town.hud.visible = false
			town.walker.look_from(c.global_position + Vector3(-2.6, 1.5, -3.4), -2.45, -0.18)
			await snap("car1", 0.8)
			town.walker.look_from(c.global_position + Vector3(2.8, 1.5, 3.4), 0.70, -0.18)
			await snap("car2", 0.6)
			town.hud.visible = true
			town.walker.frozen = false
			c.global_position = Vector3(-75, town.floor_at(-75, 40), 40)
			town.maluch.use("in")
			await snap("car3", 0.8)
			town.walker.auto = Vector2(0.0, 1.0)
			await snap("car4", 1.8)
	print("RESULT ALL GOOD")
	get_tree().quit()


func snap(nm: String, secs: float) -> void:
	await get_tree().create_timer(secs).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_mk_%s.jpg" % nm, 0.9)
