extends Node
## Your life in Racibórz (/root/Town/Life): the clock and the days, your money, your basket, what stands in your flat, the job you've taken, the places you've been, and what F does where you are.
## Kept in Profile.data["life"] and saved whenever something changes. Nothing here can be lost or failed: what you miss comes round again.
##   use(): F        offer(): what F would do, [English, Polish] or []        ideas(): the three things "What now?" suggests        lead(...): shows the way somewhere

const Foods := preload("res://scripts/data/foods.gd")
const People := preload("res://scripts/data/people.gd")
const Places := preload("res://scripts/data/places.gd")
const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const Year := preload("res://scripts/data/year.gd")
const PACE := 1.2                     # minutes of the game in a second: a day from half past seven to ten in the evening takes twelve minutes (asked: the year goes by fast)
const LATE := 22 * 60                 # then the clock waits until you've gone to bed
const MORNING := 7 * 60 + 30
const YearEnd := preload("res://scripts/year_end.gd")
const Memories := preload("res://scripts/memories.gd")
const OWN_BIKE := 45                  # what the blue bicycle costs
## The light at each hour: [minute, zenith, horizon, haze, how bright the sky, the light from all round, the sun, its colour, how high it stands, where, fog, lit windows]
const SKY := [
	[330, Color(0.10, 0.16, 0.34), Color(0.52, 0.42, 0.48), Color(0.40, 0.40, 0.50), 0.50, 0.95, 0.35, Color(1.0, 0.70, 0.52), 4.0, -70.0, 0.0016, 0.6],
	[420, Color(0.24, 0.42, 0.74), Color(0.98, 0.80, 0.62), Color(0.88, 0.78, 0.70), 0.88, 0.85, 1.7, Color(1.0, 0.82, 0.62), 13.0, -52.0, 0.0011, 0.0],
	[540, Color(0.22, 0.42, 0.80), Color(0.76, 0.84, 0.92), Color(0.82, 0.86, 0.90), 1.0, 0.80, 2.15, Color(1.0, 0.92, 0.80), 30.0, -28.0, 0.00035, 0.0],
	[780, Color(0.20, 0.41, 0.80), Color(0.70, 0.81, 0.93), Color(0.78, 0.84, 0.90), 1.0, 0.74, 2.05, Color(1.0, 0.95, 0.86), 50.0, 20.0, 0.00022, 0.0],
	[1020, Color(0.22, 0.40, 0.74), Color(0.80, 0.82, 0.84), Color(0.84, 0.82, 0.80), 0.98, 0.85, 2.4, Color(1.0, 0.90, 0.74), 32.0, 66.0, 0.00028, 0.0],
	[1170, Color(0.18, 0.27, 0.52), Color(1.0, 0.68, 0.42), Color(0.84, 0.62, 0.50), 0.76, 1.10, 1.6, Color(1.0, 0.68, 0.40), 9.0, 96.0, 0.0007, 0.25],
	[1240, Color(0.09, 0.13, 0.30), Color(0.58, 0.40, 0.44), Color(0.34, 0.32, 0.42), 0.80, 3.6, 0.70, Color(1.0, 0.62, 0.44), 6.0, 104.0, 0.0010, 0.8],
	[1300, Color(0.040, 0.060, 0.15), Color(0.12, 0.16, 0.28), Color(0.10, 0.13, 0.21), 0.46, 6.5, 0.85, Color(0.62, 0.74, 1.0), 44.0, 200.0, 0.0011, 1.0],
]

signal changed

var town: Node3D
var day := 1
var minute := float(MORNING)
var money := 20
var bag: Array = []
var home: Array = []
var been: Array = []                  # names of places
var told := {}                        # things you've already been told: "letter", "thanks_zofia"...
var BAG := 8                          # so much fits into your basket (more with a bicycle of your own)
var round_: Array = []                # who's waiting for the loaves you're carrying
var job := "":                        # the next of them, or ""
	get: return round_[0] if not round_.is_empty() else ""
var warm := 0.0                       # how long the bread stays warm (seconds)
var warm_all := 1.0
var loaves := 0                       # how many you've taken to people
var hot := 0                          # and how many of them were still warm
var stars := {}                       # who -> 0 to 3
var today := {}                       # who -> how often you've played with them today (each time pays a little less)
var pocket := {}                      # small things: feed, grain, kibble, stick, leaf -> how many
var seen := {}                        # animals in the spotter's book -> the day
var figa: Node3D                      # Pan Walenty's monkey, and his accordion
var box: Node3D
var guide: Array = []                 # [[English, Polish], Vector3]: where the pillar of light stands
var trail: Array = []                 # the way there, corner by corner (ways.gd)
var folk := {}                        # who -> their figure
var _pillar: MeshInstance3D
var _sky_t := 0.0
var _look_t := 0.0
var _too: Array = []                  # other(): what E does
var _here: Array = []                 # offer(), looked up a few times a second


static func saves() -> bool:
	return not Settings.has_arg("test") or Settings.has_arg("profile")


func begin() -> void:
	_load()
	for who: String in People.LIST:
		if str(People.LIST[who].get("map", "centre")) == town.map:
			_stand(who)
	if town.map == "centre":
		_furnish()
	else:
		today["forest"] = 1
	town.bikes.bring_home()
	town.hud.refresh()
	paint_sky()
	var to: Array = Places.arrive
	Places.arrive = []
	if not to.is_empty():
		put_at(to)
	elif town.flat and not Settings.has_arg("place"):
		town.walker.place(town.flat.start(), town.flat.start_way())
	if not told.has("letter") and town.flat and to.is_empty() and _story() and not guest() and day == 1 and Year.slot(day) == 1 and minute < 300.0:          # (one minute past midnight, on New Year's Day)
		YearEnd.arrive.call_deferred(town)
	elif not told.has("letter") and town.flat and to.is_empty():
		town.hud.tell("Your new flat! There's a letter on the table.", "Twoje nowe mieszkanie! Na stole leży list.")
		lead([["The letter", "List"], town.flat.table()])
	elif to.is_empty() and not guest() and not Settings.has_arg("test"):          # back again: what was going on?
		get_tree().create_timer(1.5, false).timeout.connect(func() -> void:
			if town.hud.page != "" or guest():
				return
			if job != "":
				_lead_on()
			else:
				morning())


# ------------------------------------------------------------------ keeping it
func _load() -> void:
	var d: Dictionary = Profile.data["life"] if saves() else {}
	day = maxi(1, int(d.get("day", first_day())))
	Year.base = [day, day, 0]
	var c: Variant = d.get("cal")                                    # (which date it is: free days, or another month; not in saves from before 0.9.8)
	if c is Array and c.size() == 3 and int(c[0]) == day:
		Year.base = [day, clampi(int(c[1]), 1, 9000), clampi(int(c[2]), 0, 60)]
	minute = clampf(float(d.get("minute", 1.0 if _story() and d.is_empty() else float(MORNING))), 0.0, LATE)
	money = maxi(0, int(d.get("money", 20)))
	loaves = maxi(0, int(d.get("loaves", 0)))
	hot = maxi(0, int(d.get("hot", 0)))
	for q: Array in [["round", []], ["bag", []], ["home", []], ["been", []], ["stars", {}], ["pocket", {}], ["seen", {}]]:          # (somebody's been at the file)
		if typeof(d.get(q[0], q[1])) != typeof(q[1]):
			d.erase(q[0])
	round_ = (d.get("round", []) as Array).filter(func(s: Variant) -> bool: return People.LIST.has(str(s)) and People.LIST[str(s)].has("loaf"))
	stars.clear()
	for k: Variant in d.get("stars", {}):
		stars[str(k)] = clampi(int(d["stars"][k]), 0, 3)
	today = d.get("today", {}) if d.get("today") is Dictionary else {}
	pocket.clear()
	for k: Variant in d.get("pocket", {}):
		pocket[str(k)] = clampi(int(d["pocket"][k]), 0, 99)
	seen.clear()
	for k: Variant in d.get("seen", {}):
		seen[str(k)] = int(d["seen"][k])
	town.snaps.unpack(d.get("photos"))
	told = d.get("told", {}) if d.get("told") is Dictionary else {}
	for q: Array in [["bag", bag], ["home", home]]:
		q[1].clear()
		for f: Variant in d.get(q[0], []):
			if Foods.LIST.has(str(f)) and not (q[0] == "home" and str(f) in home):
				q[1].append(str(f))
	been = (d.get("been", []) as Array).map(func(s: Variant) -> String: return str(s))
	if home.size() >= Foods.LIST.size() and not told.has("grandma"):          # (full before she could come: up to 0.9.0 she never did)
		told["grandma"] = "coming"
	if int(today.get("feast_done", 0)) == 1:                          # (0.9.0 only said yes)
		today["feast_done"] = day


## The story's beginning is for people who play; tests start in the morning, unless they ask for it (--story)
func _story() -> bool:
	return not Settings.has_arg("test") or Settings.has_arg("story")


## New Year's Day. Tests of things there are only in summer begin in July (--day=14), unless they say otherwise
func first_day() -> int:
	if Settings.has_arg("day"):
		return int(Settings.arg("day"))
	return 14 if Settings.has_arg("test") and not str(Settings.arg("test")) in ["play", "play2", "playyear", "story", "filmplay"] else 1


func is_open(what: String) -> bool:
	return Year.open(what, day)


