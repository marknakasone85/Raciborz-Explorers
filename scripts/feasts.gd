extends Node3D
## The feasts of the year (/root/Town/Feasts; asked: "hit all of the major holidays with tasks for them and people to help"). Who, what and when: data/feasts.gd and data/year.gd. On the morning of a feast somebody needs a hand; you go there, and one step
## follows another. Kept in life.told["feast"] {id, day, step, left}; done: told["feasts"] {id: how often}.
##   talk(who), prompt(who), offer(p), use(arg), idea(), status(); game_won() (puzzle.gd); rode() (ranch.gd). Scenes: ghost, supper, fireworks, parade (parade.gd).

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Data := preload("res://scripts/data/feasts.gd")
const Year := preload("res://scripts/data/year.gd")
const Folk := preload("res://scripts/folk.gd")
const Food := preload("res://scripts/food.gd")
const YARD := Vector2(252.0, -704.5)            # the little cemetery in Ostróg, behind St John's church (made up; the real ones are elsewhere)
const GRAVES := [Vector2(-5.2, -5.6), Vector2(2.6, -5.6), Vector2(-5.0, 4.4), Vector2(5.0, 4.4)]          # three nobody visits, and your grandparents'
var town: Node3D
var blocks: Array = []
var things: Array = []                          # what lies or stands about for the step you're at: nodes
var _day := -1
var _ghost: Node3D
var _t := 0.0
var _own: Array = []                            # nodes of a scene


static func prepare(t: Node3D) -> void:
	var near_ := func(q: Array) -> bool: return absf(q[0] - YARD.x) > 12.0 or absf(q[1] - YARD.y - 1.5) > 11.5
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(near_)


# ------------------------------------------------------------------ where you are in it
func today() -> String:
	return Year.feast(town.life.day)


func info() -> Dictionary:
	return Data.LIST.get(today(), {})


func _now() -> Dictionary:                          # {} unless you're in the middle of today's
	var d: Variant = town.life.told.get("feast")
	return d if d is Dictionary and str(d.get("id", "")) == today() and int(d.get("day", 0)) == town.life.day else {}


func done(id: String) -> int:
	var d: Variant = town.life.told.get("feasts")
	return int(d.get(id, 0)) if d is Dictionary else 0


func done_today() -> bool:
	return int(town.life.today.get("feast_done", 0)) == town.life.day


func step() -> Dictionary:
	var d := _now()
	var l: Array = info().get("steps", [])
	return {} if d.is_empty() or int(d["step"]) >= l.size() else l[int(d["step"])]


func left() -> Array:
	return _now().get("left", [])


func _begin_step(n: int) -> void:
	var steps: Array = info()["steps"]
	if n >= steps.size():
		_finish()
		return
	var s: Dictionary = steps[n]
	var l: Array = []
	match s["do"]:
		"find": l = range(s["at"].size())
		"put": l = range((s["graves"] if s.has("graves") else s["at"]).size())
		"give": l = s["to"].duplicate()
		"fetch": l = s["from"].duplicate()
		"riddle": l = range(s["pairs"].size())
	town.life.told["feast"] = {"id": today(), "day": town.life.day, "step": n, "left": l}
	town.life.save()
	_dress()
	if s.has("tell"):
		town.hud.tell(s["tell"][0], s["tell"][1])
	match s["do"]:
		"dusk":
			town.hud.card(info()["name"], s["say"], "", func() -> void:
				town.life.minute = maxf(town.life.minute, minf(town.life.LATE - 5.0, Year.sunset(town.life.day) + 50.0))
				town.life.paint_sky()
				step_done())
		"riddle": _read_riddle()
		"show":
			if not s.has("at"):
				call("_show_" + str(s["scene"]))
	show_way()


func step_done() -> void:
	if _now().is_empty():
		return
	Sfx.near("coin")
	_begin_step(int(_now()["step"]) + 1)


func _take(q: Variant) -> void:                        # one of several is done
	var d := _now()
	(d["left"] as Array).erase(q)
	town.life.save()
	var s := step()
	var gone: int = (s["at"].size() if s["do"] == "find" else 0) - left().size()
	if left().is_empty() or (s["do"] == "find" and gone >= int(s["n"])):
		step_done()
	else:
		Sfx.near("tick")
		_dress()
		show_way()


func _finish() -> void:
	var f := info()
	var life: Node = town.life
	var id := today()
	if not life.told.get("feasts") is Dictionary:
		life.told["feasts"] = {}
	life.told["feasts"][id] = done(id) + 1
	life.told["feast"] = {}
	life.today["feast_done"] = life.day
	life.money += int(f["pay"])
	for k: String in f["food"]:
		if not life.has(k):
			life.bag.append(k)
	life.lead([])
	var n: int = life.told["feasts"].size()
	life._star("feasts", 3 if n >= Data.LIST.size() - 1 else (2 if n >= 10 else (1 if n >= 4 else 0)), false)
	life.save()
	_dress()
	Sfx.near("clap")
	var pay := "  + %d zł" % f["pay"] if int(f["pay"]) > 0 else ""
	town.hud.card(f["name"], [f["end"][0] + pay, f["end"][1] + pay], f["food"][0] if not (f["food"] as Array).is_empty() else "")
	if id == "newyear":
		preload("res://scripts/year_end.gd").over(life)                    # (your year's over: the pages come next)
	elif id == "parade" and life.told.has("year"):
		life.asking = 1.2                                                 # (and now? the train, or a while longer)


# ------------------------------------------------------------------ where to
func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func grave(i: int) -> Vector2:
	return YARD + GRAVES[i]


func _spots() -> Array:                                  # [which, where on the map] for things that lie or go somewhere
	var s := step()
	if not s.get("do", "") in ["find", "put"]:
		return []
	return left().map(func(i: Variant) -> Array: return [int(i), grave(int(s["graves"][int(i)])) + Vector2(0, 1.5) if s.has("graves") else s["at"][int(i)]])


