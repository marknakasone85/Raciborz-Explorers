extends Node
## Does everybody get their hair back? (--test=hair): from winter into summer and round again. The top of somebody's hair is left out under a hat (heads.gd hat()); a hat gone, and it has to come back. Antek and the
## watchers at the puppet theatre were bald every summer up to 0.9.8
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	var l: Node = town.life
	var bad := 0
	var seen := 0
	for slot: int in [0, 14, 30, 10, 0, 14]:
		if slot >= l.Year.LIST.size() if "LIST" in l.Year else false:
			continue
		l.day += 1
		l.Year.base = [l.day, slot, 0]
		l.minute = 660.0
		l.paint_sky()
		await get_tree().create_timer(0.8).timeout
		var all := {}
		for k: String in l.folk:
			all[k] = l.folk[k]
		if town.playground:
			for i in town.playground._others.size():
				all["a child at the playground %d" % i] = town.playground._others[i]
		if town.theatre:
			for i in town.theatre.watchers.size():
				all["a child at the theatre %d" % i] = town.theatre.watchers[i]
		var st: Node = town.get_node_or_null("Street")
		if st:
			for i in st._strollers.size():
				all["somebody out walking %d" % i] = st._strollers[i][0]
		for k: String in all:
			var f: Node3D = all[k]
			if f._real == null:
				continue
			seen += 1
			var y: float = (f._real.get_instance_shader_parameter("how") as Vector4).y
			var hats: int = f._head.get_child_count() - int(f.get_meta("bare")) if f.has_meta("bare") else (1 if f._parts[1].visible else 0)
			if y < 0.5 and hats <= 0:
				bad += 1
				print("BAD  %s: no hat, and no hair on top (%s)" % [k, l.Year.at(l.day)])
	print("ok   looked at %d heads" % seen)
	if seen < 60:
		bad += 1
		print("BAD  only %d heads" % seen)
	print("RESULT ALL GOOD" if bad == 0 else "RESULT %d PROBLEMS" % bad)
	get_tree().quit()
