extends Node
## Friends on the Wi-Fi (tests/wifi.sh): the host's half and the friends' half. --friends=N: how many come
var town: Node3D
var bad := 0
var t: Node
var l: Node


func say(ok: bool, what: String) -> void:
	bad += int(not ok)
	print("%s %s: %s" % ["ok  " if ok else "BAD ", Profile.player_name(), what])


func until(f: Callable, secs: float) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if f.call():
			return true
		await get_tree().create_timer(0.05).timeout
	return false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	t = town.together
	l = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	if not Net.is_host():                                             # (it's winter in the host's town: that once dug over the garden of whoever came)
		town.garden._all()["beds"][2] = ["carrot", 1, 0]
		l.today["feast_done"] = l.day
	l.save()
	if Net.is_host():
		await _host()
	else:
		await _friend()
	print("RESULT %s: %d BAD" % [Profile.player_name(), bad])
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()


## A bot at the table, a little careless
func _bat() -> void:
	var ball_ := -1
	var off := 0.0
	while t.game != null and is_instance_valid(t.game) and not t.game.over:
		var g: Control = t.game
		if g.rally != ball_:                                              # (one ball in three it misses)
			ball_ = g.rally
			off = 0.6 if randf() < 0.33 else randf_range(-0.2, 0.2)
		g.set_meta("bat", clampf((g.to if g.dir < 0 else 0.0) + off, -1.1, 1.1))
		await get_tree().process_frame


func _host() -> void:
	l.day = 28
	l.minute = 900
	l.paint_sky()
	var n := int(Settings.arg("friends", "1"))
	town.wardrobe._all()["own"] = ["hussar"]
	town.wardrobe.put_on("hussar")
	town.walker.place(Vector3(58, town.floor_at(58, 33) + 0.2, 33), 0.0)
	say(await until(func() -> bool: return t.people.size() == n, 60), "%d came" % n)
	say(await until(func() -> bool: return t.people.values().all(func(p: Node3D) -> bool: return p._wears != ""), 12), "I see what they wear: %s" % str(t.people.values().map(func(p: Node3D) -> String: return p._wears)))
	if Settings.has_arg("again"):
		say(await until(func() -> bool: return t.people.is_empty(), 60), "and they've gone")
		return
	var id: int = t.people.keys()[0]
	say(await until(func() -> bool: return t.people.values().any(func(p: Node3D) -> bool: return p._wave_t > 0.0), 30), "somebody waves")
	t.wave()
	if n == 1:
		say(await until(func() -> bool: return t.people[id].riding == 500, 30), "my friend's on a bicycle")
		say(await until(func() -> bool: return t.people.has(id) and t.people[id].riding == 0 and t.people[id].global_position.distance_to(town.makers._y(town.makers.TABLE)) < 20.0, 30), "and at the table")
		t.pong_ask(id)
		say(await until(func() -> bool: return t.game != null, 20), "ping-pong!")
		_bat()
		say(await until(func() -> bool: return t.game == null or t.game.over, 100), "the match is over")
		if t.game:
			print("SCORE host %d %d" % [t.game.mine, t.game.theirs])
			say(maxi(t.game.mine, t.game.theirs) >= 7, "to seven: %d : %d, the longest rally %d" % [t.game.mine, t.game.theirs, t.game.longest])
			town.hud.close()
	l.day = 29
	l.minute = 500
	say(await until(func() -> bool: return t.people.is_empty(), 60), "they've gone home")


func _friend() -> void:
	var mine: int = l.day
	say(await until(func() -> bool: return t._welcomed, 30), "let in")
	say(await until(func() -> bool: return t.people.size() == int(Settings.arg("friends", "1")), 40), "I see everybody")
	say(await until(func() -> bool: return l.day == 28 and absf(l.minute - 900) < 90.0, 10), "it's their day here: %s, %s" % [l.Year.text(l.day)[0], l.clock()])
	say(await until(func() -> bool: return t.people.has(1) and "hussar" in t.people[1]._wears, 12), "the host's a hussar")
	town.wardrobe._all()["own"] = ["krakow"]
	town.wardrobe.put_on("krakow")
	if Settings.has_arg("again"):
		say(l.money == int(Settings.arg("money", "77")), "my money was still here: %d" % l.money)
		await get_tree().create_timer(3.0).timeout
		Net.leave(false)
		return
	await get_tree().create_timer(3.0).timeout
	t.wave()
	if Settings.arg("friends", "1") == "1":
		town.walker.place(Vector3(56, town.floor_at(56, 38) + 0.2, 38), 0.0)
		town.bikes.get_on("rack")
		say(await until(func() -> bool: return t.people[1]._wave_t > 0.0, 20), "the host waves back")
		await get_tree().create_timer(1.5).timeout
		town.bikes.get_off()
		town.walker.place(Vector3(62, town.floor_at(62, 34) + 0.2, 34), 0.0)
		say(await until(func() -> bool: return town.hud.page == "ask", 40), "they want to play")
		(town.hud._page.find_child("Way1", true, false) as Button).pressed.emit()
		say(await until(func() -> bool: return t.game != null, 5), "I'm at the table")
		_bat()
		say(await until(func() -> bool: return t.game == null or t.game.over, 100), "the match is over")
		if t.game:
			print("SCORE friend %d %d" % [t.game.theirs, t.game.mine])
			town.hud.close()
	say(await until(func() -> bool: return l.day == 29, 20), "a new day in their town")
	l.money = 77
	l.to_bed()
	say(l.day == 29, "only the host says when it's morning")
	l.save()
	say(int(Profile.data["life"]["day"]) == mine and int(Profile.data["life"]["money"]) == 77, "at home it's still day %d, and my money's mine" % mine)
	say(town.garden.bed(2)[0] == "carrot" and int(Profile.data["life"]["today"].get("feast_done", 0)) == mine, "and my carrots, and what I'd done today")
	await get_tree().create_timer(0.6).timeout
	Net.leave(false)