func _window() -> Vector3:
	var F: Node3D = town.flat
	return F.to_global(F.at(-float(town.rooms.flat["dv"]), 0.0, 1.5))


## [label, where]: the next place to go to
func target() -> Array:
	var f := info()
	if f.is_empty() or done_today():
		return []
	var here: Vector3 = town.walker.global_position
	var s := step()
	var near_ := func(l: Array) -> Array:
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[1].distance_to(here) < b[1].distance_to(here))
		return l[0] if not l.is_empty() else []
	var person := func(who: String) -> Array:
		return [[town.life.People.LIST[who]["name"], town.life.People.LIST[who]["name"]], town.life.folk[who].global_position] if town.life.folk.has(who) else _home_first()
	if s.is_empty():
		return person.call(f["who"])
	if town.map != str(s.get("map", "centre")):
		return _home_first()
	match s["do"]:
		"find", "put": return near_.call(_spots().map(func(q: Array) -> Array: return [s["label"], _at(q[1])]))
		"give", "fetch": return near_.call(left().map(func(k: Variant) -> Array: return person.call(str(k))))
		"talk": return person.call(s["to"])
		"riddle": return []
		"game": return [s["label"], _window()] if s["at"] == "window" else person.call(s["at"])
		"ride": return person.call("ruta")
		"show": return [s["label"], _at(s["at"])] if s.has("at") else []
	return []


func _home_first() -> Array:                               # it's on the other half of the map: the bus
	var p: Vector3 = town.walker.global_position
	return [["Take the bus", "Pojedź autobusem"], town.bus.front(town.bus.nearest(town.head["stops"], p.x, p.z))]


func show_way() -> void:
	var t := target()
	town.life.lead(t)


func idea() -> Array:
	var f := info()
	if f.is_empty() or done_today():
		return []
	var t := target()
	return [["Today: %s!" % (f["name"][0] as String).trim_suffix("!"), "Dziś: %s!" % (f["name"][1] as String).trim_suffix("!")], [(step().get("label", ["Somebody needs your help.", ""]) as Array)[0], (step().get("label", ["", "Ktoś potrzebuje twojej pomocy."]) as Array)[1]], t[1] if not t.is_empty() else null, ""]


func status() -> String:
	var s := step()
	if s.is_empty():
		return ""
	var n := Words.pick(info()["name"])
	match s["do"]:
		"find": return "%s: %d / %d" % [n, s["at"].size() - left().size(), s["n"]]
		"put": return "%s: %d / %d" % [n, (s["graves"] if s.has("graves") else s["at"]).size() - left().size(), (s["graves"] if s.has("graves") else s["at"]).size()]
		"give", "fetch": return "%s: %d / %d" % [n, (s["to"] if s["do"] == "give" else s["from"]).size() - left().size(), (s["to"] if s["do"] == "give" else s["from"]).size()]
		"riddle": return "%s: %s" % [n, Words.pick(s["pairs"][int(left()[0])][0])]
	return "%s: %s" % [n, Words.pick(s.get("label", ["", ""]))]


# ------------------------------------------------------------------ people
func _wants(who: String) -> bool:
	var f := info()
	if f.is_empty() or done_today():
		return false
	var s := step()
	if s.is_empty():
		return who == f["who"]
	match s["do"]:
		"give", "fetch": return who in left()
		"talk": return who == s["to"]
		"game": return who == s["at"]
		"riddle": return true
		"ride": return who == "ruta"
	return false


func prompt(who: String) -> Array:
	if not _wants(who):
		return []
	var q: Dictionary = town.life.People.LIST[who]
	var s := step()
	match str(s.get("do", "")):
		"give": return ["person:" + who, "Give %s %s" % [q["name"], s["what"][0]], "Daj %s %s" % [q["pl"][1], s["what"][1]]]
		"fetch", "riddle", "game": return ["person:" + who, "%s (%s)" % [s["label"][0], q["name"]], "%s (%s)" % [s["label"][1], q["name"]]]
	return []


func talk(who: String) -> bool:
	if not _wants(who):
		return false
	var f := info()
	var n: String = town.life.People.LIST[who]["name"]
	var s := step()
	if s.is_empty():
		town.hud.ask([f["name"][0], f["name"][1]], f["hello"], [["Of course I'll help!", "Jasne, pomogę!", _begin_step.bind(0)], ["Not now", "Nie teraz", func() -> void: pass], ["Something else", "Coś innego", town.life._talk.bind(who, true)]])
		return true
	match s["do"]:
		"give", "fetch":
			_hand()
			town.hud.say(n, s["say"][who])
			_take(who)
		"talk":
			town.hud.say(n, s["say"])
			step_done()
		"riddle":
			var q: Array = s["pairs"][int(left()[0])]
			if q[1] == who:
				_hand()
				town.hud.say(n, s["yes"])
				_take(left()[0])
				if step().get("do", "") == "riddle":
					get_tree().create_timer(1.6).timeout.connect(_read_riddle)
			else:                                                    # (not their parcel: but everything else goes on as ever)
				town.hud.ask([n, n], s["no"], [["Read the riddle again", "Przeczytaj zagadkę jeszcze raz", _read_riddle], ["Something else", "Coś innego", town.life._talk.bind(who, true)]])
		"game": _game()
		"ride": town.ranch.procession()
	return true


func _read_riddle() -> void:
	var s := step()
	if s.get("do", "") == "riddle" and not left().is_empty():
		var q: Array = s["pairs"][int(left()[0])][0]
		town.hud.tell(q[0], q[1])


func _hand() -> void:
	var w: Node3D = town.walker
	w.hands.work("Give it", 1.0)
	get_tree().create_timer(1.0).timeout.connect(func() -> void: w.hands.work("", 0.0))