## In a friend's town (Wi-Fi) it's their day and their clock; your own calendar waits at home, and everything you earn is yours
var _own: Array = []                                                       # [my day, my minute, what I'd done today] while I'm visiting
func guest() -> bool:
	return Net.is_online() and not multiplayer.is_server()


## The day in your own calendar, at home or away: for whatever has to wait until tomorrow
func my_day() -> int:
	return day if _own.is_empty() else int(_own[0])


## Today's mark on something that has to wait for another day (watered, sent to the church): in a friend's town their days count, but never as if they were yours
func stamp() -> int:
	return -day if guest() else day


func visit(d: int, m: float, slot := 0, free := 0) -> void:
	var came := _own.is_empty()
	if came:
		_own = [day, minute, today.duplicate(true), Year.base.duplicate()]
	var other := d != day
	if other and not came and day == int(_own[0]):                    # (it was the same day as at home: what's been done counts there, too)
		_own[2] = today.duplicate(true)
	day = d
	Year.base = [d, slot if slot > 0 else d, free]
	if other or absf(minute - m) > 4.0:
		minute = m
		paint_sky()
	if other:
		_fresh(not came)
		new_morning()
		town.hud.tell("A new day: %s" % Year.text(day)[0], "Nowy dzień: %s" % Year.text(day)[1])


func save() -> void:
	changed.emit()
	if town.hud:
		town.hud.refresh()
	if saves() and not gone:
		Profile.data["life"] = {"cal": Year.base.duplicate() if _own.is_empty() else _own[3], "day": day if _own.is_empty() else _own[0], "minute": minute if _own.is_empty() else _own[1], "money": money, "loaves": loaves, "hot": hot, "round": round_, "stars": stars, "today": today if _own.is_empty() or day == int(_own[0]) else _own[2], "pocket": pocket, "seen": seen, "told": told, "bag": bag, "home": home, "been": been, "photos": town.snaps.pack()}
		Profile.save()
		if Profile.failed and not _warned and town.hud:
			_warned = true
			town.hud.tell("I can't save the game! Is the disk full?", "Nie mogę zapisać gry! Może dysk jest pełny?")


var _warned := false
var gone := false                       # another save's been chosen: this one isn't written any more


# ------------------------------------------------------------------ the clock
func part_of_day() -> String:
	var m := sun_minute()
	return "night" if m >= 1265 or m < 330 else ("dawn" if m < 450 else ("dusk" if m >= 1150 else "day"))


## The hour as the sun sees it: in winter it's dark at four, in June light until nine. Everything about light and dusk asks this
var mood := -1.0                       # (a game that wants its own hour: the tower at night, the White Lady's dusk)
func sun_minute() -> float:
	if mood >= 0.0:
		return mood
	var s := float(Year.sunset(day))
	if minute <= 720.0:
		return minute
	return remap(minute, 720.0, s, 720.0, 1170.0) if minute < s else minf(1320.0, 1170.0 + (minute - s) * 1.35)


func clock() -> String:
	return "%d:%02d" % [int(minute) / 60, int(minute) % 60 / 5 * 5 if minute >= 5.0 else int(minute)]


func weekday() -> int:
	return Year.weekday(day)


func late() -> bool:
	return minute >= 21 * 60 or minute < 300.0


func to_bed(free := false) -> void:
	if guest():
		town.hud.tell("In this town %s says when it's morning." % Net.player_name(1), "W tym mieście o poranku decyduje %s." % Net.player_name(1))
		return
	next_day(free)
	if town.walker.ride != "bike":
		if town.bikes.own_now:                                         # (it's brought to your door: not a second one, red and slow)
			town.bikes._gone()
		town.bikes.own_now = false
	town.bikes.bring_home()
	paint_sky()
	save()
	new_morning()
	town.hud.good_night(day)


## In your bed, or on a bench
func next_day(free := false) -> void:
	if minute < 300.0:                                             # (after midnight: the same day, only later)
		minute = MORNING
		return
	if Year.feast(day) == "newyear":                                # (slept through the bells: the year's over all the same)
		YearEnd.over(self)
	var month: int = Year.at(day)[0]
	var s := Year.slot(day)
	var f := Year.spare(day)
	day += 1
	Year.base = [day, s, f + 1] if free else [day, s + 1, 0]
	minute = MORNING
	_fresh(true)
	if Year.at(day)[0] != month and not guest():                   # (a new month: a save point by itself)
		_mark_month.call_deferred()


func _mark_month() -> void:
	if saves():
		save()
		var m: Array = Year.IN[Year.at(day)[0]]
		Memories.keep(["The beginning of %s" % m[0], "Początek miesiąca: %s" % m[1]], true)


## To the first day of a month, with everything you have (asked: "the ability to start a month")
func jump(month: int) -> void:
	if Net.is_online():
		return
	save()
	Memories.keep(["Before you turned the pages of the calendar", "Przed zmianą miesiąca"], true)
	alight()
	round_.clear()
	var to := Year.first_of(month, day)
	day += 1
	Year.base = [day, to, 0]
	minute = MORNING
	_fresh(true)
	if town.flat:
		town.walker.place(town.flat.start(), town.flat.start_way())
	paint_sky()
	save()
	new_morning()
	town.hud.good_night(day, false)


func _fresh(slept: bool) -> void:
	today.clear()
	var t: Dictionary = _tired()
	for k: Variant in t.keys() if slept else []:                   # (by and by it's fun again, and pays)
		t[k] = maxf(0.0, float(t[k]) - 2.0)
		if t[k] <= 0.0:
			t.erase(k)


## Before evening, or with somebody still waiting: are you sure? (F by the bed at half past seven used to end the day, feast and all)
func _bed_asks() -> void:
	var f: Dictionary = town.feasts.info()
	var waiting: bool = not f.is_empty() and not town.feasts.done_today()
	if guest() or told.has("how_all") or (not waiting and (minute >= 17 * 60 or minute < 300.0)):
		_tomorrow()
		return
	var why := ["The day isn't over yet. Sleep until tomorrow?", "Dzień jeszcze się nie skończył. Spać do jutra?"]
	if waiting:
		why = ["It's still %s today! If you go to bed now, it'll be over. Sleep anyway?" % (f["name"][0] as String).trim_suffix("!"), "Dzisiejsze święto (%s) jeszcze trwa! Jeśli teraz zaśniesz, ominie cię. Mimo to spać?" % (f["name"][1] as String).trim_suffix("!")]
	town.hud.ask(["To bed already?", "Już do łóżka?"], why, [["Not yet", "Jeszcze nie", func() -> void: pass], ["Good night!", "Dobranoc!", _tomorrow]])


## On to the next date, or a free day in between (asked: "so you can still free roam, play more before you have to leave")
func _tomorrow() -> void:
	if guest() or told.has("how_all") or minute < 300.0 or Year.room_for(day) < 1:
		to_bed()
		return
	var s := Year.slot(day) + 1
	var was: Array = Year.base
	Year.base = [day + 1, s, 0]                                     # (how tomorrow would be called, one way and the other)
	var on: Array = Year.text(day + 1)
	var fe := Year.feast(day + 1)
	Year.base = [day + 1, s - 1, int(was[2] if day == int(was[0]) else 0) + 1]
	var off: Array = Year.text(day + 1)
	Year.base = was
	var nm: Array = town.feasts.Data.LIST[fe]["name"] if fe != "" and town.feasts else ["", ""]
	town.hud.ask(["What shall tomorrow be?", "Jaki ma być jutrzejszy dzień?"], ["There's no hurry. Before the next date in the calendar you can have as many free days as you like: for friends, games and your shelves.", "Nie ma pośpiechu. Przed następną datą w kalendarzu możesz mieć jeszcze wolne dni: na przyjaciół, gry i półki w mieszkaniu."], [
		["On to %s%s" % [on[0], ": " + (nm[0] as String).trim_suffix("!") if fe != "" else ""], "Dalej: %s%s" % [on[1], ", " + (nm[1] as String).trim_suffix("!") if fe != "" else ""], to_bed.bind(false)],
		["A free day: %s" % off[0], "Wolny dzień: %s" % off[1], to_bed.bind(true)]])


## Whatever begins anew with the day
func new_morning() -> void:
	lead([])
	if town.maluch:
		town.maluch.go_home()
	if town.wardrobe:
		town.wardrobe.new_day()
	if town.garden:
		town.garden.show_beds()


## After the good night: what day it is, and who needs a hand
func morning() -> void:
	if told.has("first_night"):                                      # (the key that matters most, learnt by using it)
		told.erase("first_night")
		town.hud.open("now")
		return
	var f: Dictionary = town.feasts.info()
	if f.is_empty() or town.feasts.done_today():
		if Year.spare(day) > 0:
			town.hud.tell("A free day, all yours! N has some ideas.", "Wolny dzień, cały dla ciebie! Pod N są pomysły.")
			return
		var i := 1
		while i < 4 and Year.feast(day + i) == "":
			i += 1
		if Year.feast(day + i) != "" and town.map == "centre":
			var n: Array = town.feasts.Data.LIST[Year.feast(day + i)]["name"]
			town.hud.tell("Today's free. Next comes: %s." % n[0], "Dziś masz wolne. Następne święto: %s." % n[1])
		return
	var who: String = f["who"]
	town.hud.ask([Year.text(day)[0], Year.text(day)[1]], ["Today: %s! %s needs a hand." % [(f["name"][0] as String).trim_suffix("!"), People.LIST[who]["name"]], "Dziś: %s! %s potrzebuje pomocy." % [(f["name"][1] as String).trim_suffix("!"), People.LIST[who]["name"]]], [["Show me the way!", "Pokaż mi drogę!", town.feasts.show_way], ["Later", "Później", func() -> void: pass]])


