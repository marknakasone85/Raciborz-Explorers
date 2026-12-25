extends Node
## Pictures of places as a child stands there (--test=tour --at="name,x,z,yaw,pitch,height;..." [--map=east], a window): yaw in degrees, 0 north, 90 west; height: metres above the ground (a drone's view). shots/tour_<name>.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(2.5).timeout
	if DisplayServer.get_name() == "headless":                # every script there is, also those that are only loaded when they're needed
		for d: String in ["res://scripts/", "res://scripts/data/", "res://scripts/audio/", "res://tests/"]:
			for f in DirAccess.get_files_at(d):
				if f.ends_with(".gd") and not (load(d + f) as GDScript).can_instantiate():
					print("BAD  %s doesn't load" % (d + f))
	var w: CharacterBody3D = town.walker
	town.hud.visible = Settings.has_arg("hud")
	for q: String in str(Settings.arg("at", "")).split(";", false):
		var c := q.split(",")
		var x := float(c[1])
		var z := float(c[2])
		w.look_from(Vector3(x, town.floor_at(x, z) + (float(c[5]) if c.size() > 5 else 1.6), z), deg_to_rad(float(c[3])), deg_to_rad(float(c[4])) if c.size() > 4 else 0.0)
		await get_tree().create_timer(1.2).timeout
		if DisplayServer.get_name() == "headless":
			continue
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/tour_%s.jpg" % c[0], 0.9)
	print("RESULT ALL GOOD")
	get_tree().quit()