func _game() -> void:                                          # (how it goes first: feast games had no card)
	var s := step()
	town.hud.how("firststar" if int(s["level"]) == 0 else ("circuit" if s["script"] == "pipes_game" else str(s["script"]).trim_suffix("_game")), _start_game)


func _start_game() -> void:
	var s := step()
	var g: Control = load("res://scripts/%s.gd" % s["script"]).new()
	g.level = maxi(1, int(s["level"]))
	if s.has("theme"):
		g.theme_ = s["theme"]
	if int(s["level"]) == 0:
		g.set_meta("first", true)                                   # (stars_game: only the first star)
	g.set_meta("feast", true)
	town.hud.play(g, true)


## puzzle.gd: solved. The sheet's closed first
func game_won() -> void:
	set_meta("won", true)


func rode() -> void:                                          # ranch.gd: round the fields
	if step().get("do", "") == "ride":
		step_done()


# ------------------------------------------------------------------ F
func offer(p: Vector3) -> Array:
	if town.flat and str(town.life.told.get("grandma", "")) == "coming" and town.flat.inside(p):
		return ["feast:grandma", "Dinner with Grandma!", "Obiad z babcią!"]
	var s := step()
	if not s.is_empty() and town.map == str(s.get("map", "centre")):
		for q: Array in _spots():
			if Vector2(p.x, p.z).distance_to(q[1]) < 2.6:
				return ["feast:%d" % q[0], s["label"][0], s["label"][1]]
		if s["do"] == "game" and s["at"] == "window" and p.distance_to(_window()) < 2.0:
			return ["feast:window", s["label"][0], s["label"][1]]
		if s["do"] == "show" and s.has("at") and Vector2(p.x, p.z).distance_to(s["at"]) < 6.0:
			return ["feast:show", s["label"][0], s["label"][1]]
	return bench(p)


func use(what: String) -> void:
	match what:
		"window": _game()
		"show": call("_show_" + str(step()["scene"]))
		"nap": nap()
		"grandma": grandma()
		_:
			_hand()
			var i := int(what)
			_take(left().filter(func(k: Variant) -> bool: return int(k) == i)[0])


# ------------------------------------------------------------------ a nap on a bench (asked: "if you sleep on a park bench the police arrest you and charge you a small fee to get out of jail")
const BENCHES := [Vector2(-159.0, 741.0), Vector2(-147.0, 752.0), Vector2(-186.0, 764.5), Vector2(-12.0, 34.0), Vector2(10.0, 24.0)]
const FINE := 10
func bench(p: Vector3) -> Array:
	if town.map == "centre" and town.life.minute >= 20 * 60 and town.life.sun_minute() > 1200.0:
		for q: Vector2 in town.benches():
			if Vector2(p.x, p.z).distance_to(q) < 1.9:
				return ["feast:nap", "Sleep on the bench", "Prześpij się na ławce"]
	return []


func nap() -> void:
	var life: Node = town.life
	if life.guest():                                                 # (their town, their day)
		life.to_bed()
		return
	life.next_day()
	life.new_morning()
	var paid := mini(FINE, life.money)
	life.money -= paid
	var p := Vector2(40.5, 322.0)
	town.walker.get_off()
	town.walker.place(_at(p) + Vector3.UP * 0.2, 0.0)
	life.told["jail"] = int(life.told.get("jail", 0)) + 1
	life.save()
	life.paint_sky()
	Sfx.near("whistle")
	town.hud.card(["Good morning... at the police station!", "Dzień dobry... na komisariacie!"], ["Constable Nowak found you on a park bench. \"A bench is no bed! It's cold, and somebody's surely worried.\" You got a blanket, hot tea and a roll. " + ("The fine: %d zł." % paid if paid >= FINE else "You had only %d zł, so you swept the yard as well." % paid) + " Off you go!",
		"Posterunkowy Nowak znalazł cię na ławce w parku. „Ławka to nie łóżko! Jest zimno, a ktoś na pewno się martwi”. Był koc, gorąca herbata i bułka. " + ("Mandat: %d zł." % paid if paid >= FINE else "W kieszeni było tylko %d zł, więc doszło jeszcze zamiatanie podwórka." % paid) + " A teraz do domu!"], "", life.morning)


