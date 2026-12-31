extends Node
## Everybody with a name on this map, from near: face, and the whole of them (--test=people [--map=east] [--profile=t_people], a window) -> shots/people_<map>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	town.life.day = int(Settings.arg("day", "14"))
	await get_tree().create_timer(1.0).timeout
	town.life.minute = 600.0
	town.life.paint_sky()
	town.life.set_process(false)
	town.hud.visible = false
	var w: CharacterBody3D = town.walker
	w.frozen = true
	var who: Array = town.life.folk.keys()
	var close := Settings.has_arg("only")                    # --only=ola,walenty: large, eight to a sheet, only their faces; --far=0.45 --fov=24: their eyes
	if close:
		who = Array(Settings.arg("only").split(","))
	var wide := 10 if not close else 4
	var W := 230 if not close else 300
	var H := 330 if not close else 300
	var sheet := Image.create(W * wide, H * ((who.size() + wide - 1) / wide), false, Image.FORMAT_RGB8)
	for i in who.size():
		var f: Node3D = town.life.folk[who[i]]
		f.visible = true
		var kid: bool = f.scale.x < 0.9
		var front := -f.global_basis.z.normalized()
		for j in 2 if not close else 1:
			var tall := 1.62 * f.scale.y if j == 0 else 0.98 * f.scale.y
			var far := (float(Settings.arg("far", "1.05")) if j == 0 else 3.1) * (0.8 if kid else 1.0)
			w.cam.fov = (26.0 if not close else float(Settings.arg("fov", "21"))) if j == 0 else 40.0
			var at := f.global_position + Vector3(0, tall, 0) + front.rotated(Vector3.UP, 0.25) * far
			w.look_from(at, atan2(at.x - f.global_position.x, at.z - f.global_position.z), 0.0)
			for k in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var h := im.get_height()
			var wd := int(h * ((0.80 if not close else 1.0) if j == 0 else 0.45))
			im = im.get_region(Rect2i((im.get_width() - wd) / 2, 0, wd, h))
			if j == 0:
				im.resize(W - 4, int((W - 4) / (0.80 if not close else 1.0)))
				sheet.blit_rect(im, Rect2i(0, 0, im.get_width(), H), Vector2i((i % wide) * W, (i / wide) * H))
			else:
				im.resize(int(150 * 0.45), 150)
				sheet.blit_rect(im, Rect2i(0, 0, im.get_width(), 150), Vector2i((i % wide) * W + W - 4 - im.get_width(), (i / wide) * H + H - 152))
		print("%d %s" % [i, who[i]])
	sheet.save_jpg("res://shots/people_%s.jpg" % town.map, 0.9)
	print("RESULT ALL GOOD")
	get_tree().quit()