func paint_sky() -> void:
	var m := clampf(sun_minute(), SKY[0][0], SKY[-1][0])
	var i := 0
	while i < SKY.size() - 2 and m > SKY[i + 1][0]:
		i += 1
	var k := inverse_lerp(SKY[i][0], SKY[i + 1][0], m)
	k = smoothstep(0.0, 1.0, k)
	var v: Array = []
	for j in SKY[i].size():
		v.append(lerp(SKY[i][j], SKY[i + 1][j], k))
	if i == SKY.size() - 2:                                       # (the sun's gone down, and the moon comes up on the other side: never through the middle)
		v[8] = lerpf(SKY[i][8], -6.0, k * 2.0) if k < 0.5 else lerpf(20.0, SKY[i + 1][8], k * 2.0 - 1.0)
		v[9] = SKY[i][9] if k < 0.5 else SKY[i + 1][9]
		v[6] = lerpf(SKY[i][6], 0.0, k * 2.0) if k < 0.5 else lerpf(0.0, SKY[i + 1][6], k * 2.0 - 1.0)
	var env: Environment = town._env.environment
	var sky: ShaderMaterial = env.sky.sky_material
	sky.set_shader_parameter("zenith_color", v[1])
	sky.set_shader_parameter("horizon_color", v[2])
	sky.set_shader_parameter("haze_color", v[3])
	sky.set_shader_parameter("sky_energy", v[4])
	sky.set_shader_parameter("overcast_color", (v[3] as Color).lerp(v[2], 0.4))
	env.fog_light_color = v[3]
	env.fog_light_energy = v[4]
	env.fog_density = v[10]
	town.sun.light_color = v[7]
	town.sun.light_energy = v[6]
	town.sun.rotation = Vector3(-deg_to_rad(v[8]), deg_to_rad(v[9]), 0)
	town._walls.set_shader_parameter("night", v[11])
	town._walls.set_shader_parameter("sun", town.sun.global_basis.z)
	_bounce = clampf(float(v[6]) / 2.4, 0.0, 1.0) * (1.0 - float(v[11]))
	_dark = v[11]
	_eyes(0.0)


## The street lamps nearest to you give light after dark (a few lights that move with you: a lamp each would be too much for a laptop)
var _dark := 0.0
var _bounce := 1.0                            # by day the shade isn't only blue: walls and paving that the sun shines on throw warm light back (after Hold the Line)
# how deep in the wood you are: your eyes get used to it
var _shade := 0.0
var _lit: Array[OmniLight3D] = []
func _street_lamps() -> void:
	if _lit.is_empty():
		for i in 6:
			var o := OmniLight3D.new()
			o.light_color = Color(1.0, 0.76, 0.46)
			o.omni_range = 13.0
			o.omni_attenuation = 1.2
			add_child(o)
			_lit.append(o)
	if town.lamp_glow:
		town.lamp_glow.emission_energy_multiplier = 3.0 * _dark
	var p: Vector3 = town.walker.global_position
	var near_: Array = town.lamp_spots.filter(func(q: Vector3) -> bool: return absf(q.x - p.x) < 60.0 and absf(q.z - p.z) < 60.0)
	near_.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(p) < b.distance_squared_to(p))
	for i in _lit.size():
		_lit[i].visible = _dark > 0.3 and i < near_.size() and i < int(Settings.of("lamps"))
		if _lit[i].visible:
			_lit[i].global_position = near_[i]
			_lit[i].light_energy = 2.6 * _dark * clampf((62.0 - near_[i].distance_to(p)) / 25.0, 0.0, 1.0)


## Under the trees your eyes get used to the shade; after dark you carry a torch
var _torch: OmniLight3D
func _eyes(dt: float) -> void:
	if _torch == null and town.walker:
		_torch = OmniLight3D.new()
		_torch.light_color = Color(1.0, 0.86, 0.66)
		_torch.omni_range = 12.0
		_torch.omni_attenuation = 1.1
		_torch.position = Vector3(0.25, -0.1, -0.5)
		town.walker.cam.add_child(_torch)
	if _torch:
		_torch.light_energy = 1.5 * clampf((_dark - 0.35) * 2.0, 0.0, 1.0)
		_torch.visible = _torch.light_energy > 0.01
		if town.rooms and town.rooms.inside(town.walker.cam.global_position) != "":
			_torch.visible = false
	if town.walker and not (town.rooms and town.rooms.inside(town.walker.cam.global_position) != ""):
		var eye: Vector3 = town.walker.cam.global_position
		_shade = move_toward(_shade, clampf(town.pixel(1, eye.x, eye.z).b, 0.0, 1.0), dt * 0.8)
	var night := clampf((_dark - 0.3) / 0.6, 0.0, 1.0)            # (all the light from round about comes from the sky's picture; in the shade and at night some of our own is mixed in)
	var env: Environment = town._env.environment
	var own := maxf(_shade, night)
	env.ambient_light_sky_contribution = 1.0 - maxf(0.6 * own, 0.45 * _bounce)
	env.ambient_light_color = Color(0.92, 0.83, 0.70).lerp(Color(0.72, 0.80, 0.70), _shade).lerp(Color(0.40, 0.52, 0.85), night)
	env.ambient_light_energy = lerpf(lerpf(1.08, 2.1, _shade), 0.85, night)


var asking := 0.0                                                          # the train, or a while longer? (after the great parade)
var _year_t := 0.0
func _process(dt: float) -> void:
	if minute < LATE:
		var was := int(minute)
		minute = minf(LATE, minute + dt * PACE)
		if was < 21 * 60 and int(minute) >= 21 * 60:
			town.hud.tell("It's getting late. Your bed's waiting, whenever you like.", "Robi się późno. Łóżko już na ciebie czeka, kiedy zechcesz.")
		_sky_t -= dt
		if _sky_t <= 0.0:
			_sky_t = 1.5
			paint_sky()
	if job != "":
		warm = maxf(0.0, warm - dt)
	if str(told.get("year", "")) == "due" or asking > 0.0:             # (New Year's bells have rung: as soon as nothing else is on the screen)
		_year_t = _year_t + dt if town.hud.page == "" and _presents.is_empty() and not guest() and town.map == "centre" else 0.0
		if _year_t > 1.2:
			_year_t = 0.0
			if str(told.get("year", "")) == "due":
				YearEnd.pages(town)
			else:
				asking = 0.0
				YearEnd.choice(town)
	_eyes(dt)
	_trail(dt)
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.15
		_look_round()
		_street_lamps()
	for who: String in folk:                                      # they turn to you when you come near
		var f: Node3D = folk[who]
		var d: Vector3 = town.walker.global_position - f.global_position
		var near_: bool = Vector2(d.x, d.z).length() < 5.0 and f.state == "talk"
		f.talking = near_ and town.hud.speaker == People.LIST[who]["name"] and town.hud._speech_t > 2.5
		f.rotation.y = lerp_angle(f.rotation.y, atan2(-d.x, -d.z) if near_ else float(f.get_meta("way")), minf(1.0, dt * 4.0))


# ------------------------------------------------------------------ people
func _stand(who: String) -> void:
	var q: Dictionary = People.LIST[who]
	var f := Folk.new()
	f.setup(q["kind"], q["n"], str(q.get("age", "")))
	f.hold("")
	if q.has("kid"):
		town.Playground.small(f)
	if q.has("summer"):
		preload("res://scripts/summer.gd").wear(f, q["summer"], q.get("shorts", Color(0.12, 0.18, 0.36)), q["kind"] == "today_w", q.get("top", "shirt"))
		if who == "tomek":                                            # what lifeguards have on their backs
			var b := Label3D.new()
			b.text = "RATOWNIK"
			b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			b.font_size = 64
			b.pixel_size = 0.00072
			b.outline_size = 0
			b.position = Vector3(0, 1.27, 0.152)
			f._body.add_child(b)
	f.state = "talk"
	add_child(f)
	var p: Vector2 = q["at"]
	f.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	f.rotation.y = -deg_to_rad(q["look"])
	f.set_meta("way", f.rotation.y)
	folk[who] = f
	var l := Label3D.new()                                         # their name, when you're near enough to talk
	l.text = q["name"]
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 44
	l.pixel_size = 0.0036
	l.outline_size = 12
	l.outline_modulate = Color(0.08, 0.10, 0.20)
	l.position.y = 2.02
	l.visibility_range_end = 14.0
	l.layers = town.snaps.HIDE
	f.add_child(l)


## A stray and a person both within reach: is it the person you're looking at?
func _facing_somebody() -> bool:
	var who := near_person()
	if who == "":
		return false
	var w: Node3D = town.walker
	var at_ := _towards
	var best := -1.0
	for q: Array in town.critters.strays:
		if q[0].global_position.distance_to(w.global_position) < 2.7:
			best = maxf(best, at_.call(q[0].global_position))
	return at_.call(folk[who].global_position) >= best


## Whoever you're with: of two people side by side, the one you're looking at
func near_person() -> String:
	var best := ""
	var how_much := INF
	for who: String in folk:
		var d: float = folk[who].global_position.distance_to(town.walker.global_position) if folk[who].visible else INF
		if d < 3.2 and d - 1.5 * _towards(folk[who].global_position) < how_much:
			best = who
			how_much = d - 1.5 * _towards(folk[who].global_position)
	return best


