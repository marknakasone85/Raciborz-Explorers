extends Node3D
## A day with guests (/root/Town/Party, the town's map; asked): choose a dinner at your table, collect what it needs (shops sell some of it, neighbours give the rest for a solved riddle), invite three people, cook at your stove
## (cook_game.gd), and in the evening: who sits where (seat_game.gd), a story from each with a question, and a round of Makao (cards_game.gd). What it's all about is in data/dinners.gd. Kept in life.told["party"].

const Dinners := preload("res://scripts/data/dinners.gd")
const Words := preload("res://scripts/data/words.gd")
const Food := preload("res://scripts/food.gd")
const Kit := preload("res://scripts/kit.gd")
const GUESTS := 3
var town: Node3D
var here: Array[Node3D] = []                # the guests at the table, and what's on it
var right := 0                              # questions answered well
var evening := false
var _phase := "seat"                       # where the evening's got to: "seat", "0" to "2" (a story), "cards"


func plan() -> Dictionary:
	var d: Variant = town.life.told.get("party", {})
	return d if d is Dictionary and d.has("dish") and int(d["dish"]) in [1, 2, 3] else {}


func dish() -> Dictionary:
	return Dinners.DISHES[int(plan()["dish"]) - 1] if not plan().is_empty() else {}


func _keep(d: Dictionary) -> void:
	if d.is_empty():
		town.life.told.erase("party")
	else:
		town.life.told["party"] = d
	town.life.save()


func missing() -> Array:
	var p := plan()
	return [] if p.is_empty() else dish()["need"].filter(func(k: String) -> bool: return not k in p.get("have", []))


func guests() -> Array:
	return (plan().get("guests", []) as Array).filter(func(k: Variant) -> bool: return Dinners.STORIES.has(str(k)))


func start(n: int) -> void:
	_keep({"dish": n, "have": [], "guests": [], "cooked": false})
	var d: Dictionary = Dinners.DISHES[n - 1]
	town.hud.card(d["name"], [list_text(false) + " Then invite three people, cook, and in the evening they come!", list_text(true) + " Potem zaproś trzy osoby, ugotuj, a wieczorem przyjdą goście!"], d["foods"][0], next)


func list_text(pl: bool) -> String:
	var out: Array = dish()["need"].map(func(k: String) -> String:
		var t: Dictionary = Dinners.THINGS[k]
		var where: String
		if t.has("shop"):
			where = town.life.Foods.SHOPS[t["shop"]]["in"] if pl else "in " + (town.life.Foods.SHOPS[t["shop"]]["name"][0] as String).to_lower()
		else:
			where = "ma: %s" % town.life.People.LIST[t["who"]]["name"] if pl else "from %s" % town.life.People.LIST[t["who"]]["name"]
		return "%s (%s)" % [t["name"][1 if pl else 0], where])
	return ("Potrzebne składniki: %s." if pl else "You need: %s.") % ", ".join(out)


## Leads to the next thing to be done
func next() -> void:
	var i := idea()
	if not i.is_empty():
		town.life.lead([i[0], i[2]])


## For "What now?": [what, why, where, picture]; [] when there's no dinner planned
func idea() -> Array:
	if plan().is_empty():
		return []
	var from: Vector3 = town.walker.global_position
	var m := missing()
	if not m.is_empty():
		var spots: Array = m.map(func(k: String) -> Array:
			var t: Dictionary = Dinners.THINGS[k]
			return [k, town.life.shop_at(t["shop"]) if t.has("shop") else town.life.folk[t["who"]].global_position])
		spots.sort_custom(func(a: Array, b: Array) -> bool: return a[1].distance_to(from) < b[1].distance_to(from))
		var t: Dictionary = Dinners.THINGS[spots[0][0]]
		var who: Array = town.life.Foods.SHOPS[t["shop"]]["name"] if t.has("shop") else [town.life.People.LIST[t["who"]]["name"], town.life.People.LIST[t["who"]]["name"]]
		return [["For the dinner: %s" % t["name"][0], "Do obiadu: %s" % t["name"][1]], ["%s. Still missing: %d." % [who[0], m.size()], "%s. Brakuje jeszcze: %d." % [who[1], m.size()]], spots[0][1], ""]
	if guests().size() < GUESTS:
		var free: Array = Dinners.STORIES.keys().filter(func(k: String) -> bool: return not k in guests() and town.life.folk.has(k))
		free.sort_custom(func(a: String, b: String) -> bool: return town.life.folk[a].global_position.distance_to(from) < town.life.folk[b].global_position.distance_to(from))
		return [["Invite somebody to dinner", "Zaproś kogoś na obiad"], ["%d of %d have said yes. %s isn't far." % [guests().size(), GUESTS, town.life.People.LIST[free[0]]["name"]], "Zaproszeni: %d z %d. Niedaleko jest %s." % [guests().size(), GUESTS, town.life.People.LIST[free[0]]["name"]]], town.life.folk[free[0]].global_position, ""]
	if not plan().get("cooked", false):
		return [["Cook the dinner", "Ugotuj obiad"], ["You've got everything. The stove's waiting.", "Masz już wszystko. Kuchenka czeka."], stove(), ""]
	return [["Ask your guests to the table", "Poproś gości do stołu"], ["Dinner's ready!", "Obiad gotowy!"], town.flat.table(), ""]


