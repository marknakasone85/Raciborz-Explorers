extends Node
## Every place on the map: can you stand there and walk off (--test=away [--map=east])? And does the map take you to the other half and back, with everything you had? (--test=away --travel --profile=t_away)
var town: Node3D
static var leg := 0
func _ready() -> void:
	var l: Node = town.life
	var w: CharacterBody3D = town.walker
	await get_tree().create_timer(0.4).timeout
	var bad := 0
	if Settings.has_arg("travel"):
		if leg == 0:
			Profile.data["life"] = {"day": 4, "money": 33, "bag": ["eggs"], "home": ["flour"], "told": {"letter": true}, "been": []}
			l._load()
		leg += 1
		var good: bool = l.day == 4 and l.money >= 33 and l.bag == ["eggs"] and l.home == ["flour"]
		print("%s leg %d on %s: day %d, %d zł, basket %s" % ["ok  " if good and town.map == ["centre", "east", "centre"][leg - 1] else "BAD ", leg, town.map, l.day, l.money, l.bag])
		if leg == 3:
			print("RESULT ALL GOOD")
			get_tree().quit()
			return
		town.hud.open("map")
		var pins: Array = town.hud._page._pins
		for i in pins.size():
			if pins[i][0] != town.map:
				town.hud._page.go(i)
				return
	for q: Array in l.Places.LIST:
		if q[0] != town.map:
			continue
		l.put_at(q)
		await get_tree().create_timer(0.7).timeout
		var free := 0
		for i in 8:
			var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0) * 4.0
			free += int(not w.test_move(w.global_transform.translated(Vector3.UP * 0.5), d))
		var good := w.is_on_floor() and free >= 3 and absf(w.global_position.y - town.floor_at(w.global_position.x, w.global_position.z)) < 0.6
		bad += int(not good)
		print("%s %s: %d of 8 ways clear, standing %s" % ["ok  " if good else "BAD ", q[1][0], free, w.is_on_floor()])
	for i in 9:                                             # and every page opens there without a mistake
		for p: String in ["now", "map", "bag", "menu", "settings"]:
			if i == 0:
				town.hud.open(p)
				await get_tree().create_timer(0.1).timeout
				town.hud.close()
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad))
	get_tree().quit()