# ------------------------------------------------------------------ what's here
func _look_round() -> void:
	_sort_out()
	var p: Vector3 = town.walker.global_position
	if not guide.is_empty() and Vector2(guide[1].x - p.x, guide[1].z - p.z).length() < 2.4:
		lead([])
	for q: Array in Places.LIST:
		if q[0] == town.map and not q[1][0] in been and not town.walker.flying and Vector2(q[2] - p.x, q[3] - p.z).length() < 14.0:
			been.append(q[1][0])
			money += 3
			save()
			Sfx.near("coin")
			town.hud.tell("A new place: %s!  +3 zł" % q[1][0], "Nowe miejsce: %s!  +3 zł" % q[1][1])
			break


func offer() -> Array:
	return _here


## What E does, if there's something else to do here as well (asked: a bicycle left beside somebody could never be got on again, F always talked to them)
func other() -> Array:
	return _too


const WHEELS := ["bike", "maluch", "ranch"]


## Everything there is to do here, sorted out between the two keys: F is what you're looking at, E always the bicycle (or the car, or the horse), or whatever comes second
func _sort_out() -> void:
	var all := _offers()
	var wheels := all.filter(func(h: Array) -> bool: return h[0].get_slice(":", 0) in WHEELS)
	var rest := all.filter(func(h: Array) -> bool: return not h in wheels)
	wheels.sort_custom(func(a: Array, b: Array) -> bool: return _towards(_where_is(a[0])) > _towards(_where_is(b[0])))
	_here = rest[0] if not rest.is_empty() else (wheels[0] if not wheels.is_empty() else [])
	_too = []
	if not wheels.is_empty() and not rest.is_empty():
		_too = wheels[0]
		if _facing(_where_is(wheels[0][0])):
			_here = wheels[0]
	elif rest.size() > 1:
		_too = rest[1]


func _where_is(what: String) -> Vector3:
	match what:
		"bike:left": return town.bikes.left.global_position
		"bike:mine": return town.bikes._mine.global_position
		"bike:rack": return town.bikes.rack(town.walker.global_position)
		"maluch:in": return town.maluch.car.global_position
		"ranch:mount": return town.ranch.horse.global_position
	return town.walker.global_position


## Looking at it, and more so than at whoever's standing here?
func _facing(p: Vector3) -> bool:
	var who := near_person()
	var it := _towards(p)
	return it > 0.8 and (who == "" or it > _towards(folk[who].global_position) + 0.1)


func _towards(p: Vector3) -> float:
	var w: Node3D = town.walker
	return (-w.global_basis.z).dot(((p - w.global_position) * Vector3(1, 0, 1)).normalized())


## All there is to do here, the more important first: [what the button does, English, Polish]
func _offers() -> Array:
	var out: Array = []
	var w: CharacterBody3D = town.walker
	if w.flying or not w.ride in ["", "bike"]:
		return []
	if w.ride == "bike":                                          # (from the saddle: whoever's waiting for bread, or plays something; E gets you off, and F when there's nobody)
		var by := near_person()
		if by in round_ or by != "" and People.LIST[by].has("game"):
			out.append(_to_say(by))
		return out + [["bike:off", "Get off the bicycle", "Zsiądź z roweru"]]
	var add := func(h: Array) -> void:
		if not h.is_empty() and not out.any(func(q: Array) -> bool: return q[0] == h[0]):
			out.append(h)
	if town.party:
		add.call(town.party.offer(w.global_position))
		if town.party.evening and not out.is_empty():
			return out
	if town.flat:
		for n: Node in [town.feasts, town.gear, town.fishing, town.wardrobe, town.flat]:            # (the chest, and the stove, before the shelves)
			add.call(n.offer(w.global_position))
		add.call(town.flat.pet(w.global_position))
	var c: Array = town.critters.offer(w.global_position)          # (a stray sits by somebody: it comes first)
	if not c.is_empty() and c[0] in ["critters:stray", "critters:hungry", "critters:feedcat"] and not _facing_somebody():
		out.append(c)
	for n: Node in [town.feasts, town.errands, town.gear, town.fishing]:                        # (a feast, the chest, the end of a jetty)
		if n:
			add.call(n.offer(w.global_position))
	add.call(_to_say(near_person()))
	add.call(c)                                                    # (looking at both: E feeds the cat)
	for n: Node in [town.garden, town.stars, town.playground, town.finds, town.walls, town.castle, town.reserve, town.rails] + town.houses + [town.maluch, town.ranch, town.bison, town.forest, town.critters, town.lido, town.sowa, town.museum, town.geo, town.bikes, town.bus]:
		if n:
			add.call(n.offer(w.global_position))
	if town.rooms:
		var room: String = town.rooms.inside(w.global_position)
		var k := room.trim_prefix("shop_")
		if Foods.SHOPS.has(k) and w.global_position.distance_to(town.rooms._counter(k)) < 3.0:
			out.append(["shop:" + k, "Shop: %s" % Foods.SHOPS[k]["name"][0], "Zrób zakupy %s" % Foods.SHOPS[k]["in"]])
		if k == "photo" and w.global_position.distance_to(town.rooms._counter(k)) < 3.0:
			out.append(["photos", "Show Pan Edek your pictures", "Pokaż panu Edkowi zdjęcia"] if told.has("camera") else ["photos", "Talk to Pan Edek", "Porozmawiaj z panem Edkiem"])
		if k == "restaurant" and w.global_position.distance_to(town.rooms._counter(k)) < 3.4:
			out.append(["restaurant", "Order something from Pani Dorota", "Zamów coś u pani Doroty"])
		if room.begins_with("church"):
			add.call(["church", "Sit quietly for a moment", "Posiedź chwilę w ciszy"])
		if k == "books":
			out.append(["book", "Open a book", "Otwórz książkę"])
	if town.high and town.high.offer() != "":
		out.append(["climb", "Climb down", "Zejdź na dół"] if town.high.up(w.global_position) else ["climb", "Climb up and look at the town", "Wejdź na górę i popatrz na miasto"])
	return out


func waits(who: String) -> bool:
	return who in round_ or who == job


func _to_say(who: String) -> Array:
	if who == "":
		return []
	var fe: Array = town.feasts.prompt(who) if town.feasts and not waits(who) else []          # (whoever's waiting for bread gets it first)
	if not fe.is_empty():
		return fe
	if town.errands and not waits(who):
		var er: Array = town.errands.prompt(who)
		if not er.is_empty():
			return er
	var n: String = People.LIST[who]["name"]
	var pl: Array = People.LIST[who]["pl"]
	if who in round_:
		return ["person:" + who, "Give %s the bread" % n, "Daj chleb %s" % pl[1]]
	match str(People.LIST[who].get("game", "")):
		"accordion": return ["person:" + who, "Play the accordion", "Zagraj na akordeonie"]
		"chess": return ["person:" + who, "Play chess with %s" % n, "Zagraj w szachy z %s" % pl[2]]
	return ["person:" + who, "Talk to %s" % n, "Porozmawiaj z %s" % pl[2]]


## F, or E for the second thing
func use(second := false) -> void:
	_sort_out()
	var it := _too if second and not _too.is_empty() else _here
	if it.is_empty() or second and _too.is_empty() and not it[0].get_slice(":", 0) in WHEELS:
		return
	var what: String = it[0]
	var arg := what.get_slice(":", 1)
	match what.get_slice(":", 0):
		"letter": read_letter()
		"larder": town.hud.open("larder")
		"pet": town.flat.stroke(arg)
		"church": _sit_quietly()
		"bed": _bed_asks()
		"shelf": put_away()
		"shop": town.hud.open("shop", arg)
		"person": _talk(arg)
		"climb": town.high.use()
		"bike":
			if arg == "off":
				town.bikes.get_off()
			else:
				town.bikes.get_on(arg)
		"forest": town.forest.use(arg)
		"critters": town.critters.use(arg)
		"lido": town.lido.use(arg)
		"play": town.playground.use(arg)
		"finds": town.finds.use(arg)
		"walls": town.walls.use(arg)
		"castle": town.castle.use(arg)
		"reserve": town.reserve.use(arg)
		"rails": town.rails.use(arg)
		"sowa": town.sowa.use(arg)
		"museum": town.museum.use(arg)
		"aqua": town.aqua.use(arg)
		"gear": town.gear.use(arg)
		"wear": town.hud.open("wear")
		"maluch": town.maluch.use(arg)
		"garden": town.garden.use(arg)
		"star": town.stars.use(arg)
		"house_school", "house_strzecha", "house_bees":
			for n: Node3D in town.houses:
				if n.kind == it[0].get_slice(":", 0):
					n.use(arg)
		"feast": town.feasts.use(arg)
		"errand": town.errands.use(arg)
		"fish": town.fishing.use(arg)
		"geo": town.geo.use(arg)
		"bison": town.bison.use(arg)
		"ranch": town.ranch.use(arg)
		"restaurant": _restaurant()
		"party": town.party.use(arg)
		"bus": town.bus.use(arg)
		"photos":
			if told.has("camera"):
				town.hud.open("photos")
			else:
				town.hud.ask(["Pan Edek's photo shop", "Zakład fotograficzny pana Edka"], ["I buy good pictures: animals from close by, famous places, sunsets. Five a day! But you need a camera first. This one's simple, and it's good.", "Kupuję dobre zdjęcia: zwierzęta z bliska, słynne miejsca, zachody słońca. Pięć dziennie! Ale najpierw potrzebny jest aparat. Ten jest prosty i dobry."],
					[["Look at the camera", "Obejrzyj aparat", func() -> void: town.hud.open("gearshop", "photo")]])
		"book":
			told["read_book"] = true
			var i := int(told.get("page", -1)) + 1
			told["page"] = i % Places.BOOK.size()
			var b: Array = Places.BOOK[told["page"]]
			town.hud.card(["From an old book", "Ze starej książki"], b, "")