func stove() -> Vector3:
	return town.flat._w(0.0, town.flat.deep - 1.45)


func status() -> String:
	if plan().is_empty() or evening:
		return ""
	var all: int = dish()["need"].size()
	if missing().is_empty() and guests().size() >= GUESTS:
		return Words.two("Dinner: now cook!", "Obiad: teraz gotowanie!") if not plan().get("cooked", false) else Words.two("Dinner's ready: to the table!", "Obiad gotowy: do stołu!")
	return Words.two("Dinner: %d of %d things, %d of %d guests" % [all - missing().size(), all, guests().size(), GUESTS], "Obiad: składniki %d z %d, goście %d z %d" % [all - missing().size(), all, guests().size(), GUESTS])


# ------------------------------------------------------------------ what F does at home
func offer(p: Vector3) -> Array:
	if evening and town.flat.inside(p):
		return ["party:go_on", "Go on with the evening", "Wróć do gości"]
	if evening or town.flat == null or not town.life.told.has("letter") or not town.flat.inside(p):
		return []
	var q: Vector3 = town.flat.to_local(p)
	var u := -q.z
	if Vector2(q.x + 0.35, u - town.flat.TABLE).length() < 1.9 and town.life.bag.is_empty() or Vector2(q.x, u - town.flat.TABLE).length() < 1.5:
		if plan().is_empty():
			return ["party:plan", "Plan a dinner for guests", "Zaplanuj obiad dla gości"]
		if plan().get("cooked", false) and guests().size() >= GUESTS:
			return ["party:begin", "Ask your guests to the table", "Poproś gości do stołu"]
		return ["party:list", "Look at the recipe", "Zajrzyj do przepisu"]
	if not plan().is_empty() and missing().is_empty() and not plan().get("cooked", false) and u > town.flat.deep - 2.4 and absf(q.x) < 1.9:
		return ["party:cook", "Cook the dinner", "Ugotuj obiad"]
	return []


func use(what: String) -> void:
	match what:
		"plan":
			var s := int(town.life.stars.get("party", 0))
			var ways: Array = []
			for i in 3:
				ways.append([("★  " if s > i else "☆  ") + Dinners.DISHES[i]["name"][0], ("★  " if s > i else "☆  ") + Dinners.DISHES[i]["name"][1], town.hud.how.bind("party", start.bind(i + 1))])
			ways.append(["Read Grandma's letter again", "Przeczytaj jeszcze raz list od babci", town.life.read_letter])
			town.hud.ask(["Guests are coming!", "Będą goście!"], ["What shall we cook?", "Co ugotujemy?"], ways)
		"list":
			town.hud.ask(dish()["name"], [list_text(false) + (" You've still to find: %s." % ", ".join(missing().map(func(k: String) -> String: return Dinners.THINGS[k]["name"][0])) if not missing().is_empty() else " You've got everything!"),
				list_text(true) + (" Brakuje jeszcze: %s." % ", ".join(missing().map(func(k: String) -> String: return Dinners.THINGS[k]["name"][1])) if not missing().is_empty() else " Masz już wszystko!")],
				[["Show me the way", "Pokaż mi drogę", next], ["Another dinner instead", "Wolę inny obiad", func() -> void:
					_keep({})
					use("plan")]])
		"cook":
			if not missing().is_empty():
				town.hud.tell("Something's still missing: %s." % ", ".join(missing().map(func(k: String) -> String: return Dinners.THINGS[k]["name"][0])), "Jeszcze czegoś brakuje: %s." % ", ".join(missing().map(func(k: String) -> String: return Dinners.THINGS[k]["name"][1])))
				return
			_game("cook", int(plan()["dish"]))
		"begin": begin()
		"go_on":
			match _phase:
				"seat": _game("seat", int(plan()["dish"]))
				"cards": _game("cards", int(plan()["dish"]))
				_: _story(int(_phase))


