extends "res://tests/play.gd"
## "What now?" through the whole year, poor and rich, at the start and nearly done, on both maps (--test=ideas [--map=east], no window): never empty, never something that isn't there today, and every one with a way to it. And the pages of the settings.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	while not town.ways.ready_:
		await wait(0.1)
	var n := 0
	var said := {}
	var few := 0
	for d in range(1, 32):
		for q: Array in [[0, 0, 0], [2, 3, 0], [40, 6, 1], [200, 40, 2]]:
			l.today.clear()
			l.told = {"letter": true, "how_all": true}
			l.day = d
			l.money = q[0]
			l.loaves = q[1]
			l.stars.clear()
			for i in l.People.FRIENDS.size():
				if i % 3 < q[2]:
					l.stars[l.People.FRIENDS[i]] = 3
			town.seasons._apply()
			var out: Array = l.ideas()
			n += 1
			few += int(out.size() < 3)
			if out.is_empty():
				ok(false, "day %d, %d zł: no idea at all" % [d, q[0]])
			for o: Array in out:
				said[o[0][0]] = int(said.get(o[0][0], 0)) + 1
				if str(o[0][1]) == "" or str(o[1][1]) == "" or (o[2] is Vector3 and not (o[2] as Vector3).is_finite()):
					ok(false, "day %d: %s" % [d, str(o)])
				if ("pools" in o[0][0] or "H2O" in o[0][0]) and not l.is_open("pools") or "Antoni" in o[0][0] and not town.garden.growing() or "camera" in o[0][0] and q[0] < 24:
					ok(false, "day %d, %d zł: %s" % [d, q[0], o[0][0]])
			if town.map == "centre" and q[0] < 6 and not out.any(func(o: Array) -> bool: return "money" in o[0][0]):
				ok(false, "day %d, %d zł: nobody says how to earn some (%s)" % [d, q[0], str(out.map(func(o: Array) -> String: return o[0][0]))])
	for k: String in said:
		print("  %3d  %s" % [said[k], k])
	ok(n > 100, "%d times asked, %d of them with fewer than three" % [n, few])
	h.open("settings")
	await press("Thanks")
	await wait(0.2)
	ok(h._page.find_child("Settings", true, false) != null, "thank you, and the licences")
	await press("Settings")
	ok(h.page == "settings" and h._page.find_child("Thanks", true, false) != null, "and back")
	h.close()
	_end()