## In a church (Grandpa's advice): nothing to win
const QUIET := [["It's cool in here, and quiet. Somebody has lit a candle and gone out on tiptoe.", "Jest tu chłodno i cicho. Ktoś zapalił świecę i wyszedł na palcach."], ["The sun comes through the coloured glass and lies on the floor like a rug.", "Słońce wpada przez kolorowe szyby i kładzie się na podłodze jak dywan."], ["You think of everybody who's been kind to you today. It's quite a long list.", "Myślisz o wszystkich, którzy byli dziś dla ciebie mili. Całkiem długa lista."], ["Far up, a board creaks. Then it's quiet again. This house is much older than your great-great-grandparents.", "Gdzieś w górze skrzypnęła deska. I znowu cisza. Ten dom jest dużo starszy niż twoi prapradziadkowie."], ["You sit for a moment and do nothing at all. That's harder than it sounds, and it does you good.", "Siedzisz przez chwilę i nie robisz zupełnie nic. To trudniejsze, niż się wydaje, i dobrze robi."]]
func _sit_quietly() -> void:
	var i := int(told.get("quiet", -1)) + 1
	told["quiet"] = i % QUIET.size()
	Sfx.near("bell", -16.0)
	var n: String = town.rooms.name_of(town.rooms.inside(town.walker.global_position + Vector3.UP * 0.5))
	town.hud.card([n, Words.of(n)], QUIET[told["quiet"]], "")


## The restaurant on the Rynek (made up): order_game.gd
func _restaurant() -> void:
	var s := int(stars.get("dorota", 0))
	var ways: Array = []
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + ["Politely, please!", "Order for the family", "Is the bill right?"][i], mark + ["Grzecznie proszę!", "Zamów dla rodziny", "Czy rachunek się zgadza?"][i], town.hud.how.bind("order%d" % (i + 1), _order_game.bind(i + 1))])
	town.hud.ask(["In the restaurant", "W restauracji"], ["Good evening! Pani Dorota puts a menu in your hand. How shall we do it?", "Dzień dobry! Pani Dorota podaje ci kartę dań. Od czego zaczynamy?"], ways)


func _order_game(level: int) -> void:
	var g: Control = load("res://scripts/order_game.gd").new()
	g.level = level
	town.hud.play(g, true)


func read_letter() -> void:
	var first := not told.has("letter")
	told["letter"] = true
	save()
	town.hud.card(["A letter from Grandma", "List od babci"],
		["My dear! Happy New Year! This flat in the middle of Racibórz is yours, and you've a whole year here ahead of you. The shelves are empty: fill them with good things to eat! Go round the town, help people, make friends, look at everything. When the shelves are full, I'm coming to dinner and bringing everybody. And next New Year you'll tell me what your year was like! Your coat's in the wardrobe by the door. A hug, Grandma",
		"Kochanie! Szczęśliwego Nowego Roku! To mieszkanie w samym środku Raciborza jest twoje i masz tu przed sobą cały rok. Półki są puste: zapełnij je dobrym jedzeniem! Chodź po mieście, pomagaj ludziom, zaprzyjaźniaj się i zaglądaj wszędzie. Kiedy na półkach będzie pełno, przyjadę na obiad i przywiozę wszystkich. A za rok, w sylwestra, opowiesz mi, jaki był ten rok! Płaszcz wisi w szafie przy drzwiach. Ściskam, babcia"], "", func() -> void:
			if first and minute < 300.0:
				told["first_night"] = 1
				save()
				town.hud.tell("It's past midnight. Off to bed: in the morning it all begins!", "Już po północy. Pora do łóżka: rano wszystko się zacznie!")
				lead([["Your bed", "Twoje łóżko"], town.flat.bed()])
			elif first and not told.has("how_all"):                            # (the key that matters most: learnt by using it)
				town.hud.open("now"))


# ------------------------------------------------------------------ food
func room() -> int:
	return BAG + (6 if told.has("own_bike") else 0)


func has(f: String) -> bool:
	return f in home or f in bag


## Bought: the money's gone, the food's in the basket
func buy(f: String) -> bool:
	var q: Dictionary = Foods.LIST[f]
	if not q.has("price") or money < int(q["price"]) or bag.size() >= room() or has(f):
		return false
	money -= int(q["price"])
	bag.append(f)
	save()
	return true


## At home: everything in the basket goes up on its shelf, one after another
func put_away() -> void:
	var now: Array = bag.filter(func(f: String) -> bool: return not f in home)
	if now.is_empty():
		return
	var was := Foods.home(home.size())
	bag.clear()
	home.append_array(now)
	if home.size() >= Foods.LIST.size() and not told.has("grandma"):
		told["grandma"] = "coming"
	save()
	town.flat.put(now)
	town.hud.new_foods(now, Foods.home(home.size()) > was)


# ------------------------------------------------------------------ the first job: bread for people who are waiting for it
## n loaves at once, for n people. Warm bread earns a little more: that's what the bicycle's for
func take_job(n := 1) -> void:
	var wait: Array = People.LIST.keys().filter(func(k: String) -> bool: return People.LIST[k].has("loaf") and k != str(told.get("last", "")))
	if loaves < 4:                                                # (the first ones aren't far)
		wait = wait.filter(func(k: String) -> bool: return int(People.LIST[k]["loaf"]) <= 8)
		wait = [wait[loaves % wait.size()]]
	wait.shuffle()
	round_ = wait.slice(0, n)
	_order()
	var way := 0.0
	var p: Vector3 = town.walker.global_position
	for k: String in round_:
		way += maxf(Vector2(folk[k].global_position.x - p.x, folk[k].global_position.z - p.z).length() * 1.15, town.ways.length(town.ways.route(p, folk[k].global_position)))
		p = folk[k].global_position
	warm_all = 25.0 + way / 5.0                                   # (running just makes it, walking doesn't; on a bicycle it's easy)
	warm = warm_all
	told["last"] = round_[-1]
	save()
	_lead_on()
	var names: Array = round_.map(func(k: String) -> String: return People.LIST[k]["name"])
	var q: Dictionary = People.LIST[job]
	if n == 1:
		town.hud.card(["Bread for %s" % q["name"], "Chleb dla %s" % q["pl"][0]], ["Take this loaf to %s, %s, while it's warm. Follow the golden trail! You'll get %d zł, and 3 more if it's still warm." % [q["name"], q["where"][0], q["loaf"]],
			"Zanieś ten bochenek, póki ciepły. %s czeka %s. Idź za złotym śladem! Dostaniesz %d zł, a za ciepły chleb jeszcze 3." % [q["name"], q["where"][1], q["loaf"]]], "ryebread")
	else:
		town.hud.card(["%d loaves to take round" % n, ["Dwa bochenki do rozwiezienia", "Trzy bochenki do rozwiezienia"][n - 2]], ["They're for %s. The golden trail leads you from one to the next. A bicycle would be a good idea!" % ", ".join(names), "Dla %s. Złoty ślad poprowadzi cię po kolei do wszystkich. Przyda się rower!" % ", ".join(round_.map(func(k: String) -> String: return People.LIST[k]["pl"][0]))], "ryebread")


func _order() -> void:                                          # the nearest first
	var from: Vector3 = town.walker.global_position
	var out: Array = []
	var left := round_.duplicate()
	while not left.is_empty():
		left.sort_custom(func(a: String, b: String) -> bool: return folk[a].global_position.distance_to(from) < folk[b].global_position.distance_to(from))
		from = folk[left[0]].global_position
		out.append(left.pop_front())
	round_ = out


func _lead_on() -> void:
	if job != "":
		lead([[People.LIST[job]["name"], People.LIST[job]["name"]], folk[job].global_position])


