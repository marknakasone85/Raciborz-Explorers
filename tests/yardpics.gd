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
			h.close()
			w.place(P.w(P.SAW + Vector2(2, 1)) + Vector3.UP * 0.1, 0.0)
			P.game("ride", 1, "saw")
			await wait(0.9)
			await snap("saw")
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
		"lady":                                                                # (for the README)
			var C: Node3D = town.castle
			h.visible = false
			C.start(1)
			C.here_ = 3
			C.lady.global_position = C._spot(3)
			C._look_t = -99.0
			w.place(Vector3(-31.6, C.Y + 0.1, 10.6), PI)
			w.look_at_from_position(w.global_position, Vector3(-30.4, w.global_position.y, 14.6))
			await wait(1.2)
			await snap("lady")
			w.place(Vector3(-30.7, C.Y + 0.1, 12.6), PI)
			w.look_at_from_position(w.global_position, Vector3(-30.4, w.global_position.y, 14.6))
			await wait(0.8)
			await snap("lady2")
			C.stop()
		"tower":
			for n in 3:
				town.walls.game("tower", n + 1)
				await wait(0.8)
				var g: Control = h._page
				g.where = g.size * [Vector2(0.42, 0.45), Vector2(0.75, 0.42), Vector2(0.2, 0.55)][n]
				await wait(0.3)
				await snap("tower%d" % n)
				g.next()
				await wait(2.5)
				g.where = g.on_screen(g.answer[0])
				g.pick(g.where)
				await wait(0.3)
				await snap("tower%d" % (n + 3))
				h.close()
				await wait(0.2)
			town.walls.game("tower", 1)
			await wait(0.2)
			h._page._go_up()
			await wait(2.5)
			await snap("roof")
			h.close()
			town.walls.game("tower", 0)
			await wait(0.6)
			await snap("roof0")
			h.close()
		"bricks":
			for n in 3:
				town.walls.play(n + 1)
				await wait(0.3)
				var g: Control = h._page
				for i in 7:
					g.lay(g.answer()[0])
				if n == 1:
					g.lay("short" if g.answer()[0] == "long" else "long")
				await wait(0.35)
				await snap("bricks%d" % n)
				h.close()
			town.life.told["walls"] = town.walls.ALL.duplicate()
			town.walls._ring()
			await wait(0.3)
			for i in range(1, 9):
				h._page.go(i)
			h._page.click(h._page.at(h._page.OFF[3][0]), false)
			await wait(0.3)
			await snap("ring")
			for i in range(9, 18):
				h._page.go(i % h._page.ON.size())
			await wait(0.6)
			await snap("ring2")
			h.close()
			town.life.told["ring"] = true
			h.open("map")
			await wait(0.4)
			await snap("map")
			h.close()
			town.life.told["walls"] = []
			for id: String in ["hand", "crown", "fish"]:
				for k: String in town.walls.PIECES:
					if town.walls.PIECES[k]["mark"] == id:
						w.place(town.walls.where(k) + Vector3.UP * 0.1, town.walls._tiles[k].basis.get_euler().y)
						w._pitch = -0.1
						await wait(0.8)
						await snap("tile_" + id)
						town.walls._rub(k)
						for i in 60:
							h._page.rub(h._page._snake(i / 100.0), h._page._snake((i + 1) / 100.0))
						h._page._last = h._page._snake(0.6)
						await wait(0.3)
						await snap("rub_" + id)
						h.close()
			town.walls.talk("cecylia")
			await wait(0.4)
			await snap("ask")
			h.close()
			h.open("bus")
			await wait(0.4)
			await snap("bus")
			h.close()
		"dama":
			var C: Node3D = town.castle
			w.place(Vector3(4.4, C.Y + 0.1, 28), 0.0)
			C.start(1)
			await wait(1.4)
			await snap("dama0")
			for q: Array in [[0, Vector2(18.0, -11.0)], [7, Vector2(20.6, 19.6)], [3, Vector2(-31.0, 9.4)]]:
				C.here_ = q[0]
				var p: Vector3 = C._spot(q[0])
				C.lady.global_position = p
				C.lady.rotation.y = atan2(q[1].x - p.x, q[1].y - p.z) + PI
				C._look_t = -9.0
				w.place(Vector3(q[1].x, C.Y + 0.1, q[1].y), atan2(q[1].x - p.x, q[1].y - p.z))
				await wait(0.6)
				C._look_t = -9.0
				await snap("dama_%d" % q[0])
			C._look_t = 1.0
			await wait(0.9)
			await snap("found")
			C.stop()
			C.use("up")
			await wait(0.6)
			await snap("up")
			w.place(Vector3(-7.0, C.Y + 0.1, 26.4), 0.45)
			await wait(0.6)
			await snap("clockmaker")
			for n in 3:
				C.game("clock", n + 1)
				await wait(0.3)
				h._page.add(20 + n * 95)
				if n == 1:
					h._page.check()
				await wait(0.6)
				await snap("clock%d" % n)
				h.close()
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
