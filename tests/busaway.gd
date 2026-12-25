extends Node
## By bus from the Rynek to the arboretum and home again, with a photograph and a stray's food in your pocket (--test=busaway --profile=t_busaway, no window)
var town: Node3D
static var leg := 0
func _ready() -> void:
	var l: Node = town.life
	var w: CharacterBody3D = town.walker
	var B: Node3D = town.bus
	await get_tree().create_timer(0.8).timeout
	if leg == 0:
		Profile.data["life"] = {"day": 4, "money": 33, "told": {"letter": true, "camera": true}, "pocket": {"kibble": 2}, "seen": {"cat": 3}, "photos": {"album": [{"id": 7, "key": "sunset", "stars": 3, "gold": true}]}}
		l._load()
		var s: Array = B.nearest(town.head["stops"], -6, 44)
		w.place(B.front(s) + Vector3.UP * 0.2, 0.0)
		await get_tree().create_timer(0.4).timeout
	leg += 1
	var want: String = ["centre", "east", "centre"][leg - 1]
	var here: Array = B.here(w.global_position)
	var good: bool = town.map == want and not here.is_empty() and w.is_on_floor() and w.fits(w.global_position) and l.pocket.get("kibble") == 2 and l.seen.has("cat") and town.snaps.album.size() == 1 and town.snaps.album[0]["gold"]
	print("%s leg %d on %s, at the stop %s, %d zł" % ["ok  " if good else "BAD ", leg, town.map, here[0] if not here.is_empty() else "NONE", l.money])
	if leg == 3 or not good:
		print("RESULT ", "ALL GOOD" if good else "1 PROBLEMS")
		get_tree().quit()
		return
	B.ride(B.TO[7] if leg == 1 else B.TO[0])