func _game(which: String, level: int) -> void:
	town.hud.how(which, _start_game.bind(which, level))


func _start_game(which: String, level: int) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which).new()
	g.level = level
	town.hud.play(g, true)


func cooked() -> void:
	var d := plan()
	d["cooked"] = true
	_keep(d)
	next()


# ------------------------------------------------------------------ ingredients
## What this shop has for the recipe: ids
func in_shop(k: String) -> Array:
	return missing().filter(func(i: String) -> bool: return Dinners.THINGS[i].get("shop", "") == k)


func got(id: String) -> void:
	var d := plan()
	if d.is_empty() or id in d["have"]:
		return
	d["have"].append(id)
	_keep(d)
	Sfx.near("coin")
	next()


func buy(id: String) -> bool:
	var price := int(Dinners.THINGS[id]["price"])
	if town.life.money < price:
		return false
	town.life.money -= price
	got(id)
	return true


## Somebody you talk to: have they got something for the dinner, or could they come? True: it's been said
func talk(who: String) -> bool:
	if plan().is_empty() or evening or who in town.life.round_:
		return false
	for id: String in missing():
		if Dinners.THINGS[id].get("who", "") == who:
			_riddle(who, id)
			return true
	if Dinners.STORIES.has(who) and not who in guests() and guests().size() < GUESTS and not plan().get("later", []).has(who):
		var n: String = town.life.People.LIST[who]["name"]
		town.hud.ask([n, n], ["Would you like to invite %s to dinner?" % n, "Może obiad z %s?" % town.life.People.LIST[who]["pl"][2]], [["Come to dinner at my place!", "Zapraszam do mnie na obiad!", invite.bind(who)], ["Something else", "Coś innego", func() -> void: town.life._talk(who, true)]])
		return true
	return false


func _riddle(who: String, id: String) -> void:
	var n: String = town.life.People.LIST[who]["name"]
	var k: int = absi(hash(who + id)) % Dinners.RIDDLES.size()
	var q: Array = Dinners.RIDDLES[k]
	var t: Array = Dinners.THINGS[id]["name"]
	var ways: Array = []
	for i in 3:
		ways.append([q[1][i][0], q[1][i][1], func() -> void:
			if i == int(q[2]):
				got(id)
				town.hud.say(n, ["That's right! Here you are: %s. And good luck with the cooking!" % t[0], "Zgadza się! Proszę, oto %s. I powodzenia w kuchni!" % t[1]])
			else:
				town.hud.say(n, ["No, think again! Ask me once more.", "Nie, pomyśl jeszcze! Zagadaj do mnie jeszcze raz."])])
	town.hud.ask([n, n], ["%s? You can have some from me, if you solve my riddle. %s" % [(t[0] as String).capitalize(), q[0][0]], "%s? Dam ci, jeśli zgadniesz moją zagadkę. %s" % [(t[1] as String).substr(0, 1).to_upper() + (t[1] as String).substr(1), q[0][1]]], ways)


func invite(who: String) -> void:
	var d := plan()
	d["guests"].append(who)
	_keep(d)
	Sfx.near("coin")
	town.hud.say(town.life.People.LIST[who]["name"], Dinners.YES[absi(hash(who)) % Dinners.YES.size()])
	next()