# ------------------------------------------------------------------ things you see
func _mesh(what: String, k: Kit) -> void:
	match what:
		"straw":
			for i in 40:
				var a := i * 2.4
				k.tube([Vector3(cos(a) * 0.16, 0.05 + 0.01 * (i % 5), sin(a) * 0.16), Vector3(cos(a + 2.6) * 0.24, 0.10 + 0.012 * (i % 7), sin(a + 2.6) * 0.24)], 0.008, Color(0.90, 0.76, 0.38).darkened(0.05 * (i % 3)), Kit.CLOTH, 4)
			for i in 3:
				k.tube([Vector3(-0.2 + i * 0.1, 0.16, 0.1), Vector3(-0.1 + i * 0.12, 0.24, 0.0), Vector3(0.05 + i * 0.1, 0.16, -0.12), Vector3(0.12 + i * 0.1, 0.06, -0.2)], 0.014, [Color(0.86, 0.16, 0.18), Color(0.20, 0.50, 0.80), Color(0.95, 0.80, 0.25)][i], Kit.CLOTH, 6)
		"flower", "herb", "fern":
			var cols: Array = {"flower": [Color(0.72, 0.52, 0.86), Color(0.98, 0.98, 0.94), Color(0.92, 0.40, 0.52)], "herb": [Color(0.60, 0.50, 0.82), Color(0.95, 0.92, 0.55), Color(0.86, 0.90, 0.80)], "fern": [Color(1.0, 0.82, 0.30)]}[what]
			for i in 9:
				var a := i * 2.4
				var r := 0.05 + 0.016 * i
				var top := Vector3(cos(a) * r, 0.42 + 0.05 * (i % 4), sin(a) * r)
				k.tube([Vector3(cos(a) * r * 0.4, 0, sin(a) * r * 0.4), top], 0.007, Color(0.26, 0.50, 0.20), Kit.SOFT, 5)
				if what == "fern" and i > 0:
					for j in 5:
						k.ball(top * Vector3(1, 0.35 + 0.13 * j, 1) + Vector3(cos(a), 0, sin(a)) * 0.03 * j, Vector3(0.05, 0.008, 0.022), Color(0.24, 0.54, 0.22), Kit.SOFT, 7)
				else:
					for j in 5:
						k.ball(top + Vector3(cos(j * TAU / 5.0) * 0.032, 0, sin(j * TAU / 5.0) * 0.032), Vector3(0.028, 0.012, 0.028), cols[i % cols.size()], Kit.GLOW if what == "fern" else Kit.SOFT, 9)
					k.ball(top + Vector3.UP * 0.008, Vector3.ONE * 0.016, Color(0.96, 0.80, 0.22), Kit.GLOW if what == "fern" else Kit.SOFT, 8)
		"balloon":
			k.ball(Vector3(0, 1.75, 0), Vector3(0.24, 0.29, 0.24), Color.from_hsv(randf(), 0.75, 0.95), Kit.GLAZE, 22)
			k.tube([Vector3(0, 1.46, 0), Vector3(0.05, 1.0, 0.02), Vector3(-0.03, 0.4, 0), Vector3(0, 0.02, 0.05)], 0.005, Color(0.9, 0.9, 0.9), Kit.CLOTH, 4)
		"lamp":
			k.turn(Vector3.ZERO, [[0.075, 0.0], [0.080, 0.02], [0.070, 0.09]], Color(0.72, 0.54, 0.24), Kit.METAL, 18)
			k.turn(Vector3(0, 0.09, 0), [[0.055, 0.0], [0.058, 0.08], [0.050, 0.12]], Color(0.90, 0.94, 0.90), Kit.GLAZE, 18)
			k.turn(Vector3(0, 0.21, 0), [[0.070, 0.0], [0.062, 0.05], [0.030, 0.09], [0.0001, 0.10]], Color(0.72, 0.54, 0.24), Kit.METAL, 18)
			k.tube([Vector3(-0.05, 0.28, 0), Vector3(0, 0.40, 0), Vector3(0.05, 0.28, 0)], 0.006, Color(0.5, 0.5, 0.5), Kit.METAL, 6)
		"flag":
			k.tube([Vector3.ZERO, Vector3(0, 4.2, 0)], [0.045, 0.030], Color(0.86, 0.86, 0.84), Kit.PAINT, 10)
			k.ball(Vector3(0, 4.25, 0), Vector3.ONE * 0.06, Color(0.90, 0.72, 0.26), Kit.METAL, 12)
			for i in 9:
				var z := 0.09 * sin(i * 0.8)
				k.box(Vector3(0.12 + i * 0.17, 3.62, z), Vector3(0.175, 0.50, 0.012), Color(0.96, 0.96, 0.95), Kit.CLOTH, 0.002)
				k.box(Vector3(0.12 + i * 0.17, 3.12, z), Vector3(0.175, 0.50, 0.012), Color(0.86, 0.10, 0.20), Kit.CLOTH, 0.002)
		"doll":
			k.tube([Vector3(0, 0, 0), Vector3(0, 1.5, 0)], 0.03, Color(0.5, 0.36, 0.2), Kit.WOOD, 7)
			k.turn(Vector3(0, 0.45, 0), [[0.32, 0.0], [0.14, 0.62], [0.16, 0.80]], Color(0.95, 0.94, 0.90), Kit.CLOTH, 18, Vector2.ONE, 0.05)
			k.ball(Vector3(0, 1.42, 0), Vector3(0.13, 0.15, 0.13), Color(0.90, 0.78, 0.42), Kit.CLOTH, 14)
			k.tube([Vector3(-0.45, 1.15, 0), Vector3(0.45, 1.15, 0)], 0.045, Color(0.90, 0.78, 0.42), Kit.CLOTH, 8)
			k.turn(Vector3(0, 1.46, 0), [[0.145, 0.0], [0.12, 0.10], [0.0001, 0.15]], Color(0.82, 0.14, 0.16), Kit.CLOTH, 16)
		"basket":
			k.turn(Vector3.ZERO, [[0.15, 0.0], [0.20, 0.12], [0.21, 0.13], [0.18, 0.12], [0.0001, 0.05]], Color(0.70, 0.50, 0.27), Kit.WOOD, 22)
			for i in 5:
				k.ball(Vector3(cos(i * 1.26) * 0.09, 0.14, sin(i * 1.26) * 0.09), Vector3(0.042, 0.055, 0.042), Color.from_hsv(i * 0.21, 0.7, 0.85), Kit.GLAZE, 12)
			k.ball(Vector3(0, 0.17, 0), Vector3(0.06, 0.04, 0.05), Color(0.97, 0.96, 0.92), Kit.CLOTH, 12)
			k.tube([Vector3(-0.19, 0.12, 0), Vector3(-0.12, 0.36, 0), Vector3(0.12, 0.36, 0), Vector3(0.19, 0.12, 0)], 0.012, Color(0.70, 0.50, 0.27), Kit.WOOD, 7)
		"candle":
			k.turn(Vector3.ZERO, [[0.055, 0.0], [0.060, 0.02], [0.052, 0.03], [0.058, 0.16], [0.050, 0.17]], Color(0.86, 0.14, 0.12), Kit.GLAZE, 18)
			k.ball(Vector3(0, 0.13, 0), Vector3(0.028, 0.045, 0.028), Color(1.0, 0.76, 0.30), Kit.GLOW, 10)
			k.turn(Vector3(0, 0.17, 0), [[0.060, 0.0], [0.045, 0.03], [0.0001, 0.05]], Color(0.80, 0.62, 0.24), Kit.METAL, 16)
		"wreath":
			for i in 22:
				var a := TAU * i / 22.0
				k.ball(Vector3(cos(a) * 0.24, 0.03, sin(a) * 0.24), Vector3(0.05, 0.03, 0.05), [Color(0.30, 0.52, 0.22), Color(0.96, 0.96, 0.92), Color(0.72, 0.52, 0.86), Color(0.94, 0.78, 0.26)][i % 4], Kit.SOFT, 9)
			k.turn(Vector3.ZERO, [[0.03, 0.0], [0.03, 0.12]], Color(0.95, 0.93, 0.86), Kit.PAINT, 10)
			k.ball(Vector3(0, 0.16, 0), Vector3(0.02, 0.04, 0.02), Color(1.0, 0.76, 0.30), Kit.GLOW, 9)
		"lights":
			for e: float in [-2.2, 2.2]:
				k.tube([Vector3(e, 0, 0), Vector3(e, 3.6, 0)], 0.04, Color(0.35, 0.36, 0.38), Kit.METAL, 8)
			for i in 15:
				var x := -2.2 + i * 0.314
				k.ball(Vector3(x, 3.5 - 0.6 * (1.0 - pow(x / 2.2, 2.0)), 0), Vector3.ONE * 0.075, [Color(1.0, 0.80, 0.36), Color(1.0, 0.36, 0.30), Color(0.40, 0.90, 0.50), Color(0.40, 0.65, 1.0)][i % 4], Kit.GLOW, 10)


