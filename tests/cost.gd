extends Node
## What a frame costs the processor, script by script (--test=cost --headless): the time of every node's _process and _physics_process, asked straight, 200 times each
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	town.walker.place(town.start_place() + Vector3.UP * 0.2, 0.0)
	await get_tree().create_timer(1.0).timeout
	var out: Array = []
	var by := {}
	for n: Node in town.find_children("*", "", true, false):
		if n == self or n.get_script() == null:
			continue
		for f: String in ["_process", "_physics_process"]:
			if n.has_method(f) and (n.is_processing() if f == "_process" else n.is_physics_processing()):
				var t := Time.get_ticks_usec()
				for i in 40:
					n.call(f, 0.0166)
				var k: String = (n.get_script() as Script).resource_path.get_file() + (" (physics)" if f != "_process" else "")
				by[k] = by.get(k, 0.0) + (Time.get_ticks_usec() - t) / 40.0
	for k: String in by:
		out.append([by[k], k])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for q: Array in out.slice(0, 16):
		print("%7.0f us  %s" % [q[0], q[1]])
	var t := Time.get_ticks_usec()
	for i in 100:
		town.life._look_round()
	print("%7.0f us  one look round" % ((Time.get_ticks_usec() - t) / 100.0))
	for q: Array in [["garden", town.garden], ["stars", town.stars], ["house", town.houses[0]], ["wardrobe", town.wardrobe], ["maluch", town.maluch], ["feasts", town.feasts], ["critters", town.critters], ["sowa", town.sowa]]:
		t = Time.get_ticks_usec()
		for i in 100:
			q[1].offer(town.walker.global_position)
		print("%7.0f us  offer of %s" % [(Time.get_ticks_usec() - t) / 100.0, q[0]])
	print("RESULT ALL GOOD")
	get_tree().quit()
