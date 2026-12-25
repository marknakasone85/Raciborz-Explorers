extends Node
## What each picture costs, and how it looks (--test=pictures, with --disable-vsync before the --, a window, nothing else running): the graphics card's milliseconds on the Rynek, in the street, in the park and in the
## flat -> shots/pic_<picture>_<place>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var l: Node = town.life
	l.set_process(false)
	l.minute = 620
	l.paint_sky()
	l.home = l.Foods.ready()
	town.hud.refresh()
	town.hud.visible = false
	var rid := get_tree().root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	var f: Node3D = town.flat
	var places := {"rynek": [Vector3(-6, 0, 44), 0.15, 0.04], "street": [Vector3(-128, 0, 30), 1.19, 0.0], "park": [Vector3(-186, 0, 757), -0.5, -0.03], "pools": [Vector3(-20, 0, -645), 0.85, 0.02], "flat": null}
	for p: String in Settings.ORDER if not Settings.has_arg("only") else Settings.arg("only").split(","):
		Settings.choose(p)
		var s := "%-7s" % p
		for k: String in places:
			if places[k] == null:
				town.walker.look_from(f.to_global(Vector3(2.2 * f.s, 1.62, -1.6)), f.global_rotation.y + 0.30 * f.s, -0.16)
			else:
				var q: Vector3 = places[k][0]
				town.walker.look_from(Vector3(q.x, town.floor_at(q.x, q.z) + 1.6, q.z), places[k][1], places[k][2])
			await get_tree().create_timer(0.9).timeout
			var t: Array = []
			for i in 50:
				await get_tree().process_frame
				t.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
			t.sort()
			s += "   %s %5.1f ms" % [k, t[25]]
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/pic_%s_%s.jpg" % [p, k], 0.92)
		print(s)
	print("RESULT ALL GOOD")
	get_tree().quit()
