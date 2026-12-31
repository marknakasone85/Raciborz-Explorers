extends SceneTree
## Everything people say that's written in the data files, as JSON, for tools/voices.py: godot --headless --path . -s tools/voice_lines.gd -- <file>
func _init() -> void:
	var out: Array = []                                       # [speaker id, where, English, Polish]
	var P: Dictionary = load("res://scripts/data/people.gd").LIST
	var add := func(who: String, where: String, q: Variant) -> void:
		if q is Array and q.size() == 2 and q[0] is String and q[1] is String:
			out.append([who, where, q[0], q[1]])
	for who: String in P:
		for k: String in ["hi", "thanks", "gift"]:
			add.call(who, "people:" + k, P[who].get(k))
	var F: Dictionary = load("res://scripts/data/feasts.gd").LIST
	for id: String in F:
		add.call(F[id]["who"], "feast:%s:hello" % id, F[id].get("hello"))
		add.call(F[id]["who"], "feast:%s:end" % id, F[id].get("end"))
		for s: Dictionary in F[id].get("steps", []):
			if s.get("say") is Dictionary:
				for who: String in s["say"]:
					add.call(who, "feast:%s" % id, s["say"][who])
			elif s.has("say"):
				add.call("narrator", "feast:%s" % id, s["say"])
			add.call("narrator", "feast:%s" % id, s.get("tell"))
			for q: Array in s.get("pairs", []):
				add.call("narrator", "feast:%s:riddle" % id, q[0])
	var W: Dictionary = load("res://scripts/data/wishes.gd").LIST
	for id: String in W:
		add.call(W[id]["who"], "wish:%s" % id, W[id]["hello"])
		if W[id].has("say"):
			add.call(W[id]["to"], "wish:%s" % id, W[id]["say"])
		if W[id].has("end"):
			add.call(W[id]["who"], "wish:%s" % id, W[id]["end"])
	var H: Dictionary = load("res://scripts/data/how.gd").LIST
	for id: String in H:
		for s: Array in H[id]["steps"]:
			add.call("narrator", "how:%s" % id, [s[1], s[2]])
		add.call("narrator", "how:%s" % id, H[id].get("goal"))
	var J: Dictionary = load("res://scripts/journey.gd").get_script_constant_map()
	for q: Array in J["ARRIVAL"]:
		add.call("narrator", "arrival", q)
	for who: String in J["BYE"]:
		add.call(who, "goodbye", J["BYE"][who])
	var names := {}
	for who: String in P:
		names[who] = {"name": P[who]["name"], "old": P[who].get("age", "") == "old", "kid": P[who].get("kid", false), "she": str(P[who]["kind"]).ends_with("_w") or str(P[who]["name"]).begins_with("Pani") or str(P[who]["name"]).begins_with("Siostra"), "where": P[who].get("where", ["", ""])[1], "does": P[who].get("does", ["", ""])[1]}
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string(JSON.stringify({"lines": out, "names": names}))
	print("%d lines, %d people" % [out.size(), names.size()])
	quit()