func _talk(who: String, usual := false) -> void:
	var q: Dictionary = People.LIST[who]
	if not told.get("met") is Array:                                 # (the map tells more about whoever you've met: map_page.gd)
		told["met"] = []
	if not who in told["met"]:
		told["met"].append(who)
	if not usual and town.feasts and not waits(who) and town.feasts.talk(who):
		return
	if not usual and town.party and town.party.talk(who):
		return
	if not usual and town.errands and not waits(who) and town.errands.talk(who):
		return
	if who in round_:
		var tip := 3 if warm > 0.0 else 0
		round_.erase(who)
		loaves += 1
		hot += int(tip > 0)
		var full := int(today.get("bread", 0))                        # (after six loaves the town has bread enough for today)
		today["bread"] = full + 1
		var loaf := int(q["loaf"]) if full < 6 else ceili(int(q["loaf"]) * (0.5 if full < 10 else 0.2))
		if full == 6:
			town.hud.tell("The town's had its bread for today: from now on it pays less.", "Miasto ma już na dziś dość chleba: odtąd płacą mniej.")
		money += loaf + tip
		lead([])
		_order()
		Sfx.near("coin")
		town.walker.hands.work("Give it", 1.0)
		get_tree().create_timer(1.0).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
		town.hud.say(q["name"], q["thanks"], loaf + tip)
		var s := 3 if hot >= 14 else (2 if hot >= 7 else (1 if hot >= 3 else 0))
		_star("krysia", s, tip > 0)
		save()
		_lead_on()
		return
	match str(q.get("game", "")):
		"accordion", "chess":
			if town.walker.ride == "bike":
				town.bikes.get_off()
			town.hud.how(q["game"], func() -> void: town.hud.play(load("res://scripts/%s_game.gd" % q["game"]).new(), q["game"] == "accordion"))
		"forest": town.forest.talk(who)
		"critters": town.critters.talk(who)
		"lido": town.lido.talk(who)
		"play": town.playground.talk(who)
		"puppets": town.theatre.talk(who)
		"sights": town.sights.talk(who)
		"walls": town.walls.talk(who)
		"castle": town.castle.talk(who)
		"reserve": town.reserve.talk(who)
		"rails": town.rails.talk(who)
		"sowa": town.sowa.talk(who)
		"dam": town.dam.talk(who)
		"museum": town.museum.talk(who)
		"aqua": town.aqua.talk(who)
		"street": town.wanderers.talk(who)
		"fishing": town.fishing.talk(who)
		"geo": town.geo.talk(who)
		"bison": town.bison.talk(who)
		"ranch": town.ranch.talk(who)
		"makers": town.makers.talk(who)
		"houses": town.houses[0].talk(who)
		"garden": town.garden.talk(who)
		"bicycle":
			if told.has("own_bike"):
				town.hud.say(q["name"], ["How's your blue one? I've pumped up the tyres.", "Jak się jeździ niebieskim? Napompowałem ci opony."])
			elif money >= OWN_BIKE:
				town.hud.offer_bike(OWN_BIKE)
			else:
				town.hud.say(q["name"], ["Take one of the red ones, they're for everybody! And when you've got %d zł, I've a blue one just for you." % OWN_BIKE, "Weź czerwony, są dla wszystkich! A jak uzbierasz %d zł, mam niebieski tylko dla ciebie." % OWN_BIKE])
		_:
			if who == "renata" and str(told.get("year", "")) == "seen" and not guest():
				YearEnd.ticket(town)
				return
			town.hud.say(q["name"], q["hi"])


func buy_bike() -> void:
	if money < OWN_BIKE or told.has("own_bike"):
		return
	money -= OWN_BIKE
	told["own_bike"] = true
	save()
	if town.walker.ride == "bike":
		town.bikes.get_off()
	town.bikes._gone()
	town.bikes.own_now = true
	town.bikes.left = town.bikes.model(town.bikes.BLUE)
	town.bikes.add_child(town.bikes.left)
	var p: Vector3 = town.walker.global_position + town.walker.global_basis * Vector3(1.1, 0, -0.4)
	town.bikes.left.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
	town.bikes.left.rotation = Vector3(0, town.walker.rotation.y, 0.1)
	town.bikes.bring_home()
	Sfx.near("bikebell")


# ------------------------------------------------------------------ stars, money and presents from friends
const GIFTS := {"ruta": {2: "cream"}, "zenek": {2: "krupniok"}, "wanda": {2: "kisiel"}, "klara": {2: "plumcake"}, "jerzy": {2: "buckwheat"}, "grzegorz": {2: "kefir"}, "dorota": {2: "golabki"}, "iga": {2: "cheesecake"}, "ewa": {2: "cucumbers"}, "adam": {2: "zurek"}, "wiktor": {2: "crispbread"}, "kasia": {2: "plums"}, "tomek": {2: "kompot"}, "nela": {2: "wafers"}, "igor": {2: "paczki"}, "hania": {2: "cherries"}, "ania": {2: "acacia"}, "hela": {2: "foresthoney"}, "stefan": {2: "gingerbread"}, "walenty": {2: "bagel"}, "bolek": {2: "applecake"}, "krysia": {2: "challah", 3: "poppyroll"}}


## How often each thing has been done lately (asked: "at a certain point you can't just keep feeding pigeons for money"): two are forgotten every night
func _tired() -> Dictionary:
	if not told.get("tired") is Dictionary:
		told["tired"] = {}
	return told["tired"]


## What it pays now: all of it the first time, then less and less, and in the end nothing
func worth(who: String, pay: int) -> int:
	var n := maxi(int(today.get(who, 0)), floori(float(_tired().get(who, 0.0)) * 0.6))
	return roundi(pay * [1.0, 0.7, 0.4, 0.2, 0.0][mini(n, 4)])


## You've played with somebody: the stars you have with them now, and what it pays (less each time on the same day). Says how much it came to
func won(who: String, star: int, pay: int) -> int:
	var n := int(today.get(who, 0))
	var got := worth(who, pay)
	today[who] = n + 1
	_tired()[who] = float(_tired().get(who, 0.0)) + 1.0
	money += got
	if got > 0:
		Sfx.near("coin")
	if n == 0:                                                     # (something different again: that pays best)
		today["#"] = int(today.get("#", 0)) + 1
		if int(today["#"]) in [3, 5, 7]:
			var more := 4 + int(today["#"])
			money += more
			town.hud.tell("%d different things in one day: + %d zł!" % [today["#"], more], "%d różne przygody jednego dnia: + %d zł!" % [today["#"], more] if int(today["#"]) == 3 else "%d różnych przygód jednego dnia: + %d zł!" % [today["#"], more])
	elif got == 0:
		town.hud.tell("Nothing more to earn here for now. Try something new, that pays best!", "Tu na razie nic więcej nie zarobisz. Spróbuj czegoś nowego, to opłaca się najbardziej!")
	_star(who, star, false)
	save()
	return got


var _presents: Array = []
func _star(who: String, star: int, quiet: bool) -> void:
	var was := int(stars.get(who, 0))
	if star <= was:
		return
	stars[who] = star
	for i in range(was + 1, star + 1):
		var g: String = GIFTS.get(who, {}).get(i, "")
		if g != "" and not has(g):
			bag.append(g)
			_presents.append([who, g])
	if star == 3:
		_presents.append([who, ""])
	if quiet:
		town.hud.tell("Another star with Pani Krysia, for warm bread!", "Kolejna gwiazdka u pani Krysi za ciepły chleb!")
	_hand_over()


## Presents are shown once nothing else is on the screen
func _hand_over() -> void:
	while not _presents.is_empty() and is_inside_tree():
		if town.hud.page == "":
			var q: Array = _presents.pop_front()
			var from: Array = People.LIST[q[0]]["gift"] if People.LIST.has(q[0]) else ["You're my politest guest. This is for you!", "Tak grzecznych gości lubię najbardziej. To dla ciebie!"] if q[0] == "dorota" else ["You bring the bread while it's warm. This one's for you!", "Przynosisz chleb, póki ciepły. Ten jest dla ciebie!"]
			var name_: String = People.name_of(q[0])[0]
			if q[1] == "dog":
				town.flat.fill(home)
				town.hud.card(["A dog of your own!", "Twój własny pies!"], ["Pani Magda: \"This one doesn't want to leave you.\" He's called Burek, and he's already asleep by your stove.", "Pani Magda: „Ten piesek nie chce się z tobą rozstać”. Wabi się Burek i już śpi u ciebie przy piecu."], "")
				await get_tree().create_timer(0.4).timeout
				continue
			if q[1] == "":
				if town.flat:
					town.flat.fill(home)
				town.hud.card(["The golden cup!", "Złoty puchar!"], ["You've beaten the hardest level: %s! The cup is standing on your shelves at home." % name_, "Najtrudniejszy poziom zaliczony! Puchar stoi już u ciebie w domu, na regale."], "")
				await get_tree().create_timer(0.4).timeout
				continue
			town.hud.card(["A present from %s" % name_, "Prezent od %s" % (People.LIST[q[0]]["pl"][0] if People.LIST.has(q[0]) else ("pani Doroty" if q[0] == "dorota" else "pani Krysi"))], ["%s  (%s)" % [from[0], Foods.LIST[q[1]]["name"][0]], "%s  (%s)" % [from[1], Foods.LIST[q[1]]["name"][1]]], q[1])
		await get_tree().create_timer(0.4).timeout


