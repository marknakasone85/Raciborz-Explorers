extends Node
## What each part costs the processor per frame (--test=pace, --fixed-fps 60, no window): switches them off one by one
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	town.life.lead([["x", "x"], Vector3(401, 0, 241)])
	var w: CharacterBody3D = town.walker
	w.place(Vector3(-6, town.floor_at(-6, 44) + 0.2, 44), 0.0)
	await get_tree().create_timer(0.5).timeout
	var all := {"everything": null, "Life": town.life, "Hud": town.hud, "Street": town.get_node("Street"), "Bikes": town.bikes, "Grass": town.get_node("Grass"), "Rooms": town.rooms, "Ambience": town.get_node("Ambience"), "walker": w, "Rynek": town.rynek, "Flat": town.flat}
	for k: String in all:
		if all[k]:
			all[k].process_mode = Node.PROCESS_MODE_DISABLED
		var t0 := Time.get_ticks_usec()
		for i in 120:
			await get_tree().process_frame
		print("without %-12s %.2f ms a frame" % [k, (Time.get_ticks_usec() - t0) / 120000.0])
		if all[k]:
			all[k].process_mode = Node.PROCESS_MODE_ALWAYS if k == "Hud" else Node.PROCESS_MODE_INHERIT
	print("RESULT ALL GOOD")
	get_tree().quit()