# ------------------------------------------------------------------ the evening
func begin() -> void:
	evening = true
	_phase = "seat"
	right = 0
	town.life.lead([])
	town.life.minute = maxf(town.life.minute, 18 * 60)
	town.life.paint_sky()
	var F: Node3D = town.flat
	const Folk := preload("res://scripts/folk.gd")
	var seats := [[0.0, F.TABLE + 0.86, PI], [-1.28, F.TABLE, -PI * 0.5], [1.28, F.TABLE, PI * 0.5]]
	var k := Kit.new()
	for i in GUESTS:
		var who: String = guests()[i]
		var q: Dictionary = town.life.People.LIST[who]
		var f := Folk.new()
		f.setup(q["kind"], q["n"], str(q.get("age", "")))
		f.hold("")
		F.add_child(f)
		here.append(f)
		f.position = F.at(seats[i][0], 0.018, seats[i][1])
		f.rotation.y = seats[i][2]
		f.sit_at(0.475)
		f.state = "talk"
		town.life.folk[who].visible = false
		if town.life.home.size() < 3:                                  # (your flat may not have chairs for everybody yet)
			F._chair(k, seats[i][0], seats[i][1], [PI, PI * 0.5, -PI * 0.5][i])
	var on := Node3D.new()
	F.add_child(on)
	here.append(on)
	k.put(on)
	var foods: Array = dish()["foods"]
	for i in foods.size():
		if Food.has(foods[i]):
			var m: Node3D = Food.model(foods[i])
			m.position = F.at((i - (foods.size() - 1) * 0.5) * 0.36, 0.778, F.TABLE - 0.12)
			m.scale = Vector3.ONE * 1.2
			on.add_child(m)
	town.walker.place(F._w(0.0, F.TABLE - 1.75) + Vector3.UP * 0.1, F.start_way())
	Sfx.near("bikebell")
	town.hud.card(["They're here!", "Już są!"], ["The bell rings, and in they come. It smells wonderful! First of all: who sits where?", "Dzwonek do drzwi i wchodzą goście. Jak tu pachnie! Najpierw pytanie: kto gdzie usiądzie?"], foods[0], _game.bind("seat", int(plan()["dish"])))


## Everybody's in their place: now the stories, one after another
func seated() -> void:
	_story(0)


func _story(i: int) -> void:
	_phase = str(i) if i < GUESTS else "cards"
	if i >= GUESTS:
		town.hud.card(["And now: cards!", "A teraz karty!"], ["%d of 3 questions right. Somebody's brought a pack of cards: a round of Makao!" % right, "Dobre odpowiedzi: %d z 3. Ktoś przyniósł talię kart: zagrajmy w makao!" % right], "", town.hud.how.bind("makao%d" % int(plan()["dish"]), _game.bind("cards", int(plan()["dish"]))))
		return
	var who: String = guests()[i]
	var s: Array = Dinners.STORIES[who]
	var n: String = town.life.People.LIST[who]["name"]
	town.hud.card([n + " tells a story", "Opowieść: " + n], s[0], "", func() -> void:
		var ways: Array = []
		for a in 3:
			ways.append([s[2][a][0], s[2][a][1], func() -> void:
				var ok: bool = a == int(s[3])
				right += int(ok)
				Sfx.near("coin" if ok else "thunk")
				town.hud.card(["That's right!", "Zgadza się!"] if ok else ["Not quite", "Nie całkiem"], ["You were listening well." if ok else "The answer is: %s." % s[2][s[3]][0], "Świetnie słuchasz!" if ok else "Dobra odpowiedź: %s." % s[2][s[3]][1]], "", _story.bind(i + 1))])
		town.hud.ask([n, n], s[1], ways))


## The cards are over. won_: did you win?
func done(won_: bool) -> void:
	var n := int(plan()["dish"])
	var d: Dictionary = dish()
	var life: Node = town.life
	var star := int(life.stars.get("party", 0))
	if right >= 2:
		star = maxi(star, n)
	for f: String in d["foods"]:
		if not life.has(f):
			life.bag.append(f)
	var got_: int = life.won("party", star, 6 + 3 * n + (4 if won_ else 0))
	over()
	_keep({})
	Sfx.near("clap")
	town.hud.card(["What an evening!", "Co za wieczór!"], ["Everybody's full and happy. They've left %d zł for the housekeeping, and there's something over for your shelf." % got_ + ("" if right >= 2 else " For the star, listen to the stories: two of three questions."), "Wszyscy najedzeni i zadowoleni. Dorzucili %d zł do domowej kasy, a na półkę też coś zostało." % got_ + ("" if right >= 2 else " Na gwiazdkę słuchaj uważnie: dwie dobre odpowiedzi z trzech.")], d["foods"][0])


## Everybody goes home (also when you leave in the middle of it)
func over() -> void:
	evening = false
	for n in here:
		if is_instance_valid(n):
			n.queue_free()
	here.clear()
	for who: String in guests():
		if town.life.folk.has(who):
			town.life.folk[who].visible = true


func _process(_dt: float) -> void:
	if evening and town.hud.page == "" and town.walker and not town.flat.inside(town.walker.global_position):
		over()                                                          # (you've walked out: they wait for another evening)
