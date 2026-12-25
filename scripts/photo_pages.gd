extends RefCounted
## Your album (P) and Pan Edek's counter, on the screen (snaps.gd does the rest). `hud` puts them up.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")


static func _tile(hud: CanvasLayer, q: Dictionary, chosen: bool, f: Callable, below: String, col: Color) -> Button:
	var s: Node = hud.town.snaps
	var b := UI.button("", f, UI.GOLD if chosen else UI.SOFT, 18, 174)
	b.name = "Photo%d" % q["id"]
	b.custom_minimum_size.x = 172
	var c := UI.column(0)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var p := UI.picture(s.texture(q["id"]), 100)
	p.custom_minimum_size = Vector2(150, 100)
	c.add_child(p)
	for t: Array in [["★".repeat(q["stars"]) + "☆".repeat(3 - q["stars"]) if q["key"] != "" else "–", 18, Color("c08808")], [below, 17, col]]:
		var l := UI.text(t[0], t[1], t[2], 150)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.clip_text = true
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	return b


static func _grid(v: VBoxContainer, n: int) -> GridContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1090, 182.0 * clampi(ceili(n / 6.0), 1, 2) - 6.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	sc.add_child(g)
	return g


static func album(hud: CanvasLayer, about := 0) -> void:
	var s: Node = hud.town.snaps
	hud._clear()
	var v: VBoxContainer = hud._sheet(Words.two("Your photo album: %d of %d" % [s.album.size(), s.MOST], "Album ze zdjęciami: %d z %d" % [s.album.size(), s.MOST]), 1160)
	if not hud.town.life.told.has("camera"):
		v.add_child(UI.text(Words.two("You haven't got a camera yet. Pan Edek in the photo shop on the Rynek sells them.", "Nie masz jeszcze aparatu. Sprzedaje je pan Edek z zakładu fotograficznego przy Rynku."), 26, UI.INK, 1050))
		return
	if s.album.is_empty():
		v.add_child(UI.text(Words.two("It's empty. Press C to lift the camera to your eye, and look for something beautiful!", "Na razie pusty. Naciśnij C, podnieś aparat do oka i poszukaj czegoś pięknego!"), 26, UI.INK, 1050))
		return
	var g := _grid(v, s.album.size())
	var l: Array = s.album.duplicate()
	l.reverse()
	for q: Dictionary in l:
		var id: int = q["id"]
		g.add_child(_tile(hud, q, id == about, func() -> void: album(hud, id), ("♥ " if q["hung"] else "") + s.title(q), UI.INK))
	var q: Dictionary = s.of(about)
	var h := UI.row(18)
	h.custom_minimum_size.y = 210
	v.add_child(h)
	if q.is_empty():
		h.add_child(UI.text(Words.two("Click a picture to look at it, to hang it up at home, or to throw it away.", "Kliknij zdjęcie, żeby je obejrzeć, powiesić w domu albo wyrzucić."), 23, Color(UI.INK, 0.8), 1050))
		return
	var p := UI.picture(s.texture(about), 200)
	p.custom_minimum_size = Vector2(280, 210)
	h.add_child(p)
	var c := UI.column(8)
	h.add_child(UI.stretch(c))
	c.add_child(UI.text(s.title(q), 30))
	c.add_child(UI.text(Words.two("Day %d" % q["day"], "Dzień %d" % q["day"]) + (Words.two(", in golden light", ", w złotym świetle") if q["gold"] else "") + (Words.two(". Pan Edek has a print of it.", ". Odbitkę ma pan Edek.") if q["sold"] else ""), 20, Color(UI.INK, 0.7)))
	var r := UI.row(12)
	c.add_child(r)
	var full: bool = not q["hung"] and s.album.filter(func(o: Dictionary) -> bool: return o["hung"]).size() >= s.FRAMES
	var a := UI.button(Words.two("Take it down", "Zdejmij ze ściany") if q["hung"] else (Words.two("All four frames are full", "Wszystkie cztery ramki są zajęte") if full else Words.two("Hang it up at home", "Powieś w domu")), func() -> void:
		s.hang(about)
		album(hud, about), UI.GREEN, 23, 62)
	a.name = "Hang"
	a.disabled = full
	r.add_child(a)
	var b := UI.button(Words.two("Throw it away", "Wyrzuć"), func() -> void:
		s.throw_away(about)
		album(hud), UI.RED, 23, 62)
	b.name = "Bin"
	r.add_child(b)


static func shop(hud: CanvasLayer) -> void:
	var s: Node = hud.town.snaps
	var life: Node = hud.town.life
	s.new_day()
	hud._clear()
	var v: VBoxContainer = hud._sheet(Words.two("The photo shop", "Zakład fotograficzny"), 1160)
	var left: int = s.A_DAY - s.bought
	var says := Words.two("Show me what you've got! I'll take %d more today." % left, "Pokaż, co masz! Dziś kupię jeszcze: %d." % left)
	if left <= 0:
		says = Words.two("That's five for today. Come again tomorrow!", "Pięć na dziś wystarczy. Zapraszam jutro!")
	v.add_child(UI.text(Words.two("Pan Edek: \"%s\"" % says, "Pan Edek: „%s”" % says), 23, UI.SKY, 1080))
	var w := UI.row(12)
	v.add_child(w)
	w.add_child(UI.text(Words.two("Wanted today (+3 zł):", "Dziś szukam (+3 zł):"), 22))
	for k: String in s.wanted():
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UI.style(UI.GOLD, 12, 8.0))
		p.add_child(UI.text(("✓ " if s.sold.has(k) else "") + Words.pick(s.name_of(k)), 21))
		w.add_child(p)
	var l: Array = s.album.filter(func(q: Dictionary) -> bool: return s.worth(q) > 0)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return s.worth(a) > s.worth(b))
	if l.is_empty():
		v.add_child(UI.text(Words.two("You've nothing to sell yet. Go up close to an animal, quietly, or find a famous place. In the evening, when the light turns gold, pictures are worth more!", "Nie masz jeszcze nic na sprzedaż. Podejdź po cichu do zwierzęcia albo znajdź znane miejsce. Wieczorem, gdy światło robi się złote, zdjęcia są warte więcej!"), 25, UI.INK, 1080))
	else:
		var g := _grid(v, l.size())
		for q: Dictionary in l:
			var id: int = q["id"]
			var b := _tile(hud, q, false, func() -> void:
				var got: int = s.sell(id)
				if got > 0:
					Sfx.read(Words.two("Sold for %d złoty!" % got, "Sprzedane! %d %s." % [got, hud.zlote(got)]))
				if hud.page == "photos":
					shop(hud), "%s  %d zł" % [s.title(q), s.worth(q)], UI.GREEN)
			b.disabled = left <= 0
			g.add_child(b)
	v.add_child(UI.text(Words.two("You've got %d zł. A sold picture stays in your album, too." % life.money, "Masz %d zł. Sprzedane zdjęcie zostaje też w twoim albumie." % life.money), 20, Color(UI.INK, 0.7)))
