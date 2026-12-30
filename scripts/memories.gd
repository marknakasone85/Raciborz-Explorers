extends RefCounted
## Save points, and the calendar you can turn (asked, 30 December 2026: "it would be nice to have save points or the ability to start a month"). Profile "points": [{"id", "auto", "why" [en, pl], "when" (the computer's own clock), "life"}], the newest first.
## By itself one is kept at the beginning of every month, before you go back to another one, before you turn the calendar and before you begin again: nothing's ever lost. into(): the page, for the first screen and for the town.

const Words := preload("res://scripts/data/words.gd")
const Year := preload("res://scripts/data/year.gd")
const Foods := preload("res://scripts/data/foods.gd")
const UI := preload("res://scripts/ui.gd")
const MINE := 6                      # so many of your own, and so many kept by themselves
const AUTO := 5


static func points() -> Array:
	return (Profile.data["points"] as Array).filter(func(q: Variant) -> bool: return q is Dictionary and q.get("life") is Dictionary and q.get("why") is Array and (q["why"] as Array).size() == 2)


static func _auto(q: Dictionary) -> bool:
	return q.get("auto", false) is bool and q.get("auto", false)


## What's in Profile "life" now (life.gd save() first). false: six of your own are there already
static func keep(why: Array, auto := false) -> bool:
	var life: Dictionary = Profile.data["life"]
	if life.is_empty():
		return false
	var l := points()
	if not auto and l.filter(func(q: Dictionary) -> bool: return not _auto(q)).size() >= MINE:
		return false
	var id := 1
	for q: Dictionary in l:
		id = maxi(id, int(q.get("id", 0)) + 1)
	l.push_front({"id": id, "auto": auto, "why": why, "when": Time.get_datetime_string_from_system(false, true).substr(0, 16), "life": life.duplicate(true)})
	var out: Array = []
	var n := 0
	for q: Dictionary in l:                                          # (a loop: a lambda only counts for itself)
		n += int(_auto(q))
		if not _auto(q) or n <= AUTO:
			out.append(q)
	Profile.data["points"] = out
	Profile.save()
	return true


static func forget(id: int) -> void:
	Profile.data["points"] = points().filter(func(q: Dictionary) -> bool: return int(q.get("id", 0)) != id)
	Profile.save()


## Back to one of them; what you have now is kept as one, too
static func go_back(id: int) -> bool:
	for q: Dictionary in points():
		if int(q.get("id", 0)) == id:
			var to: Dictionary = (q["life"] as Dictionary).duplicate(true)
			keep(["Before you went back", "Przed powrotem do zapisu"], true)
			Profile.data["life"] = to
			Profile.save()
			return true
	return false


## The pictures the save points still have in their albums (snaps.gd: their files stay)
static func pictures() -> Dictionary:
	var out := {}
	for q: Dictionary in points():
		var p: Variant = q["life"].get("photos")
		if p is Dictionary and p.get("album") is Array:
			for o: Variant in p["album"]:
				if o is Dictionary:
					out[int(o.get("id", 0))] = true
	return out


## The date a save stands at, without loading it
static func date_of(life: Dictionary) -> Array:
	var was: Array = Year.base
	var day := maxi(1, int(life.get("day", 1)))
	var c: Variant = life.get("cal")
	Year.base = [day, clampi(int(c[1]), 1, 9000), clampi(int(c[2]), 0, 60)] if c is Array and c.size() == 3 and int(c[0]) == day else [day, day, 0]
	var out := Year.text(day)
	Year.base = was
	return out


## Another month, for a save that isn't loaded (the first screen); a new game may begin there, too
static func turn(life: Dictionary, month: int) -> Dictionary:
	var out := life.duplicate(true)
	var day := maxi(1, int(life.get("day", 1)))
	var was: Array = Year.base
	var c: Variant = life.get("cal")
	Year.base = [day, clampi(int(c[1]), 1, 9000), 0] if c is Array and c.size() == 3 and int(c[0]) == day else [day, day, 0]
	var to := Year.first_of(month, day)
	Year.base = was
	if not life.is_empty():
		day += 1
	out["day"] = day
	out["cal"] = [day, to, 0]
	out["minute"] = 480.0
	out["today"] = {}
	out["round"] = []
	return out


static func _month_of(life: Dictionary) -> int:
	var c: Variant = life.get("cal")
	var s := int(c[1]) if c is Array and c.size() == 3 else maxi(1, int(life.get("day", 1)))
	return Year.DAYS[posmod(s - 1, Year.DAYS.size())][0]


