extends Node
## Pictures from anywhere (--test=pics --at="name,x,z,height,turn,tilt;..." [--map=east], a window): turn 0 looks north, degrees; height above the ground, or =metres above nought -> shots/look_*.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	l.set_process(false)
	l.minute = float(Settings.arg("minute", "600"))
	l.paint_sky()
	town.hud._tell_t = 0.0
	town.hud.visible = Settings.has_arg("hud")
	for s: String in str(Settings.arg("at")).split(";"):
		var q := s.split(",")
		var x := float(q[1])
		var z := float(q[2])
		var y: float = float(q[3].substr(1)) if q[3].begins_with("=") else town.floor_at(x, z) + float(q[3])
		town.walker.look_from(Vector3(x, y, z), deg_to_rad(float(q[4])), deg_to_rad(float(q[5])))
		await get_tree().create_timer(0.9).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_%s.jpg" % q[0], 0.9)
	print("RESULT ALL GOOD")
	get_tree().quit()