func _thing(what: String, p: Vector2, ghost := false, far := 90.0) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.global_position = _at(p)
	if what in ["doll", "wreath"]:
		n.global_position.y = town.fishing.deck
	if what in ["flag", "lights"]:
		n.rotation.y = absf(p.x + p.y)
	var k := Kit.new()
	_mesh(what, k)
	var mi: MeshInstance3D = k.put(n)
	mi.visibility_range_end = far
	if ghost:
		mi.material_override = Kit.ghost()
	things.append(n)
	return n


## Everything today's step wants to be seen: things to find, pale shapes where something's to go, and what you've already put there
func _dress() -> void:
	for n: Node in things:
		if is_instance_valid(n):
			n.queue_free()
	things.clear()
	if town.map != "centre":
		return
	var f := info()
	var saints := today() == "saints"
	if saints:                                                       # the whole cemetery shines, but for the forgotten ones
		for i in 26:
			var q := YARD + Vector2(-9.2 + 2.6 * (i % 8), -4.0 + 4.4 * float(i / 8)) + Vector2(sin(i * 3.0), cos(i * 2.0)) * 0.3
			if GRAVES.all(func(g: Vector2) -> bool: return (YARD + g + Vector2(0, 1.5)).distance_to(q) > 1.4):
				_thing("candle", q)
		for e: Vector2 in [Vector2(-5.5, -4), Vector2(5.5, -4), Vector2(-5.5, 3), Vector2(5.5, 3), Vector2(0, 0)]:
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.62, 0.28)
			l.light_energy = 1.5
			l.omni_range = 7.5
			add_child(l)
			l.global_position = _at(YARD + e) + Vector3.UP * 0.9
			things.append(l)
	if f.is_empty() or _now().is_empty() and not done_today():
		return
	var at_step: int = 99 if done_today() else int(_now()["step"])
	var steps: Array = f["steps"]
	for i in mini(at_step + 1, steps.size()):
		var s: Dictionary = steps[i]
		if not s["do"] in ["find", "put"]:
			continue
		var all: Array = (s["graves"] as Array).map(func(g: Variant) -> Vector2: return grave(int(g)) + Vector2(0, 1.5)) if s.has("graves") else s["at"]
		for j in all.size():
			var open: bool = i == at_step and left().any(func(x: Variant) -> bool: return int(x) == j)
			if s["do"] == "find" and open:
				var n := _thing(s["what"], all[j])
				var l := OmniLight3D.new()                              # (a little light, so that you see it from further off)
				l.light_color = Color(1.0, 0.86, 0.45)
				l.light_energy = 0.7 if s["what"] != "fern" else 2.6
				l.omni_range = 2.6 if s["what"] != "fern" else 6.0
				l.position.y = 0.6
				n.add_child(l)
			elif s["do"] == "put" and (open or s.get("keep", false)):
				_thing(s["what"], all[j], open)