# ------------------------------------------------------------------ what belongs to them
func _furnish() -> void:
	var w: Node3D = folk["walenty"]                                # the accordion, and Figa on a box beside him with a hat for the coins
	w.state = "play"
	box = preload("res://scripts/accordion.gd").new()
	w._body.add_child(box)
	box.position = Vector3(0, 1.17, -0.235)
	figa = preload("res://scripts/monkey.gd").new()
	var side: Vector3 = w.global_position + Vector3(-0.95, 0, -0.15).rotated(Vector3.UP, w.rotation.y)
	var Kit := preload("res://scripts/kit.gd")
	var stand := Node3D.new()
	add_child(stand)
	stand.global_position = Vector3(side.x, town.floor_at(side.x, side.z), side.z)
	stand.rotation.y = w.rotation.y
	var k := Kit.new()
	k.box(Vector3(0, 0, 0), Vector3(0.52, 0.46, 0.44), Color(0.72, 0.20, 0.17), Kit.PAINT, 0.02)
	k.box(Vector3(0, 0.455, 0), Vector3(0.56, 0.03, 0.48), Color(0.93, 0.74, 0.28), Kit.PAINT, 0.01)
	for i in 5:
		k.ball(Vector3(-0.2 + i * 0.1, 0.23, -0.222), Vector3(0.028, 0.028, 0.004), Color(0.95, 0.80, 0.34), Kit.PAINT, 12)
	k.turn(Vector3(0.05, 0.0, -0.62), [[0.10, 0.0], [0.115, 0.10], [0.17, 0.105], [0.17, 0.112], [0.108, 0.112], [0.095, 0.02], [0.0001, 0.02]], Color(0.12, 0.11, 0.12), Kit.CLOTH, 24)
	for i in 9:
		k.turn(Vector3(0.05 + cos(i * 2.4) * 0.05, 0.022 + 0.004 * i, -0.62 + sin(i * 2.4) * 0.05), [[0.018, 0.0], [0.018, 0.004], [0.0001, 0.005]], [Color(0.93, 0.76, 0.34), Color(0.80, 0.80, 0.82)][i % 2], Kit.METAL, 12)
	k.put(stand)
	figa.position = Vector3(0, 0.487, 0)
	stand.add_child(figa)
	figa.dance(0.12)
	var body := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(0.55, 1.0, 0.48)
	c.shape = x
	c.position.y = 0.5
	body.add_child(c)
	stand.add_child(body)
	var b: Node3D = folk["bolek"]                                  # Pan Bolek sits at his table, behind the black men
	var t: Node3D = preload("res://scripts/chessmen.gd").table()
	add_child(t)
	var out := Vector3(-sin(b.rotation.y), 0, -cos(b.rotation.y))
	var p: Vector3 = b.global_position + out * 0.78
	t.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
	t.rotation.y = b.rotation.y + PI
	b.state = "sit"
	b.global_position.y = t.global_position.y
	b.sit_at(0.475)


# ------------------------------------------------------------------ showing the way
var _dots: MultiMeshInstance3D
var _trail_t := 0.0


func lead(to: Array) -> void:
	guide = to
	trail = []
	_trail_t = 0.0
	if _pillar == null:
		_pillar = MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.55
		c.bottom_radius = 0.75
		c.height = 60.0
		c.cap_top = false
		c.cap_bottom = false
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/data/made.gd").shader("pillar")
		c.material = m
		_pillar.mesh = c
		_pillar.layers = town.snaps.HIDE
		_pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pillar)
	_pillar.visible = not to.is_empty()
	if not to.is_empty():
		_pillar.global_position = to[1] + Vector3.UP * 29.5


## A trail of golden arrows on the ground, along the streets, the next seventy metres of it; found again when you leave it
func _trail(dt: float) -> void:
	if _dots == null:
		_dots = MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Array in [[Vector3(0, 0, -0.34), Vector3(0.30, 0, 0.10), Vector3(0, 0, -0.06)], [Vector3(0, 0, -0.34), Vector3(0, 0, -0.06), Vector3(-0.30, 0, 0.10)], [Vector3(0.30, 0, 0.10), Vector3(0.30, 0, 0.34), Vector3(0, 0, 0.18)], [Vector3(0.30, 0, 0.10), Vector3(0, 0, 0.18), Vector3(0, 0, -0.06)],
				[Vector3(-0.30, 0, 0.10), Vector3(0, 0, -0.06), Vector3(0, 0, 0.18)], [Vector3(-0.30, 0, 0.10), Vector3(0, 0, 0.18), Vector3(-0.30, 0, 0.34)]]:
			for v: Vector3 in q:
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.76, 0.16)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		st.set_material(m)
		mm.mesh = st.commit()
		mm.instance_count = 26
		_dots.multimesh = mm
		_dots.layers = town.snaps.HIDE
		_dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_dots)
	_dots.visible = not guide.is_empty() and trail.size() > 1
	if guide.is_empty():
		return
	var p: Vector3 = town.walker.global_position
	_trail_t -= dt
	var at := _along(p)
	if _trail_t <= 0.0 and (trail.is_empty() or at[1] > 9.0):
		_trail_t = 1.0
		trail = town.ways.route(p, guide[1])
		at = _along(p)
	if trail.size() < 2:
		return
	var i: int = at[0]
	var here: Vector3 = at[2]
	var gone := 2.5 - fposmod(Time.get_ticks_msec() * 0.0012, 1.0) * 2.7
	var n := 0
	while i < trail.size() - 1 and n < 26:
		var a: Vector3 = here
		var b: Vector3 = trail[i + 1]
		var d := Vector2(b.x - a.x, b.z - a.z)
		var l := d.length()
		while gone < l and n < 26:
			var q := a.lerp(b, gone / maxf(l, 0.01))
			var y: float = town.floor_at(q.x, q.z)
			if town.flat and town.flat.inside(Vector3(q.x, town.flat.global_position.y + 0.1, q.z)):
				y = town.flat.global_position.y
			var s := 1.15 * clampf((26 - n) / 9.0, 0.25, 1.0)
			_dots.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)).scaled(Vector3.ONE * s), Vector3(q.x, y + 0.07, q.z)))
			n += 1
			gone += 2.7
		gone -= l
		i += 1
		here = b
	_dots.multimesh.visible_instance_count = n


## Where on the trail you are: [which piece of it, how far off, the point]
func _along(p: Vector3) -> Array:
	var best := [0, 1e9, p]
	for i in trail.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(trail[i].x, trail[i].z), Vector2(trail[i + 1].x, trail[i + 1].z))
		var d := q.distance_to(Vector2(p.x, p.z))
		if d < best[1]:
			best = [i, d, Vector3(q.x, p.y, q.y)]
	return best


func left_to_go() -> float:
	if guide.is_empty():
		return 0.0
	if trail.size() < 2:
		return Vector2(guide[1].x - town.walker.global_position.x, guide[1].z - town.walker.global_position.z).length()
	var at := _along(town.walker.global_position)
	return town.ways.length([at[2]] + trail.slice(at[0] + 1))


## Off whatever you're on, and it stays where it is: the horse, the car and your bicycle used to vanish when you went somewhere by the map
func alight() -> void:
	match str(town.walker.ride):
		"bike": town.bikes.get_off()
		"maluch": town.maluch.get_out()
		"horse": town.ranch.dismount()
		_: town.walker.get_off()


func put_at(q: Array) -> void:
	alight()
	if q.size() > 5 and str(q[5]) == "bus":                       # (got off the bus)
		var s: Array = town.bus.nearest(town.head["stops"], q[2], q[3])
		town.walker.place(town.bus.front(s) + Vector3.UP * 0.2, s[3] + PI)
		town.hud.tell("The stop: %s" % s[0], "Przystanek: %s" % s[0])
		return
	town.walker.flying = false
	town.walker.place(Vector3(q[2], town.floor_at(q[2], q[3]) + 0.3, q[3]), -deg_to_rad(q[4]))


func shop_at(k: String) -> Vector3:
	return town.rooms._counter(k)


## Friends on this map you haven't got all the stars with, and haven't played with today
func _friends_here() -> Array:
	return People.FRIENDS.filter(func(k: String) -> bool: return People.LIST.has(k) and folk.has(k) and folk[k].visible and int(stars.get(k, 0)) < 3 and not today.has(k) and (k != "hela" or is_open("mushrooms")) and (k != "lila" or is_open("hedgehogs")) and (k != "antoni" or town.garden.growing()))


func _friend_idea(who: String) -> Array:
	var q: Dictionary = People.LIST[who]
	var here: Vector3 = town.walker.global_position
	if q.get("game", "") in ["lido", "aqua"] and folk[who].global_position.distance_to(here) > 380.0:          # (too far to walk with a towel)
		return [["Take the bus to the pools", "Pojedź autobusem na basen"], ["Slides, a swimming race, lily pads and a wave to surf on. A ticket is 2 zł.", "Zjeżdżalnie, wyścig pływacki, liście lilii i fala do surfowania. Bilet kosztuje 2 zł."] if is_open("pools") else ["The indoor pools are open all year: a slide, a snow grotto, and a pool under the open sky. A ticket is 2 zł.", "Kryta pływalnia działa cały rok: zjeżdżalnia, grota śnieżna i basen pod gołym niebem. Bilet kosztuje 2 zł."], town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z)), ""]
	var st := "★".repeat(int(stars.get(who, 0))) + "☆".repeat(3 - int(stars.get(who, 0)))
	return [[_to_say(who)[1], _to_say(who)[2]], ["%s, %s. %s" % [q["name"], q["where"][0], st], "%s, %s. %s" % [q["name"], q["where"][1], st]], folk[who].global_position, ""]


