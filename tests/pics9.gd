extends Node
## Pictures of step nine (--test=pics9 --part=rooms|games|book|air|plot, a window) -> shots/look_n_*.jpg
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	l.minute = 660
	l.paint_sky()
	town.hud._tell_t = 0.0
	match str(Settings.arg("part")):
		"rooms":
			town.hud.visible = false
			for n: Node3D in town.houses:
				for i in 3:
					var a: Vector3 = [Vector3(1.2, 1.7, 7.5), Vector3(0, 1.65, -0.9), Vector3(n.room.end.x - 0.7, 1.7, n.room.position.y + 1.6)][i]
					var b: Vector3 = [Vector3(0, 1.8, 0), Vector3(0.3, 1.2, n.room.position.y), Vector3(-2.0, 1.0, -2.5)][i]
					var p: Vector3 = n.at(a.x, a.y, a.z)
					var d: Vector3 = n.at(b.x, b.y, b.z) - p
					town.walker.look_from(p, atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
					await snap("%s%d" % [n.id_, i], 1.0)
		"games":
			for q: Array in [["letters", 1], ["letters", 3], ["piano", 1], ["piano", 2], ["bees", 1], ["bees", 3], ["town_quiz", 1], ["town_quiz", 3]]:
				var g: Control = load("res://scripts/%s_game.gd" % q[0]).new()
				g.level = q[1]
				town.hud.play(g, true)
				await get_tree().create_timer(0.8).timeout
				if q[0] == "piano":
					await get_tree().create_timer(2.6).timeout
				await snap("g_%s%d" % q, 0.4)
				town.hud.close()
				await get_tree().process_frame
		"book":
			var S: Node3D = town.stars
			town.hud.open("history")
			await snap("book1", 1.0)
			town.hud.close()
			l.told["stamps"] = S.Data.LIST.keys()
			for who: String in ["sky", "iga", "fryderyk", "feasts", "ruta", "alicja", "klara", "krysia", "roza", "walenty", "grzegorz", "book", "antoni"]:
				l.stars[who] = 1
			l.told["maluch"] = true
			l.told["read_book"] = true
			l.told["balloon"] = true
			town.wardrobe._all()["own"] = ["hussar"]
			S.set_process(false)
			S.page(town.hud, "kopernik")
			town.hud._shade.visible = true
			await snap("book2", 1.2)
			var sc: ScrollContainer = town.hud._page.find_child("Scroll", true, false)
			sc.scroll_vertical = 9999
			await snap("book3", 0.8)
			town.hud.close()
			var big := GridContainer.new()
			big.columns = 4
			town.hud._root.add_child(big)
			for id: String in S.Stamps.PEOPLE:
				var st: Control = preload("res://scripts/stamp.gd").new(id, true, town, S.Stamps.PEOPLE[id]["name"][1], 5)
				st.custom_minimum_size = Vector2(390, 420)
				big.add_child(st)
			await snap("people", 0.6)
		"air":
			l.told["balloon"] = true
			town.stars.fly()
			var g: Control = town.hud._page
			for i in 6:
				g.set_process(true)
				g._go([3.0, 9.0, 14.0, 14.0, 18.0, 16.0][i])
				await snap("air%d" % (i + 1), 0.7)
			g.tilt = 0.55
			await snap("air7", 0.5)
		"plot":
			var G: Node3D = town.garden
			for i in 8:
				G._all()["beds"][i] = [["radish", "carrot", "strawberry", "potato", "sunflower", "pumpkin", "sunflower", ""][i], [2, 4, 5, 3, 6, 8, 2, 0][i], 0 if i % 3 else l.day]
			G.show_beds()
			town.hud.visible = false
			town.walker.look_from(Vector3(G.AT.x, town.floor_at(G.AT.x, G.AT.y + 6.4) + 1.7, G.AT.y + 6.4), 0.0, -0.22)
			await snap("plot1", 1.0)
			town.walker.look_from(Vector3(G.CART.x + 0.4, town.floor_at(G.CART.x, G.CART.y + 3.4) + 1.6, G.CART.y + 3.4), 0.0, -0.10)
			await snap("plot2", 0.8)
			var id: String = "The Rynek"
			var o: Vector3 = town.stars.at_[id]
			town.walker.look_from(o + Vector3(0.8, 1.6, 3.2), 0.22, -0.05)
			await snap("sign", 0.8)
			town.hud.visible = true
			town.hud.open("seeds")
			await snap("seeds", 0.8)
	print("RESULT ALL GOOD")
	get_tree().quit()


func snap(nm: String, secs: float) -> void:
	await get_tree().create_timer(secs).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_n_%s.jpg" % nm, 0.9)
