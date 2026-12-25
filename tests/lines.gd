extends SceneTree
## Every Polish line in the people's and the foods' files, one after another, to read through (or have read by somebody Polish): godot --headless --path . -s tests/lines.gd
func _init() -> void:
	var P := load("res://scripts/data/people.gd")
	for k: String in P.LIST:
		var q: Dictionary = P.LIST[k]
		print("\n%s (dla %s, daj %s, z %s), %s" % [q["name"], q["pl"][0], q["pl"][1], q["pl"][2], q["where"][1]])
		for w: String in ["hi", "thanks", "gift", "does"]:
			if q.has(w):
				print("   ", q[w][1])
	var F := load("res://scripts/data/foods.gd")
	for k: String in F.LIST:
		var q: Dictionary = F.LIST[k]
		print("%s%s%s" % [q["name"][1], "  (kup %s)" % q["buy"] if q.has("buy") else "", ":  " + q["say"][1] if q.has("say") else ""])
	quit()
