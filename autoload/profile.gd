extends Node
## This computer's player. Saved in user://profile.json. (Tests with --profile=X use profile_X.json.)

var path := "user://profile.json"
## "rejoin": the game this computer was last in; "host_code": the join code it last gave out; "ask_code": it asks friends for one; "life": your flat, your money, your day (life.gd)
var data := {"name": "", "id": "", "rejoin": {}, "host_code": {}, "ask_code": false, "life": {}, "music": true, "lang": "pl", "keys": true, "mouse": 1.0, "volume": 1.0, "voices": 1.0, "read": true, "ready": "", "picture": "high", "full": false}


func _ready() -> void:
	if Settings.has_arg("profile"):
		path = "user://profile_%s.json" % Settings.arg("profile").validate_filename()
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		var d: Variant = JSON.parse_string(f.get_as_text()) if f else null
		if typeof(d) == TYPE_DICTIONARY:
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


func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func player_id() -> String:
	return str(data["id"])


func player_name() -> String:
	var n := str(data["name"]).strip_edges().substr(0, 16)
	return n if n != "" else "Friend"
