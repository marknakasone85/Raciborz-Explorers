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
	_end()


func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/yard_%s.png" % n)
