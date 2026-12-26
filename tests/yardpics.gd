extends "res://tests/play.gd"
## Pictures of the playground's games and the puppets (--test=yardpics --profile=t_yardpics --part=rides|klasy|tag|tale|count; a window off the screen) -> shots/yard_*.png
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	Profile.data["life"] = {"day": 14, "money": 30, "told": {"letter": true, "how_all": true, "turnips": 1}}
	l._load()
	l.minute = 660.0
	h.refresh()
	await wait(1.0)
	var P: Node3D = town.playground
	if P:
		w.place(P.w(Vector2(0, 7)) + Vector3.UP * 0.1, 0.0)
	match Settings.arg("part"):
		"rides":
			P.game("ride", 1, "swing")
			await wait(0.5)
			h._page.angle = 0.7
			await wait(0.3)
			await snap("swing")
			h.close()
			P.game("ride", 1, "slide")
			await wait(2.6)
			await snap("top")
			h._page._go()
			await wait(0.6)
			await snap("slide")
			await wait(2.5)
			P.game("ride", 1, "spin")
			await wait(0.8)
			await snap("spin")
		"klasy":
			P.game("klasy", 2)
			await wait(1.0)
			await snap("throw")
			var g: Control = h._page
			g._stone.position = P.w(P.square(2), 0.02)
			g.phase = "hop"
			g.press("1")
			await wait(0.18)
			await snap("hop")
			await wait(0.6)
			await snap("one")
		"tag":
			w.place(P.w(Vector2(0, 7)) + Vector3.UP * 0.1, 0.0)
			P.start_tag(3)
			await wait(1.4)
			await snap("tag")
			await wait(1.0)
			await snap("tag2")
		"tale":
			town.theatre.play(0)
			for i in 5:
				await wait(0.5)
				await snap("tale%d" % i)
				if i < 4:
					h._page._next()
			h.close()
		"count":
			for n in 3:
				town.theatre.play(n + 1)
				await wait(2.6)
				await snap("count%d" % (n + 1))
				h.close()
			town.theatre.play(1)
			await wait(0.2)
			h._page.right = 3
			h._page.phase = "home"
			h._page.page_ = 5
			await wait(0.6)
			await snap("home")
		"crane":
			for n in 2:
				town.sights.play("crane", 1 + n * 2)
				await wait(1.0)
				var g: Control = h._page
				g.hook = float(g.parts[0]["lie"].x)
				g.angle = 0.0
				g.drop()
				await wait(3.6)
				await snap("crane%d" % (n * 2))
				g.hook = g.mid(0) + 0.05
				await wait(0.2)
				g.drop()
				await wait(3.0)
				for i in g.parts.size() - 2:
					g.parts[i]["done"] = true
					g.parts[i]["node"].global_position = town.sights.base + g.parts[i]["home"]
				await wait(0.3)
				await snap("crane%d" % (n * 2 + 1))
				h.close()
		"bridge":
			for n in 3:
				town.sights.play("bridge", n + 1)
				await wait(0.3)
				var g: Control = h._page
				for q: Array in g.answer().slice(0, 99 if n else 6):
					g.join(q[0], q[1])
				g.click(g.at(Vector2i(2, 0)), false)
				await wait(0.3)
				await snap("bridge%d" % (n * 2))
				g._drive()
				await wait(2.2 if n else 1.6)
				await snap("bridge%d" % (n * 2 + 1))
				h.close()
				await wait(0.2)
		"glass":
			for n in 3:
				town.sights.play("glass", n + 1)
				await wait(0.4)
				var g: Control = h._page
				for i in [6, 11, 17][n]:
					g.tip()
				g.hand = 0
				await wait(0.3)
				await snap("glass%d" % (n + 1))
				while not g.tray.is_empty():
					g.tip()
				await wait(1.4)
				await snap("glassw%d" % (n + 1))
				h.close()
		"hide":
			for n in 3:
				town.reserve.game("hide", n + 1)
				await wait(0.8)
				var g: Control = h._page
				for q: Array in g.here_:
					if q[0] == g.kind_():
						var d: Vector3 = q[1].global_position - g._eye
						g.yaw = atan2(d.x, d.z)
						g.pitch = atan2(d.y + 0.3, Vector2(d.x, d.z).length())
				await wait(0.2)
				await snap("hide%d" % (n * 2))
				g.shoot()
				await wait(0.6)
				await snap("hide%d" % (n * 2 + 1))
				h.close()
				await wait(0.2)
			for k: String in ["bittern", "oriole", "harrier", "warbler", "heron", "pochard"]:
				town.reserve.game("hide", 3)
				await wait(0.3)
				var g: Control = h._page
				g._order[0] = k
				g._next()
				g._told(true)
				await wait(1.6)
				await snap("bird_" + k)
				h.close()
				await wait(0.1)
		"oak":
			town.reserve.game("oak")
			await wait(1.5)
			await snap("oak0")
			h._page.answer(3)
			await wait(6.2)
			await snap("oak1")
			h.close()
		"train":
			w.place(town.rails.w0() if town.rails.has_method("w0") else Vector3(254, 9, 30), 0.0)
			await wait(1.0)
			await snap("train0")
			for q: Array in [[1, true], [3, true], [1, false], [0, true]]:
				town.rails.game("train", q[0])
				await wait(0.2)
				var g: Control = h._page
				g.self_ = true
				g.inside = q[1]
				g.s = [0.0, 250.0, 0.0, 420.0][q[0]] if q[0] != 1 or q[1] else 60.0
				g.v = 6.0
				while g.next < g.plan.size() and float(g.plan[g.next][1]) < g.s:
					g.next += 1
				await wait(2.0)
				await snap("train%d%s" % [q[0], "in" if q[1] else "out"])
				h.close()
				await wait(0.2)
			town.rails.game("train", 1)
			await wait(0.2)
			var g: Control = h._page
			g.self_ = true
			g.s = float(g.plan[1][1]) - 14.0
			g.next = 1
			g.v = 4.0
			await wait(3.5)
			await snap("halt")
			h.close()
			town.rails.game("handcar")
			await wait(0.4)
			g = h._page
			for i in 8:
				g.push(-1 if i % 2 == 0 else 1)
				await wait(0.5)
			await snap("handcar")
			h.close()
	_end()


func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/yard_%s.png" % n)