## Three things worth doing now: [[English, Polish], [why, dlaczego], where (Vector3) or null, a food's picture or ""]
func ideas() -> Array:
	var out: Array = []
	if str(told.get("grandma", "")) == "coming" and town.flat:
		out.append([["Grandma's here! Home, quick!", "Babcia przyjechała! Szybko do domu!"], ["She's waiting at your table, and she isn't alone.", "Czeka przy twoim stole i nie jest sama."], town.flat.table(), "pierogi"])
	var fe: Array = town.feasts.idea()
	if not fe.is_empty() and told.has("letter"):
		out.append(fe)
	var here: Vector3 = town.walker.global_position
	if town.map != "centre":
		for who: String in _friends_here():
			out.append(_friend_idea(who))
		if late() or not bag.is_empty():
			out.push_front([["Take the bus home", "Wróć autobusem do domu"], ["It's late, and your bed's waiting." if late() else "You've got things for your shelves.", "Jest późno, łóżko już czeka." if late() else "Masz coś na swoje półki."], town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z)), bag[0] if not bag.is_empty() else ""])
		for q: Array in Places.near(town.map, here, been, 3):
			out.append([["Look at: %s" % q[1][0], "Zobacz: %s" % q[1][1]], q[5], Vector3(q[2], town.floor_at(q[2], q[3]), q[3]), ""])
		if out.is_empty():
			out.append([["Take the bus home", "Wróć autobusem do domu"], ["You've done all there is to do here today.", "Na dziś to już wszystko w tej okolicy."], town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z)), ""])
		return out.slice(0, 3)
	if not told.has("letter"):
		out.append([["Read Grandma's letter", "Przeczytaj list od babci"], ["It's on the table in your flat.", "Leży na stole w twoim mieszkaniu."], town.flat.table(), ""])
	if job != "":
		var q: Dictionary = People.LIST[job]
		out.append([["Take the bread to %s" % q["name"], "Zanieś chleb %s" % q["pl"][1]], ["They're waiting %s. It pays %d zł." % [q["where"][0], q["loaf"]], "Czeka %s. Zarobisz %d zł." % [q["where"][1], q["loaf"]]], folk[job].global_position, "ryebread"])
	var earn := [["Earn some money", "Zarób trochę pieniędzy"], ["Pani Krysia in the bakery needs somebody to take bread to people.", "Pani Krysia z piekarni szuka kogoś, kto zaniesie ludziom chleb."], shop_at("bakery"), "ryebread"]
	if job == "" and money < 6 and told.has("letter"):
		out.append(earn)
	var wish: Array = town.errands.idea() if town.errands and told.has("letter") and not late() else []          # (what a neighbour would like today, by the season)
	if not wish.is_empty():
		out.append(wish)
	var din: Array = town.party.idea()
	if not din.is_empty():
		out.append(din)
	if late() and not guest():
		out.append([["Go to bed", "Idź spać"], ["It's late. Tomorrow's a new day.", "Jest późno. Jutro będzie nowy dzień."], town.flat.bed(), ""])
	if not bag.is_empty():
		out.append([["Put your shopping on the shelf", "Ustaw zakupy na półce"], ["You've got %d things in your basket." % bag.size(), "W koszyku masz już zakupy."], town.flat.shelves(), bag[0]])
	var can: Array = Foods.ready().filter(func(f: String) -> bool: return Foods.LIST[f].has("price") and not has(f) and int(Foods.LIST[f]["price"]) <= money)
	can.sort_custom(func(a: String, b: String) -> bool: return shop_at(Foods.LIST[a]["at"]).distance_to(here) < shop_at(Foods.LIST[b]["at"]).distance_to(here))
	if not can.is_empty() and bag.size() < room():
		var f: Dictionary = Foods.LIST[can[0]]
		var s: Dictionary = Foods.SHOPS[f["at"]]
		out.append([["Buy something: %s" % (f["name"][0] as String).to_lower(), "Kup %s" % f["buy"]], ["%s, %d zł" % [s["name"][0], f["price"]], "%s, za %d zł" % [s["in"].substr(0, 1).to_upper() + s["in"].substr(1), f["price"]]], shop_at(f["at"]), can[0]])
	if town.critters.friend:
		out.append([["Take it to Pani Magda", "Zaprowadź zwierzaka do pani Magdy"], ["Somebody's following you, and trusts you.", "Ktoś idzie za tobą i ci ufa."], folk["magda"].global_position, ""])
	var them: Array = _friends_here()
	if not them.is_empty():
		out.append(_friend_idea(them[(day - 1) * 5 % them.size()]))          # (somebody else every day)
	const FAR := [["south", ["klementyna", "wincenty"], ["Take the bus to the castle in Tworków", "Pojedź autobusem do zamku w Tworkowie"], ["A ruin with a tower to climb, and a White Lady who likes hide-and-seek.", "Ruiny, wieża z widokiem i Biała Dama, która lubi bawić się w chowanego."]], ["north", ["olga", "ksawery"], ["Take the bus to the woods in the north", "Pojedź autobusem do lasów na północy"], ["Birds through binoculars at Łężczok, and a steam engine to drive at Rudy.", "Ptaki przez lornetkę w Łężczoku i parowóz do poprowadzenia w Rudach."]], ["bison", ["grzegorz", "ruta"], ["Visit the bison and Kasztan the horse", "Odwiedź żubry i konia Kasztana"], ["Bus: \"The bison farm and the ranch\".", "Autobus: „Zagroda żubrów i ranczo”."]], ["dam", ["ewa", "adam", "kasia", "wiktor"], ["Take the bus to the great dam", "Pojedź autobusem na wielką zaporę"], ["Four friends with puzzles, birds and a bicycle ride. Bus: \"The great dam\".", "Czworo znajomych, zagadki, ptaki i przejażdżka rowerem. Autobus: „Wielka zapora”."]],
		["zenek", ["zenek"], ["Go fishing with Pan Zenek", "Pojedź na ryby do pana Zenka"], ["Bus: \"The Ulga canal: fishing\".", "Autobus: „Kanał Ulga: ryby”."]]]
	var far: Array = FAR.filter(func(q: Array) -> bool: return (q[1] as Array).any(func(k: String) -> bool: return int(stars.get(k, 0)) < 3))
	if loaves > 1 and not far.is_empty() and day % 2 == 1 and money >= 2:          # (one of them every other day: from the town nobody ever said that they're there)
		var q: Array = far[day / 2 % far.size()]
		if not today.has(q[0]):
			out.append([q[2], q[3], town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z)), ""])
	if day % 2 == 0 and int(stars.get("dorota", 0)) < 3 and not today.has("dorota") and loaves > 1:
		out.append([["Go to the restaurant on the Rynek", "Zajrzyj do restauracji przy Rynku"], ["Order politely, and check the bill with Pani Dorota.", "Zamów grzecznie i sprawdź rachunek u pani Doroty."], town.rooms._counter("restaurant"), ""])
	if day % 3 == 2 and town.stars.have() < 12 and town.stars.nearest_new(here) != null:
		out.append([["Look for a sign with a golden star", "Poszukaj tablicy ze złotą gwiazdą"], ["Every one has a story and a stamp for your book (J).", "Przy każdej jest historia i znaczek do klasera (J)."], town.stars.nearest_new(here), ""])
	if town.finds and day % 3 == 0 and loaves > 1 and town.finds.have().size() < 10:
		var fi: String = town.finds.nearest(here)
		if fi != "":
			out.append([["Go exploring among the blocks of flats", "Wybierz się między bloki"], ["There's a small surprise hidden there. You've found %d of 10." % town.finds.have().size(), "Jest tam ukryta mała niespodzianka. Znalezione: %d z 10." % town.finds.have().size()], town.finds.where(fi), ""])
	if town.walls and day % 3 == 1 and loaves > 1 and not told.has("ring"):
		var wa: String = town.walls.nearest(here)
		out.append([["Look for the old town wall", "Poszukaj starego muru"], ["%d of 8 pieces found. The nearest is %s." % [town.walls.have().size(), town.walls.PIECES[wa]["name"][0]], "Znalezione kawałki: %d z 8. Najbliższy jest %s." % [town.walls.have().size(), town.walls.PIECES[wa]["name"][1]]], town.walls.where(wa), ""] if wa != "" else [["Draw the old wall on the plan", "Narysuj stary mur na planie"], ["You've found all eight pieces. Pani Cecylia is waiting for you.", "Masz już wszystkie osiem kawałków. Pani Cecylia czeka na ciebie."], folk["cecylia"].global_position, ""])
	if not today.has("forest") and ["ania", "hela", "stefan"].any(func(k: String) -> bool: return int(stars.get(k, 0)) < 3) and loaves > 0:
		out.append([["Take the bus to the forest", "Pojedź autobusem do lasu"], (["Goats to feed, mushrooms, and a maze. A ticket is 2 zł.", "Kozy do nakarmienia, grzyby i labirynt. Bilet kosztuje 2 zł."] if is_open("mushrooms") else ["Goats to feed, and a maze. A ticket is 2 zł.", "Kozy do nakarmienia i labirynt. Bilet kosztuje 2 zł."]), town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z)), ""])
	if din.is_empty() and loaves > 1 and int(stars.get("party", 0)) < 3 and day % 2 == 1:
		out.append([["Plan a dinner for guests", "Zaplanuj obiad dla gości"], ["Choose a recipe at your table, find what it needs, and invite people.", "Wybierz przepis przy swoim stole, zdobądź składniki i zaproś ludzi."], town.flat.table(), ""])
	if not told.has("camera") and loaves > 0 and money >= 24:
		out.append([["Buy a camera", "Kup aparat"], ["Pan Edek in the photo shop has one for 24 zł, and buys good pictures.", "Pan Edek z zakładu fotograficznego ma jeden za 24 zł i kupi dobre zdjęcia."], shop_at("photo"), ""])
	elif town.snaps.album.any(func(q: Dictionary) -> bool: return q["stars"] >= 2 and town.snaps.worth(q) > 1) and town.snaps.bought < town.snaps.A_DAY:
		out.append([["Sell your pictures", "Sprzedaj zdjęcia"], ["Pan Edek will like these.", "Panu Edkowi na pewno się spodobają."], shop_at("photo"), ""])
	if job == "" and not earn in out:
		out.append(earn)
	for q: Array in Places.near(town.map, here, been, 3):
		out.append([["Look at: %s" % q[1][0], "Zobacz: %s" % q[1][1]], q[5], Vector3(q[2], town.floor_at(q[2], q[3]), q[3]), ""])
	return out.slice(0, 3)