func build() -> void:
	if town.map != "centre":
		return
	var k := Kit.new()
	var stone := [Color(0.62, 0.61, 0.58), Color(0.34, 0.33, 0.35), Color(0.72, 0.68, 0.60), Color(0.46, 0.42, 0.40)]
	var boxes: Array = []
	var all: Array = GRAVES.duplicate()
	for x: float in [-8.0, -2.6, 0.0, 5.2, 8.0]:
		all.append(Vector2(x, -5.6))
	for x: float in [-8.0, 8.0]:
		all.append(Vector2(x, 4.4))
	for i in all.size():
		var g := _at(YARD + all[i])
		var c: Color = stone[i % 4]
		k.box(g + Vector3(0, 0, 0.2), Vector3(1.05, 0.22, 2.0), c, Kit.PAINT, 0.03)
		k.box(g + Vector3(0, 0.22, -0.72), Vector3(0.95, 0.85 + 0.12 * (i % 3), 0.14), c.lightened(0.05), Kit.PAINT, 0.05)
		k.box(g + Vector3(0, 0.95 + 0.12 * (i % 3), -0.72), Vector3(0.10, 0.50, 0.09), c.lightened(0.1), Kit.PAINT, 0.01)
		k.box(g + Vector3(0, 1.20 + 0.12 * (i % 3), -0.72), Vector3(0.32, 0.09, 0.09), c.lightened(0.1), Kit.PAINT, 0.01)
		for j in 14:
			k.ball(g + Vector3(-0.30 + 0.046 * j, 0.29 + 0.03 * (j % 3), 0.2 + 0.10 * sin(j * 3.0)), Vector3(0.042, 0.036, 0.042), [Color(0.95, 0.80, 0.30), Color(0.97, 0.97, 0.95), Color(0.80, 0.42, 0.60)][(i + j) % 3], Kit.SOFT, 9)
		boxes.append([g + Vector3(0, 0.4, 0.1), Vector3(1.1, 0.9, 2.1)])
		if absf(all[i].x) < 9.0:
			blocks.append([g.x, g.z, 0.5])
	for q: Array in [[Vector2(-10.5, -8), Vector2(10.5, -8)], [Vector2(-10.5, -8), Vector2(-10.5, 10)], [Vector2(10.5, -8), Vector2(10.5, 10)], [Vector2(-10.5, 10), Vector2(-3.1, 10)], [Vector2(3.1, 10), Vector2(10.5, 10)]]:          # a low wall with a gate
		var a := YARD + (q[0] as Vector2)
		var b := YARD + (q[1] as Vector2)
		var n := int(a.distance_to(b) / 1.6) + 1
		for i in n:
			var m := a.lerp(b, (i + 0.5) / n)
			var g := _at(m)
			var s := Vector3(absf(a.x - b.x) / n + 0.02 if a.x != b.x else 0.34, 1.1, absf(a.y - b.y) / n + 0.02 if a.y != b.y else 0.34)
			k.box(g - Vector3.UP * 0.2, s, Color(0.58, 0.36, 0.28).darkened(0.05 * (i % 3)), Kit.BAKED, 0.01)
			k.box(g + Vector3.UP * 0.9, s * Vector3(1, 0, 1) + Vector3(0.08, 0.08, 0.08), Color(0.62, 0.60, 0.56), Kit.PAINT, 0.01)
			boxes.append([g + Vector3.UP * 0.6, s + Vector3(0, 0.8, 0)])
			blocks.append([m.x, m.y, 0.6])
	for e: float in [-3.1, 3.1]:
		var g := _at(YARD + Vector2(e, 10))
		k.box(g, Vector3(0.45, 2.1, 0.45), Color(0.58, 0.36, 0.28), Kit.BAKED, 0.02)
	k.put(self)
	var l := Label3D.new()                                         # Grandpa (Grandma writes letters, and comes to dinner)
	l.text = "Stanisław\nnasz dziadek"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 48
	l.pixel_size = 0.0022
	l.modulate = Color(0.95, 0.86, 0.60)
	l.outline_size = 0
	l.position = _at(grave(3)) + Vector3(0, 0.75, -0.64)
	add_child(l)
	var b := StaticBody3D.new()
	for q: Array in boxes:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		b.add_child(c)
	add_child(b)


