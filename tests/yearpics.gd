extends Node
## Pictures of the year's scenes (--test=yearpics --part=ghost|supper|fireworks|parade|games, a window) -> shots/look_yp_*.jpg
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	var F: Node3D = town.feasts
	l.told["letter"] = true
	l.told["how_all"] = true
	town.hud._tell_t = 0.0
	var part := str(Settings.arg("part"))
	var id: String = {"ghost": "saints", "supper": "eve", "fireworks": "newyear", "parade": "parade", "games": "", "flags": "flag", "start": ""}[part]
	if id != "":
		l.day = 1 + l.Year.DAYS.find_custom(func(q: Array) -> bool: return q[3] == id)
		l.minute = l.Year.sunset(l.day) + 60 if part != "parade" and part != "flags" else 690
		l.paint_sky()
		await get_tree().create_timer(1.2).timeout
	match part:
		"ghost":
			l.told["feast"] = {"id": id, "day": l.day, "step": 3, "left": []}
			F._dress()
			F._show_ghost()
			await snap("ghost1", 1.4)
			await snap("ghost2", 0.6)
		"supper":
			l.told["feast"] = {"id": id, "day": l.day, "step": 4, "left": []}
			F._show_supper()
			await snap("supper1", 1.2)
			await snap("supper2", 0.6)
		"flags":
			l.told["feast"] = {"id": id, "day": l.day, "step": 1, "left": []}
			F._dress()
			town.walker.look_from(Vector3(-6, town.floor_at(-6, 44) + 1.7, 44), -0.1, 0.05)
			await snap("flags", 1.2)
		"fireworks", "parade":
			l.told["feast"] = {"id": id, "day": l.day, "step": 1 if id == "parade" else 2, "left": []}
			l.told["street"] = {"heniek": 5, "rudi": 5}
			F.call("_show_" + part)
			var g: Control = town.hud._page
			if part == "fireworks":
				await snap("fire1", 1.5)
				while g.count > 0:
					g.press_()
				for i in 3:
					await snap("fire%d" % (i + 2), 2.6)
			else:
				for i in 9:
					await snap("parade%d" % (i + 1), 0.1 if i == 0 else 8.0)
				g.t = 73.9
				await snap("parade10", 1.2)
		"start":                                                         # a newcomer's first winter, the pages, and a morning with a feast
			l.day = 1
			l.minute = 480
			l.paint_sky()
			town.walker.place(town.start_place() + Vector3.UP * 0.2, 0.3)
			await snap("start1", 1.2)
			town.hud.open("now")
			await snap("start2", 0.5)
			town.hud.close()
			town.hud.open("map")
			await snap("start3", 0.5)
			town.hud.close()
			town.hud.open("friends")
			await snap("start4", 0.5)
			town.hud.close()
			l.day = 27
			l.to_bed()
			await snap("start5", 3.2)
			town.hud.close()
			town.walker.look_from(Vector3(252, town.floor_at(252, -684) + 1.7, -684), 0.0, -0.05)
			l.day = 22
			l.minute = 800
			l.paint_sky()
			await snap("start6", 1.5)
		"games":
			for q: Array in [["donut", 1], ["egg", 2], ["splash", 2], ["timeline", 2], ["pack", 2], ["wax", 2], ["stars", 1], ["stars", 3]]:
				var g: Control = load("res://scripts/%s_game.gd" % q[0]).new()
				g.level = q[1]
				town.hud.play(g, true)
				await get_tree().create_timer(0.4).timeout
				match q[0]:
					"donut": g.set_meta("hold", true)
					"egg":
						for i in 9: g.tip()
						await get_tree().create_timer(0.1).timeout
						g.egg = 1
						g._new()
						for i in 5: g.tip()
					"timeline":
						for i in 2: g.pick(g.first())
					"pack":
						for i in 3: g.tip()
					"stars":
						for i in 3: g.click(g.stars[g.path[g.at_]][0], false)
				await snap("g_%s%d" % q, 3.4 if q[0] in ["donut", "splash"] else 0.4)
				town.hud.close()
				await get_tree().process_frame
	print("RESULT ALL GOOD")
	get_tree().quit()


func snap(nm: String, secs: float) -> void:
	await get_tree().create_timer(secs).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_yp_%s.jpg" % nm, 0.9)
