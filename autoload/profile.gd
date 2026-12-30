extends Node
## This computer's player. Saved in user://profile.json. (Tests with --profile=X use profile_X.json.)

var path := "user://profile.json"
## "rejoin": the game this computer was last in; "host_code": the join code it last gave out; "ask_code": it asks friends for one; "life": your flat, your money, your day (life.gd); "points": save points (memories.gd)
var data := {"name": "", "id": "", "rejoin": {}, "host_code": {}, "ask_code": false, "life": {}, "points": [], "music": true, "lang": "pl", "keys": true, "mouse": 1.0, "volume": 1.0, "voices": 1.0, "read": true, "ready": "", "picture": "high", "full": false}


func _ready() -> void:
	if Settings.has_arg("profile"):
		path = "user://profile_%s.json" % Settings.arg("profile").validate_filename()
	var d: Variant = _read()
	if d is Dictionary:
		for k: String in data:
			if typeof(d.get(k)) == typeof(data[k]):
				data[k] = d[k]
	if str(data["id"]).length() < 8:          # who this player is, so a host can give them their gold back
		data["id"] = "%08x%08x" % [randi(), randi()]
		save()
	if Settings.has_arg("name"):
		data["name"] = Settings.arg("name").substr(0, 16)
	if Settings.has_arg("lang"):
		data["lang"] = "en" if Settings.arg("lang") == "en" else "pl"
	Settings.apply()
	preload("res://scripts/data/words.gd").setup()          # Polish or English on every screen


## The save, or the one before it if this one's damaged (the computer went off in the middle of writing). What can't be read is put aside, never written over
func _read() -> Variant:
	var l: Array = [path, path + ".bak"] if FileAccess.file_exists(path) else ([path + ".tmp", path + ".bak"] if FileAccess.file_exists(path + ".tmp") else [])
	for p: String in l:
		var f := FileAccess.open(p, FileAccess.READ)
		var j := JSON.new()
		if f and j.parse(f.get_as_text()) == OK and j.data is Dictionary:
			return j.data
		if f and p == path:
			f.close()
			DirAccess.rename_absolute(path, path.get_basename() + ".broken.json")
	return null


## Written beside the old one first and then put in its place, so that there's always a whole one
var failed := false
func save() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	failed = f == null or not f.store_string(JSON.stringify(data, "\t"))
	if f:
		f.close()
	if failed:
		return
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".bak")
	failed = DirAccess.rename_absolute(path + ".tmp", path) != OK


func player_id() -> String:
	return str(data["id"])


func player_name() -> String:
	var n := str(data["name"]).strip_edges().substr(0, 16)
	return n if n != "" else "Friend"