# ------------------------------------------------------------------ the scenes
## Grandpa (asked: "a ghost appears to you telling you to be good, help people, help animals, don't drink too much alcohol, go to church, eat pierogi"): kind and a little funny, never frightening
func _show_ghost() -> void:
	var g := grave(3)
	_ghost = Folk.new()
	_ghost.painted = true
	_ghost.setup("today", 15, "old")
	_ghost.hold("")
	_ghost.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ghost)
	_ghost.global_position = _at(g) + Vector3(0, 0.25, 0.1)
	_ghost.rotation.y = PI
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode blend_mix, cull_back, depth_draw_always, shadows_disabled;\nuniform float k = 1.0;\nvoid fragment() {\n	vec3 c = pow(COLOR.rgb, vec3(2.2));\n	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);\n	ALBEDO = mix(c, vec3(0.45, 0.66, 1.0), 0.45);\n	EMISSION = mix(c, vec3(0.35, 0.58, 1.0), 0.5) * (0.22 + 0.5 * rim);\n	ROUGHNESS = 1.0;\n	ALPHA = clamp((0.62 + 0.3 * rim) * k, 0.0, 1.0);\n}\n"
	var m := ShaderMaterial.new()
	m.shader = sh
	for q: Node in _ghost.find_children("*", "MeshInstance3D", true, false):
		(q as MeshInstance3D).material_override = m
		(q as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = Color(0.60, 0.80, 1.0)
	l.light_energy = 0.9
	l.omni_range = 7.0
	l.position = Vector3(0, 1.4, -1.2)
	_ghost.add_child(l)
	_ghost.set_meta("y", _ghost.global_position.y)
	var w: CharacterBody3D = town.walker
	w.place(_at(g + Vector2(0.4, 3.1)) + Vector3.UP * 0.1, 0.0)
	w._pitch = -0.20
	w.cam.rotation.x = -0.20
	Sfx.near("bell", -10.0)
	var who := ["Grandpa Staszek", "Dziadek Staszek"]
	_say_all([[who, ["Don't be afraid, it's only me, Grandpa Staszek! Look how you've grown. Thank you for the light. It's so nice when somebody remembers.", "Nie bój się, to tylko ja, dziadek Staszek! Ależ ty rośniesz. Dziękuję za światełko. To takie miłe, gdy ktoś pamięta."]],
		[who, ["I've only got a minute, so listen. Be good. Help people: a bag's half as heavy when two carry it. And help animals, because they can't ask.", "Mam tylko chwilkę, więc posłuchaj. Bądź dobrym człowiekiem. Pomagaj ludziom: torba jest o połowę lżejsza, gdy niosą ją dwie osoby. I pomagaj zwierzętom, bo one nie umieją poprosić."]],
		[who, ["Go to church now and then, and sit there quietly. And when you're grown up: not too much vodka! I know what I'm talking about, ask Grandma.", "Zajrzyj czasem do kościoła i posiedź tam w ciszy. A kiedy dorośniesz: nie za dużo wódki! Wiem, co mówię, spytaj babcię."]],
		[who, ["And eat pierogi! With butter and onion. Up here they're good, but Grandma's are better. ...I'm proud of you. Now run along, it's getting cold.", "I jedz pierogi! Z masełkiem i cebulką. Tu na górze też są dobre, ale babcine są lepsze. ...Jestem z ciebie dumny. A teraz zmykaj, bo robi się zimno."]]], func() -> void:
			var g2 := _ghost
			_ghost = null
			var t := create_tween()
			t.tween_property(g2, "global_position:y", g2.global_position.y + 6.0, 3.0).set_ease(Tween.EASE_IN)
			t.parallel().tween_method(func(a: float) -> void: m.set_shader_parameter("k", a), 1.0, 0.0, 2.6)
			t.tween_callback(func() -> void:
				g2.queue_free()
				process_mode = Node.PROCESS_MODE_INHERIT
				step_done()))


## One card after another, then something
func _say_all(l: Array, then: Callable) -> void:
	if l.is_empty():
		then.call()
		return
	town.hud.card(l[0][0], l[0][1], "", _say_all.bind(l.slice(1), then))
	if town.hud._page is Control:                                     # (at the bottom, without the dark: you want to see who's talking)
		if _ghost != null and is_instance_valid(_ghost):
			(town.hud._page as Control).anchor_top = 0.50
		else:                                                      # (at the table: over it)
			(town.hud._page as Control).anchor_bottom = 0.44
		town.hud._shade.visible = false


func _show_supper() -> void:
	var F: Node3D = town.flat
	town.walker.get_off()
	town.walker.place(F._w(0.0, F.TABLE - 1.75) + Vector3.UP * 0.1, F.start_way())
	town.walker._pitch = -0.06                                       # (the card's at the top: the table under it)
	town.walker.cam.rotation.x = -0.06
	var k := Kit.new()
	var on := Node3D.new()
	F.add_child(on)
	_own.append(on)
	var seats := [[0.0, F.TABLE + 0.86, PI, "zofia"], [-1.28, F.TABLE, -PI * 0.5, "ola"], [1.28, F.TABLE, PI * 0.5, "wanda"]]
	for s: Array in seats:
		var q: Dictionary = town.life.People.LIST[s[3]]
		var f := Folk.new()
		f.setup(q["kind"], q["n"], str(q.get("age", "")))
		f.hold("")
		F.add_child(f)
		_own.append(f)
		f.position = F.at(s[0], 0.018, s[1])
		f.rotation.y = s[2]
		f.sit_at(0.475)
		f.state = "talk"
		if town.life.home.size() < 3:
			F._chair(k, s[0], s[1], s[2])
	k.box(F.at(0.0, 0.775, F.TABLE), Vector3(1.75, 0.006, 1.0), Color(0.97, 0.97, 0.95), Kit.CLOTH, 0.002)          # a white cloth, hay under it, candles, a small tree
	for i in 40:
		k.tube([F.at(-0.85 + 0.043 * i, 0.774, F.TABLE - 0.5), F.at(-0.86 + 0.043 * i, 0.768, F.TABLE - 0.56 - 0.02 * (i % 3))], 0.003, Color(0.80, 0.72, 0.36), Kit.CLOTH, 4)
	for x: float in [-0.12, 0.12]:
		k.turn(F.at(x, 0.78, F.TABLE + 0.05), [[0.02, 0.0], [0.018, 0.20]], Color(0.97, 0.95, 0.88), Kit.PAINT, 10)
		k.ball(F.at(x, 1.0, F.TABLE + 0.05), Vector3(0.012, 0.03, 0.012), Color(1.0, 0.80, 0.40), Kit.GLOW, 8)
	k.put(on)
	for i in 6:
		var id: String = ["barszcz", "makowki", "moczka", "pierogi", "kompot", "gingerbread"][i]
		if Food.has(id):
			var m: Node3D = Food.model(id)
			m.position = F.at(-0.72 + (i % 3) * 0.72, 0.785, F.TABLE - 0.24 + 0.5 * float(i / 3))
			on.add_child(m)
	Sfx.near("bikebell")
	var z := ["Pani Zofia", "Pani Zofia"]
	_say_all([[["Christmas Eve", "Wigilia"], ["The first star's out! Everybody breaks a piece off everybody else's wafer, and wishes them something good. Then twelve dishes: a spoonful of each brings a good month.", "Jest pierwsza gwiazdka! Wszyscy łamią się opłatkiem i życzą sobie czegoś dobrego. A potem dwanaście potraw: łyżka każdej to jeden dobry miesiąc."]],
		[z, ["In Silesia we have makówki and moczka on this table, and in the east of Poland kutia. My husband came from there. So we have three puddings, and nobody's cross about it.", "Na Śląsku na wigilijnym stole są makówki i moczka, a na wschodzie kutia. Mój mąż był stamtąd. Dlatego mamy trzy desery i nikt się nie gniewa."]],
		[["Pani Wanda", "Pani Wanda"], ["I was going to sit alone with the cats tonight. And here I am in the empty place, and it isn't empty any more. Thank you, my dear.", "Miałam dziś siedzieć sama z kotami. A siedzę na pustym miejscu i już nie jest puste. Dziękuję ci, kochanie."]],
		[["Under the little tree", "Pod choinką"], ["A parcel with your name on it: a woolly scarf from Pani Zofia, and 20 zł from Grandma's letter. And outside, very quietly, it's snowing.", "Leży paczka z twoim imieniem: wełniany szalik od pani Zofii i 20 zł z listu od babci. A na dworze, cichutko, pada śnieg."]]], func() -> void:
			town.life.money += 20
			_clean()
			step_done())


# ------------------------------------------------------------------ all sixty: Grandma comes to dinner, as her letter promised
const SEATS := [[-1.28, 0.0, -PI * 0.5, true], [1.28, 0.0, PI * 0.5, true], [-1.15, 1.45, PI - 0.45, false], [1.15, 1.45, PI + 0.45, false], [-2.0, 0.95, -PI * 0.5 - 0.7, false], [2.0, 0.95, PI * 0.5 + 0.7, false]]
const THEIRS := [["I only came for the pierogi. ...That's not true. I came because of you.", "Ja tylko na pierogi. ...Nieprawda. Dla ciebie."], ["I remember the first day: a new face on the Rynek. And now? The town wouldn't be the same without you.", "Pamiętam ten pierwszy dzień: nowa twarz na Rynku. A dziś? Bez ciebie to już nie byłoby to samo miasto."], ["If there were a star for every good deed, we'd soon run out of sky.", "Gdyby za każdy dobry uczynek była gwiazda, zabrakłoby nieba."]]
func grandma() -> void:
	var F: Node3D = town.flat
	var life: Node = town.life
	if F == null or str(life.told.get("grandma", "")) != "coming" or not _own.is_empty():
		return
	if town.party and town.party.evening:
		town.hud.tell("First your guests! Then Grandma.", "Najpierw twoi goście! Potem babcia.")
		return
	life.alight()
	town.walker.place(F._w(0.0, F.TABLE - 1.9) + Vector3.UP * 0.1, F.start_way())
	town.walker._pitch = -0.05
	town.walker.cam.rotation.x = -0.05
	var on := Node3D.new()
	F.add_child(on)
	_own.append(on)
	var who: Array = life.People.LIST.keys().filter(func(k: String) -> bool: return not life.People.LIST[k].has("summer") and life.People.LIST[k].has("kind") and not life.People.LIST[k].has("kid") and k in life.People.FRIENDS)          # (children are in bed by then)
	who.sort_custom(func(a: String, b: String) -> bool: return int(life.stars.get(a, 0)) > int(life.stars.get(b, 0)))          # (your best friends)
	_seat(F, "today_w", 97, "old", [0.0, 0.86, PI, true])
	for i in mini(SEATS.size(), who.size()):
		var q: Dictionary = life.People.LIST[who[i]]
		_seat(F, q["kind"], q["n"], str(q.get("age", "")), SEATS[i])
	var i := 0
	for id: String in ["rolada", "kluski", "modra", "pierogi", "barszcz", "bigos", "golabki", "applecake"]:
		if Food.has(id):
			var m: Node3D = Food.model(id)
			m.position = F.at(-0.66 + (i % 4) * 0.44, 0.785, F.TABLE - 0.26 + 0.46 * float(i / 4))
			on.add_child(m)
			i += 1
	Sfx.near("bikebell")
	Sfx.near("clap", -8.0)
	var g := ["Grandma", "Babcia"]
	var cards: Array = [[g, ["Here I am, and I've brought everybody! Look at that: sixty good things on the shelves. And I was going to bring jars...", "Jestem, i przywiozłam wszystkich! No proszę: sześćdziesiąt pyszności na półkach. A ja chciałam przywieźć słoiki..."]]]
	for j in mini(3, who.size()):
		cards.append([life.People.name_of(who[j]), THEIRS[j]])
	cards.append([g, ["You know, I left you an empty flat on purpose. Shelves can be filled in a shop. But a table full of friends: that's something nobody sells.", "Wiesz, to mieszkanie było puste specjalnie. Półki można zapełnić w sklepie. Ale stołu pełnego przyjaciół nikt nie sprzedaje."]])
	cards.append([g, ["And now eat, all of you, before it gets cold! Enjoy it! ...And who's going to play the accordion?", "A teraz jedzcie wszyscy, bo stygnie! Smacznego! ...A kto zagra na akordeonie?"]])
	_say_all(cards, func() -> void:
		life.told["grandma"] = "came"
		life.money += 100
		life.save()
		_clean()
		town.hud.open("full"))


func _seat(F: Node3D, kind: String, n: int, age: String, s: Array) -> void:
	var f := Folk.new()
	f.process_mode = Node.PROCESS_MODE_ALWAYS                        # (they go on moving while you read)
	f.setup(kind, n, age)
	f.hold("")
	F.add_child(f)
	_own.append(f)
	f.position = F.at(s[0], 0.018, F.TABLE + float(s[1]))
	f.rotation.y = s[2]
	f.state = "talk"
	if s[3]:
		f.sit_at(0.475)


func _clean() -> void:
	for n: Node in _own:
		if is_instance_valid(n):
			n.queue_free()
	_own.clear()


func _show_fireworks() -> void:
	var g: Node = preload("res://scripts/parade.gd").new()
	g.scene = "fireworks"
	town.hud.play(g, true)


func _show_parade() -> void:
	var g: Node = preload("res://scripts/parade.gd").new()
	g.scene = "parade"
	town.hud.play(g, true)


# ------------------------------------------------------------------ all the time
var _again := 0.0
func _process(dt: float) -> void:
	_t += dt
	if town.life == null or town.walker == null:
		return
	if _day != town.life.day:
		_day = town.life.day
		_clean()
		_dress()
		_again = 1.0 if step().get("do", "") in ["dusk", "show", "riddle"] and not step().has("at") else 0.0
	if _again > 0.0 and town.hud.page == "" and not Settings.has_arg("nofeast"):          # (the game was closed in the middle of a scene: here it is again)
		_again -= dt
		if _again <= 0.0:
			_begin_step(int(_now()["step"])) if step().get("do", "") != "riddle" else _read_riddle()
	if has_meta("won") and town.hud.page == "":
		remove_meta("won")
		step_done()
	if _ghost:
		_ghost.global_position.y = float(_ghost.get_meta("y")) + 0.18 + 0.10 * sin(_t * 1.6)
	for n: Node in things:
		if is_instance_valid(n) and n.get_child_count() > 1:
			n.rotation.y += dt * 0.8
