extends Node
## People from very near (--test=faces, a window): six of them, face and half length, in daylight -> shots/faces.jpg, faces_half.jpg, hands.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.2).timeout
	town.life.set_process(false)
	town.life.minute = 600
	town.life.paint_sky()
	town.hud.visible = false
	var F := load("res://scripts/folk.gd")
	var o := Vector3(4.0, 0, 41.0)
	o.y = town.floor_at(o.x, o.z)
	var who := [["today", 41, ""], ["today_w", 27, ""], ["today", 72, "old"], ["today_w", 33, ""], ["today_w", 41, "old"], ["today", 13, ""]]
	for i in who.size():
		var f: Node3D = F.new()
		f.setup(who[i][0], who[i][1], who[i][2])
		f.hold("")
		add_child(f)
		f.global_position = o + Vector3((i - 2.5) * 0.62, 0, 0)
		f.rotation.y = PI + 0.12 * (i - 2.5)
	var w: CharacterBody3D = town.walker
	for q: Array in [["faces", 1.55, 1.62, 0.0, 34.0], ["faces_half", 2.6, 1.25, 0.0, 40.0], ["faces_near", 0.62, 1.63, -0.31, 40.0]]:
		w.cam.fov = q[4]
		w.look_from(o + Vector3(q[3], q[2], q[1]), 0.0, 0.0)
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/%s.jpg" % q[0], 0.93)
	for f in get_children():
		f._blink = 0.1
		f._lids.visible = true
		f.set_process(false)
	w.cam.fov = 34.0
	w.look_from(o + Vector3(0.3, 1.62, 1.1), 0.0, 0.0)
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/faces_blink.jpg", 0.93)
	print("RESULT ALL GOOD")
	get_tree().quit()
