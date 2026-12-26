extends "res://tests/play6.gd"
## The story round the year (--test=story --story --profile=t_story_x --part=begin|sleep|end|empty|home): one minute past midnight, the letter, bed; New Year's Eve, the three pages, the great parade, the train, and back again.
## In a window with --shots it takes pictures: shots/story_*.png

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	await call(str(Settings.arg("part")))
	_end()


func pic(n: String) -> void:
	if Settings.has_arg("shots"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/story_%s.png" % n)


func begin() -> void:
	await wait(0.6)
	ok(h.page == "play" and h._page.scene == "arrival" and l.day == 1 and l.minute < 5.0, "New Year's Day, %s: the Rynek's dancing" % l.clock())
	for i in 3:
		await wait(2.2)
		await pic("arrive%d" % i)
		await key(KEY_SPACE)
	await wait(0.6)
	ok(h.page == "" and town.flat.inside(w.global_position) and w.cam.current and l.minute < 10.0, "in my flat, at %s" % l.clock())
	await pic("flat")
	await go(town.flat.table(), 0.7)
	await key(KEY_F)
	ok(h.page == "card" and l.told.has("letter"), "Grandma's letter")
	await wait(0.3)
	await pic("letter")
	await key(KEY_F)
	await wait(0.2)
	ok(h.page == "" and not l.guide.is_empty() and l.guide[1].distance_to(town.flat.bed()) < 0.1, "and the light shows me my bed")
	l.save()
	var kept: Dictionary = Profile.data["life"].duplicate(true)               # (closed and opened again in the night)
	ok(float(kept["minute"]) < 60.0 and kept["told"].has("first_night"), "it's kept, too")
	await key(KEY_N)
	ok(h._ideas[0][0][0] == "Go to bed", "What now? %s" % h._ideas[0][0][0])
	await key(KEY_ESCAPE)
	await go(town.flat.table() + (town.flat.bed() - town.flat.table()) * Vector3(0.5, 0, 0.5), 0.6)
	await go(town.flat.bed(), 0.6)
	await key(KEY_F)
	await wait(3.0)
	ok(l.day == 1 and l.minute >= 450.0 and l.minute < 460.0 and h.page == "now", "morning, and it's still New Year's Day: %s, %s" % [l.Year.text(l.day)[0], l.clock()])
	await pic("now")
	await key(KEY_1)
	ok(h.page == "", "and off I go")
	l.minute = 1300.0
	l.to_bed()
	await wait(3.0)
	ok(l.day == 2, "the next night's a real one: day %d" % l.day)


func _life(day: int, stars: Dictionary, more := {}) -> void:
	var told := {"letter": true, "how_all": true}
	told.merge(more)
	Profile.data["life"] = {"day": day, "minute": 600.0, "money": 50, "told": told, "stars": stars, "been": ["The Rynek", "The museum"], "home": ["ryebread", "milk", "butter"]}
	l._load()
	town.feasts._day = -1
	h.refresh()
	await wait(0.4)
	if h.page == "play":
		h.close()
		await wait(0.2)


const MANY := {"bolek": 3, "walenty": 3, "zuzia": 3, "antek": 2, "roza": 2, "kuba": 1, "magda": 3, "krysia": 2, "lila": 1, "gustaw": 3, "hela": 1, "stach": 2, "antoni": 1, "alicja": 2, "fryderyk": 1, "klara": 2, "jadzia": 3, "ania": 2, "zenek": 1, "history": 2, "sky": 1}

func end() -> void:
	await _life(29, MANY)
	l.told["feast"] = {"id": "newyear", "day": 29, "step": town.feasts.Data.LIST["newyear"]["steps"].size() - 1, "left": []}
	town.feasts.step_done()                                                   # (the bells have rung: playyear.gd plays all of it)
	await wait(0.4)
	ok(h.page == "card" and str(l.told.get("year")) == "due", "happy New Year")
	while h.page != "year" and h.page != "":
		await key(KEY_ESCAPE)
		await wait(0.3)
	var t := 0.0
	while h.page != "year" and t < 12.0:
		t += 0.2
		await wait(0.2)
		if h.page == "card":
			h.close()
	ok(h.page == "year", "the year's pages come by themselves")
	for i in 3:
		await wait(0.3)
		await pic("year%d" % (i + 1))
		await press("Next")
		await wait(0.2)
	ok(h.page == "ask" and str(l.told["year"]) == "seen", "and now?")
	await pic("choice")
	await press("Way1")
	ok(h.page == "", "I'm staying for the parade")
	l.minute = 1300.0
	l.to_bed()
	await wait(3.0)
	if h.page == "ask":
		await key(KEY_ESCAPE)
	ok(l.day == 30 and l.Year.feast(l.day) == "parade", "6 January")
	l.told["feast"] = {"id": "parade", "day": 30, "step": town.feasts.Data.LIST["parade"]["steps"].size() - 1, "left": []}
	town.feasts.step_done()
	t = 0.0
	while h.page != "ask" and t < 12.0:
		t += 0.2
		await wait(0.2)
		if h.page == "card":
			h.close()
	ok(h.page == "ask", "after the parade: the train, or a while longer?")
	await press("Way2")
	await home()


## The train, whoever's there
func home() -> void:
	if h.page != "play":
		await _life(35, MANY, {"year": "seen"})
		w.place(l.folk["renata"].global_position + Vector3(-1.2, 0.2, 0.6), 0.0)
		await wait(0.4)
		var d: Vector3 = l.folk["renata"].global_position - w.global_position
		w.rotation.y = atan2(-d.x, -d.z)
		await wait(0.2)
		await key(KEY_F)
		ok(h.page == "ask", "Pani Renata's kept a ticket for me")
		await press("Way1")
		ok(h.page == "", "not yet (%s)" % h.page)
		await key(KEY_F)
		await press("Way2")
	await wait(0.6)
	var g: Control = h._page
	ok(h.page == "play" and g.scene == "farewell" and g.actors.size() >= 5, "%d have come to the station" % g.actors.size())
	var n := 0
	while h.page == "play" and n < 20:
		await wait(3.2 if Settings.has_arg("shots") else 0.5)
		if is_instance_valid(g) and h._page == g:
			if n in [3]:
				ok(str(g.lines[n][0]) != "", "%s: %s" % [g.lines[n][0], g.said[1]])
			await pic("bye%d" % n)
			await key(KEY_SPACE)
		n += 1
	await wait(0.5)
	ok(h.page == "end" and int(l.told["left"]) == 1, "the end, after %d pictures" % n)
	await pic("the_end")
	var day: int = l.day
	await press("Back")
	await wait(0.3)
	ok(h.page == "" and w.cam.current and not w.frozen and town.flat.inside(w.global_position) and l.minute < 460.0, "and back: in my flat, day %d, %s" % [day, l.clock()])
	ok(l.stars["bolek"] == MANY["bolek"] and l.home.size() == 3, "nothing's lost")
	ok(l.folk["renata"].visible and l.folk["zuzia"].visible, "everybody's where they were")
	await wait(2.0)
	ok(h.page == "", "and nobody asks again")


## Slept through New Year's Eve, and never met anybody
func empty() -> void:
	await _life(29, {})
	l.minute = 1310.0
	l.to_bed()
	await wait(3.0)
	var t := 0.0
	while h.page != "year" and t < 12.0:
		t += 0.2
		await wait(0.2)
		if h.page in ["ask", "card"]:
			h.close()
	ok(h.page == "year" and l.day == 30, "the year's pages, the morning after")
	for i in 3:
		await wait(0.2)
		await pic("none%d" % (i + 1))
		await press("Next")
	await wait(0.2)
	ok(h.page == "ask", "and now?")
	await press("Way2")
	await wait(0.5)
	ok(h._page.actors.size() == 5, "even then five people come to wave")
	await key(KEY_ESCAPE)                                                      # (all of it at once)
	await wait(0.6)
	ok(h.page == "end", "Esc: to the last page")