static func _feasts(n: int) -> String:
	if n == 0:
		return Words.two("free days", "wolne dni")
	return Words.two("%d feast%s" % [n, "" if n == 1 else "s"], "%d %s" % [n, "święto" if n == 1 else ("święta" if n < 5 else "świąt")])


## The page: twelve months, and the save points. to_month(int), to_point(int), save_now() (invalid: there's nothing to save), again() draws the page once more; why: what to say when nothing here may be touched
static func into(v: VBoxContainer, life: Dictionary, to_month: Callable, to_point: Callable, save_now: Callable, again: Callable, locked: Array = []) -> void:
	if not locked.is_empty():
		v.add_child(UI.text(Words.pick(locked), 22, UI.RED, 1080))
	v.add_child(UI.text(Words.two("Start at any month. Everything you have comes along: your flat, friends and stars.", "Zacznij od dowolnego miesiąca. Wszystko zostaje z tobą: mieszkanie, przyjaciele i gwiazdki."), 22, UI.INK, 1080))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	var here := _month_of(life) if not life.is_empty() else 0
	for m in range(1, 13):
		var b := UI.button("%s\n%s" % [Words.pick(Year.IN[m]).capitalize(), _feasts(Year.feasts_in(m).size())], to_month.bind(m), UI.GOLD if m == here else UI.SKY, 20, 74)
		b.name = "Month%d" % m
		b.custom_minimum_size.x = 176
		b.disabled = not locked.is_empty()
		g.add_child(b)
	var h := UI.row(14)
	v.add_child(h)
	h.add_child(UI.stretch(UI.text(Words.two("Save points", "Zapisy gry"), 28)))
	if save_now.is_valid():
		var b := UI.button(Words.two("Save this moment", "Zapisz tę chwilę"), save_now, UI.GREEN, 22, 52)
		b.name = "Save"
		h.add_child(b)
	var l := points()
	if l.is_empty():
		v.add_child(UI.text(Words.two("None yet. One is made by itself at the beginning of every month.", "Jeszcze żadnego. Na początku każdego miesiąca zapis zrobi się sam."), 21, Color(UI.INK, 0.7), 1080))
		return
	var q := ScrollContainer.new()
	q.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	q.name = "Scroll"
	q.custom_minimum_size.y = minf(270.0, l.size() * 66.0)
	v.add_child(q)
	var c := UI.column(6)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.add_child(c)
	for p: Dictionary in l:
		var o: Dictionary = p["life"]
		var r := UI.row(12)
		r.custom_minimum_size.y = 60
		c.add_child(r)
		var t := UI.column(0)
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(UI.stretch(t))
		t.add_child(UI.text(("" if _auto(p) else "★ ") + Words.pick(date_of(o)), 23, UI.GREEN if not _auto(p) else UI.INK))
		var foods: int = (o.get("home", []) as Array).size() if o.get("home") is Array else 0
		t.add_child(UI.text("%s.  %s" % [Words.pick([str(p["why"][0]).left(80), str(p["why"][1]).left(80)]), Words.two("Foods: %d of %d. Kept on %s" % [foods, Foods.LIST.size(), str(p.get("when", "")).left(16)], "Pyszności: %d z %d. Zapisano: %s" % [foods, Foods.LIST.size(), str(p.get("when", "")).left(16)])], 16, Color(UI.INK, 0.65)))
		var b := UI.button(Words.two("Go back to it", "Wróć do tego"), to_point.bind(int(p.get("id", 0))), UI.SKY, 19, 46)
		b.name = "Point%d" % int(p.get("id", 0))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.disabled = not locked.is_empty()
		r.add_child(b)
		var x := UI.button("×", func() -> void:
			forget(int(p.get("id", 0)))
			again.call(), UI.RED, 22, 46)
		x.name = "Forget%d" % int(p.get("id", 0))
		x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(x)


## What's in a month, before you turn to it
static func about(month: int) -> Array:
	var F := preload("res://scripts/data/feasts.gd")
	var l := Year.feasts_in(month)
	if l.is_empty():
		return ["No feasts in %s: time for friends, games and your shelves." % Year.IN[month][0], "%s: bez świąt, za to z czasem na przyjaciół, gry i półki." % (Year.IN[month][1] as String).capitalize()]
	var name := func(i: int) -> String: return ", ".join(l.map(func(k: String) -> String: return (F.LIST[k]["name"][i] as String).trim_suffix("!")))
	return ["%s: %s." % [Year.IN[month][0], name.call(0)], "%s: %s." % [(Year.IN[month][1] as String).capitalize(), name.call(1)]]
