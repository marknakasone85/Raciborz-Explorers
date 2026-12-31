extends CanvasLayer
## Everything on the screen. Always there: the day and the clock, your money, the small map, how many foods your flat has, what F does here, where you're being shown the way to.
## Pages (open("..."), and the game waits while you read): menu, map, now ("What now?"), bag, shop, settings; card() for a letter or something to know; say() for what somebody says.

const Words := preload("res://scripts/data/words.gd")
const Memories := preload("res://scripts/memories.gd")
const Foods := preload("res://scripts/data/foods.gd")
const Places := preload("res://scripts/data/places.gd")
const Keys := preload("res://scripts/keys.gd")
const UI := preload("res://scripts/ui.gd")
const Larder := preload("res://scripts/larder.gd")
const How := preload("res://scripts/data/how.gd")
const Photos := preload("res://scripts/photo_pages.gd")
const DAYS := [["Monday", "poniedziałek"], ["Tuesday", "wtorek"], ["Wednesday", "środa"], ["Thursday", "czwartek"], ["Friday", "piątek"], ["Saturday", "sobota"], ["Sunday", "niedziela"]]

var town: Node3D
var pics: Node
var _root := Control.new()
var _over := Control.new()          # the small things: hidden while a page is open
var _day := Label.new()
var _clock := Label.new()
var _where := Label.new()
var _money := Label.new()
var _goal := Label.new()
var _bar := Control.new()
var _aim := Control.new()            # where to: the arrow at the top
var _prompt := Control.new()
var _prompt_text := ""
var _prompt_too := ""             # the second line: what E does
var _tell := PanelContainer.new()
var _tell_text := Label.new()
var _tell_t := 0.0
var _bagline := HBoxContainer.new()
var _keys := Control.new()
var _shade := ColorRect.new()
var _page: Control
var page := ""                      # which one's open, or ""
var _then: Callable                  # after it's closed
var _next := 0.0
var _speech: PanelContainer
var _speech_t := 0.0
var speaker := ""                 # who's saying something right now (their mouth moves: life.gd)
var _coins := 0                      # in the shop: what you've counted out
var _want := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pics = town.hud_pics()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(_root)
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_over)
	var left := UI.column(2)
	left.position = Vector2(28, 20)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(left)
	for q: Array in [[_clock, 44], [_day, 22], [_where, 20]]:
		UI.shine(q[0], 9)
		q[0].add_theme_font_size_override("font_size", q[1])
		left.add_child(q[0])
	UI.shine(_money, 9)
	_money.add_theme_font_size_override("font_size", 36)
	_money.add_theme_color_override("font_color", UI.GOLD)
	_money.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_money.offset_left = -400
	_money.offset_right = -30
	_money.offset_top = 18
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_over.add_child(_money)
	var map: Control = preload("res://scripts/minimap.gd").new()
	map.town = town
	_over.add_child(map)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)          # how full the flat is
	_bar.offset_left = -210
	_bar.offset_right = 210
	_bar.offset_top = 20
	_bar.offset_bottom = 74
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_draw_bar)
	_over.add_child(_bar)
	_aim.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_aim.offset_top = 86
	_aim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aim.draw.connect(_draw_aim)
	_over.add_child(_aim)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.draw.connect(_draw_prompt)
	_over.add_child(_prompt)
	_tell.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 18, 16.0, UI.GOLD, 4))
	_tell.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_tell.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tell.offset_top = 182
	_tell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tell_text.add_theme_font_size_override("font_size", 25)
	_tell_text.add_theme_color_override("font_color", UI.INK)
	_tell_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tell_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tell_text.custom_minimum_size = Vector2(560, 0)
	_tell.add_child(_tell_text)
	_tell.visible = false
	_over.add_child(_tell)
	_bagline.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_bagline.offset_left = 24
	_bagline.offset_top = -92
	_bagline.offset_bottom = -20
	_bagline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(_bagline)
	_keys.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.draw.connect(_draw_keys)
	_over.add_child(_keys)
	Settings.lowered.connect(func() -> void: tell("I've made the picture a little simpler, so that everything runs smoothly.", "Obraz jest teraz trochę prostszy, żeby wszystko działało płynnie."))
	_shade.color = Color(0.05, 0.08, 0.18, 0.62)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.visible = false
	_root.add_child(_shade)


func refresh() -> void:
	var l: Node = town.life
	_money.text = "%d zł" % l.money
	for c in _bagline.get_children():
		c.queue_free()
	for f: String in l.bag + l.round_.map(func(_w: String) -> String: return "ryebread"):
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UI.style(Color(UI.PAPER, 0.88), 14, 4.0))
		p.add_child(UI.picture(pics.of(f), 60))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bagline.add_child(p)
	_bar.queue_redraw()
	if town.flat:
		town.flat.fill(l.home)


## Through the camera (finder.gd): everything else goes away meanwhile. null: it's back
func finder(c: Control) -> void:
	_over.visible = c == null or page == "shop"
	if c:
		_root.add_child(c)
		_root.move_child(c, 1)


func paused() -> bool:
	return page != ""


# ------------------------------------------------------------------ always on the screen
func _process(dt: float) -> void:
	_tell_t -= dt
	_tell.visible = _tell_t > 0.0
	_tell.modulate.a = clampf(_tell_t * 2.0, 0.0, 1.0)
	speaker = speaker if _speech else ""
	if _speech:
		_speech_t -= dt
		var far: bool = town.life.near_person() == ""
		if _speech_t <= 0.0 or (far and _speech_t < 6.0):
			_speech.queue_free()
			_speech = null
	_next -= dt
	if _next > 0.0:
		return
	_next = 0.1
	var l: Node = town.life
	_clock.text = l.clock()
	_day.text = Words.pick(l.Year.text(l.day))
	var p: Vector3 = town.walker.global_position
	var room: String = town.rooms.inside(p + Vector3.UP * 0.5) if town.rooms else ""
	var nm: String = Words.two("Your flat", "Twoje mieszkanie") if room == "shop_home" else (Words.of(town.rooms.name_of(room)) if room != "" else ("Rynek" if town.map == "centre" and Vector2(p.x, p.z).length() < 48.0 else town.street_at(p.x, p.z)))
	_where.text = nm
	var h: Array = l.offer()
	var say := Words.two(h[1], h[2]) if not h.is_empty() else ""
	if not h.is_empty() and h[0] == "bike:off":                 # (not in your way for the whole ride: it's among the keys)
		say = ""
	if town.walker.boxed > 1.0:
		say = Words.two("Get out of here", "Wyjdź stąd")
	var h2: Array = l.other()
	var too := Words.two(h2[1], h2[2]) if not h2.is_empty() and h2 != h and town.walker.boxed <= 1.0 else ""
	if say != _prompt_text or too != _prompt_too:
		_prompt_text = say
		_prompt_too = too
		_prompt.queue_redraw()
	_aim.queue_redraw()
	_keys.queue_redraw()


func _font() -> Font:
	return _root.get_theme_default_font()


func _draw_bar() -> void:
	var n: int = town.life.home.size()
	var all: int = Foods.LIST.size()
	var lv := Foods.home(n)
	var r := Rect2(0, 0, 420, 52)
	_bar.draw_style_box(UI.style(Color(UI.PAPER, 0.92), 20, 0.0), r)
	var name_ := Words.two(Foods.HOMES[lv][1], Foods.HOMES[lv][2])
	_bar.draw_string(_font(), Vector2(20, 24), name_, HORIZONTAL_ALIGNMENT_LEFT, 270, 20, UI.INK)
	_bar.draw_string(_font(), Vector2(290, 24), "%d / %d" % [n, all], HORIZONTAL_ALIGNMENT_RIGHT, 110, 20, UI.RED)
	_bar.draw_style_box(UI.style(UI.SOFT, 6, 0.0), Rect2(20, 32, 380, 12))
	if n > 0:
		_bar.draw_style_box(UI.style(UI.RED, 6, 0.0), Rect2(20, 32, maxf(12.0, 380.0 * n / all), 12))
	for q: Array in Foods.HOMES.slice(1, 4):                            # where the next ones begin
		_bar.draw_circle(Vector2(20 + 380.0 * float(q[0]) / all, 38), 7.0, UI.GOLD if n >= int(q[0]) else Color.WHITE)
		_bar.draw_arc(Vector2(20 + 380.0 * float(q[0]) / all, 38), 7.0, 0, TAU, 20, UI.INK, 1.5, true)


func _draw_aim() -> void:
	var g: Array = town.life.guide
	var doing_: String = (town.dam.status() if town.dam.task > 0 else (town.bison.status() if town.bison.task > 0 else (town.ranch.status() if town.ranch.task > 0 else town.forest.status()))) if town.forest else (town.castle.status() if town.castle else "" if town.lido == null else town.lido.status() if town.lido.task > 0 else (town.playground.status() if town.playground.task > 0 else town.critters.status()))          # what's being done: "fed: 3 of 5", the maze's clock
	if doing_ == "" and town.feasts:
		doing_ = town.feasts.status()
	if doing_ == "" and town.errands:
		doing_ = town.errands.status()
	if doing_ == "" and town.party:                          # (last: it's there all day, and it hid St Nicholas's riddles)
		doing_ = town.party.status()
	if doing_ != "":
		var y := 0.0 if g.is_empty() else 54.0
		var w2 := _font().get_string_size(doing_, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 40.0
		_aim.draw_style_box(UI.style(Color(UI.PAPER, 0.94), 18, 0.0, UI.GREEN, 3), Rect2(-w2 * 0.5, y, w2, 46))
		_aim.draw_string(_font(), Vector2(-w2 * 0.5 + 20, y + 32), doing_, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UI.INK)
	if g.is_empty():
		return
	var w: Node3D = town.walker
	var d: Vector3 = g[1] - w.global_position
	if town.life.trail.size() > 2:                          # (towards the trail a little way ahead, not through the houses)
		var at: Array = town.life._along(w.global_position)
		var ahead := 14.0
		var from: Vector3 = at[2]
		for i in range(int(at[0]) + 1, town.life.trail.size()):
			var q: Vector3 = town.life.trail[i]
			var l := Vector2(q.x - from.x, q.z - from.z).length()
			if l >= ahead:
				d = from.lerp(q, ahead / l) - w.global_position
				break
			ahead -= l
			from = q
			d = q - w.global_position
	var a: float = atan2(-d.x, -d.z) - w.cam.global_rotation.y
	var s := "%s   %d m" % [Words.pick(g[0]), int(town.life.left_to_go())]
	var wide := _font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 74.0
	_aim.draw_style_box(UI.style(Color(UI.INK, 0.86), 18, 0.0), Rect2(-wide * 0.5, 0, wide, 46))
	var o := Vector2(-wide * 0.5 + 28, 23)
	var f := Vector2(-sin(a), -cos(a))
	var r := f.orthogonal()
	_aim.draw_colored_polygon(PackedVector2Array([o + f * 16.0, o - f * 11.0 + r * 12.0, o - f * 5.0, o - f * 11.0 - r * 12.0]), UI.GOLD)
	_aim.draw_string(_font(), Vector2(-wide * 0.5 + 54, 31), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	if town.life.job != "":                                  # how warm the bread still is
		var k: float = town.life.warm / town.life.warm_all
		_aim.draw_style_box(UI.style(Color(UI.INK, 0.86), 9, 0.0), Rect2(-110, 52, 220, 20))
		if k > 0.0:
			_aim.draw_style_box(UI.style(Color("e2453c").lerp(UI.SKY, 1.0 - k), 7, 0.0), Rect2(-107, 55, maxf(14.0, 214.0 * k), 14))
		_aim.draw_string(_font(), Vector2(-110, 67), Words.two("warm bread", "ciepły chleb") if k > 0.0 else Words.two("the bread's cold now, but still good", "chleb już zimny, ale dobry"), HORIZONTAL_ALIGNMENT_CENTER, 220, 13, Color.WHITE)


func _draw_prompt() -> void:
	if _prompt_text == "":
		return
	var kw := Keys.wide(_font(), ["F"], 40.0)
	var w := kw + 16.0 + _font().get_string_size(_prompt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
	_prompt.draw_style_box(UI.style(Color(UI.PAPER, 0.95), 20, 0.0, UI.RED, 4), Rect2(-w * 0.5 - 20, 116, w + 40, 64))
	Keys.paint(_prompt, _font(), Vector2(-w * 0.5, 128), ["F"], 40.0)
	_prompt.draw_string(_font(), Vector2(-w * 0.5 + kw + 16, 158), _prompt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, UI.INK)
	if _prompt_too != "":
		var kw2 := Keys.wide(_font(), ["E"], 34.0)
		var w2 := kw2 + 14.0 + _font().get_string_size(_prompt_too, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		_prompt.draw_style_box(UI.style(Color(UI.PAPER, 0.90), 18, 0.0, Color(UI.INK, 0.35), 3), Rect2(-w2 * 0.5 - 18, 190, w2 + 36, 54))
		Keys.paint(_prompt, _font(), Vector2(-w2 * 0.5, 200), ["E"], 34.0)
		_prompt.draw_string(_font(), Vector2(-w2 * 0.5 + kw2 + 14, 226), _prompt_too, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UI.INK)


func rows() -> Array:
	var t := Words.lang() == "pl"
	if town.walker.ride == "bike":
		return [[["N"], "Co teraz?" if t else "What now?", true], [["W"], "Pedałuj" if t else "Pedal", false], [["Shift"], "Szybciej" if t else "Faster", false], [["S"], "Hamuj" if t else "Brake", false], [["A", "D"], "Skręcaj" if t else "Turn", false],
			[["Space"], "Dzwonek" if t else "Ring the bell", false], [["E"], "Zsiądź" if t else "Get off", false], [["M"], "Mapa" if t else "Map", false], [["Esc"], "Menu", false]]
	if town.walker.ride == "maluch":
		return [[["N"], "Co teraz?" if t else "What now?", true], [["W"], "Jedź" if t else "Drive", false], [["A", "D"], "Skręcaj" if t else "Steer", false], [["S"], "Hamuj i cofaj" if t else "Brake, back up", false],
			[["Shift"], "Szybciej" if t else "Faster", false], [["Space"], "Klakson" if t else "Honk", false], [["F"], "Wysiądź" if t else "Get out", false], [["M"], "Mapa" if t else "Map", false], [["Esc"], "Menu", false]]
	var out: Array = [[["N"], "Co teraz?" if t else "What now?", true], [["M"], "Mapa" if t else "Map", false], [["B"], "Koszyk" if t else "Basket", false], [["K"], "Atlas zwierząt" if t else "Animal book", false], [["J"], "Klaser" if t else "Stamp book", false], [["C"], "Aparat" if t else "Camera", false], [["P"], "Album" if t else "Photos", false], [["W", "A", "S", "D"], "Chodzenie" if t else "Walk", false],
		[["Shift"], "Bieganie" if t else "Run", false], [["Space"], "Skok" if t else "Jump", false], [["H"], "Schowaj klawisze" if t else "Hide the keys", false], [["Esc"], "Menu", false]]
	if Net.is_online():
		out.insert(out.size() - 2, [["G"], "Pomachaj" if t else "Wave", false])
	return out


func _draw_keys() -> void:
	var all := rows()
	if not bool(Profile.data["keys"]):
		all = [all[0]]
	var y := -24.0
	for i in range(all.size() - 1, -1, -1):
		var q: Array = all[i]
		var big: bool = q[2]
		var h := 34.0 if big else 23.0
		var fs := 26 if big else 16
		y -= h + (14.0 if big else 6.0)
		var kw := Keys.wide(_font(), q[0], h)
		var tw := _font().get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x := -28.0 - kw
		if big:
			_keys.draw_style_box(UI.style(UI.GOLD, 18, 0.0, UI.INK, 3), Rect2(x - tw - 30, y - 9, kw + tw + 44, h + 18))
			_keys.draw_string(_font(), Vector2(x - tw - 14, y + h * 0.5 + fs * 0.35), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INK)
		else:
			_keys.draw_string_outline(_font(), Vector2(x - tw - 10, y + h * 0.5 + fs * 0.35), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, UI.INK)
			_keys.draw_string(_font(), Vector2(x - tw - 10, y + h * 0.5 + fs * 0.35), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		Keys.paint(_keys, _font(), Vector2(x, y), q[0], h)


func toggle_help() -> void:
	Profile.data["keys"] = not bool(Profile.data["keys"])
	Profile.save()


## A line at the top for a few seconds, read out loud
func tell(en: String, pl: String) -> void:
	_tell_text.text = Words.two(en, pl)
	_tell.size = Vector2.ZERO
	_tell_t = 4.0 + _tell_text.text.length() * 0.055
	Sfx.read(_tell_text.text)


## What somebody says to you: their name, the words, and what you got for it
func say(who: String, lines: Array, pay := 0) -> void:
	if _speech:
		_speech.queue_free()
	_speech = PanelContainer.new()
	_speech.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 22, 20.0, UI.SKY, 5))
	_speech.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_speech.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_speech.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_speech.offset_bottom = -110
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(_speech)
	var v := UI.column(4)
	_speech.add_child(v)
	v.add_child(UI.text(who, 24, UI.SKY))
	v.add_child(UI.text(Words.pick(lines), 27, UI.INK, 720))
	v.add_child(UI.text(Words.other(lines), 17, Color(UI.INK, 0.55), 720))
	if pay > 0:
		v.add_child(UI.text("+ %d zł" % pay, 30, UI.GREEN))
	speaker = who
	_speech_t = 5.0 + Words.pick(lines).length() * 0.07
	Sfx.read(Words.pick(lines))


# ------------------------------------------------------------------ pages
func open(what: String, arg := "") -> void:
	town.snaps.lower()
	if page != "" and page == what:
		close()
		return
	_clear()
	page = what
	_shade.visible = true
	_over.visible = what in ["shop", "gearshop", "chest", "wear", "clothshop", "decor", "decorshop", "swap", "seeds"]
	if not Settings.has_arg("test") or Settings.has_arg("mouse"):          # (a test never takes the real mouse)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = not Net.is_online()
	match what:
		"menu": _menu()
		"map": _map()
		"now": _now()
		"bag": _bag()
		"shop": _shop(arg)
		"settings": _settings()
		"friends": _friends()
		"book": _book()
		"bus": _bus()
		"album": Photos.album(self)
		"photos": Photos.shop(self)
		"chest": town.gear.chest(self)
		"gearshop": town.gear.shop(self, arg)
		"wear": town.wardrobe.page(self)
		"clothshop": town.wardrobe.shop(self)
		"decor": town.decor.page(self)
		"decorshop": town.makers.shop(self, arg)
		"swap": town.makers.swaps(self)
		"history": town.stars.page(self)
		"larder": Larder.page(self)
		"calendar": _calendar()
		"full": Larder.the_end(self)
		"seeds": town.garden.seeds(self)
		"fishbook": town.fishing.page(self)


func close() -> void:
	_clear()
	page = ""
	_shade.visible = false
	_over.visible = true
	get_tree().paused = false
	if not Settings.has_arg("test"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	town.walker.velocity = Vector3.ZERO
	if _then.is_valid():
		var f := _then
		_then = Callable()
		f.call()
	if page == "" and not _cards.is_empty():
		card.callv(_cards.pop_front())


func _clear() -> void:
	if _page:
		_page.queue_free()
	_page = null


func _input(e: InputEvent) -> void:
	if page != "" and e is InputEventKey and e.pressed and e.physical_keycode in [KEY_UP, KEY_DOWN] and is_instance_valid(_page):          # a long page: the arrows, too
		var q: Node = _page.find_child("Scroll", true, false)
		if q:
			(q as ScrollContainer).scroll_vertical += 70 if e.physical_keycode == KEY_DOWN else -70
			get_viewport().set_input_as_handled()
			return
	if page == "" or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k: int = e.physical_keycode
	if page == "how" and k in [KEY_SPACE, KEY_F, KEY_ENTER]:
		get_viewport().set_input_as_handled()
		start_it()
		return
	if k in [KEY_ESCAPE, KEY_TAB] or (k == KEY_M and page == "map") or (k == KEY_N and page == "now") or (k == KEY_B and page == "bag") or (k == KEY_K and page == "book") or (k == KEY_J and page == "history") or (k == KEY_P and page == "album") or (k in [KEY_F, KEY_SPACE, KEY_ENTER] and page in ["card", "bag", "shop", "full"]):
		get_viewport().set_input_as_handled()
		close()
	elif page == "now" and k >= KEY_1 and k <= KEY_3:
		get_viewport().set_input_as_handled()
		_follow(k - KEY_1)


## A sheet of paper in the middle, with a title and a cross to close it: what goes on it
func _sheet(title: String, wide: float, shut := true) -> VBoxContainer:
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(c)
	_page = c
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 28, 30.0, UI.GOLD, 6))
	p.custom_minimum_size.x = wide
	c.add_child(p)
	var v := UI.column(16)
	p.add_child(v)
	var h := UI.row()
	v.add_child(h)
	h.add_child(UI.stretch(UI.text(title, 40)))
	if shut:
		var b := UI.button("×", close, UI.RED, 32, 54)
		b.name = "Close"
		h.add_child(b)
	return v


## Something to read: a letter, a job, a page of a book
var _cards: Array = []                 # those that came while another was up: one after the other
func card(title: Array, text: Array, food := "", then := Callable()) -> void:
	if page == "card":
		_cards.append([title, text, food, then])
		return
	open("card")
	_then = then
	var v := _sheet(Words.pick(title), 860, false)
	var h := UI.row(24)
	v.add_child(h)
	if food != "" and pics.of(food):
		h.add_child(UI.picture(pics.of(food), 190))
	h.add_child(UI.stretch(UI.text(Words.pick(text), 28, UI.INK, 560)))
	v.add_child(UI.text(Words.other(text), 17, Color(UI.INK, 0.55), 780))
	var b := UI.button(Words.two("All right!", "Dobrze!"), close, UI.GREEN, 30, 70)
	b.name = "Close"
	v.add_child(b)
	Sfx.read(Words.pick(text))


# ---- what now?
var _ideas: Array = []
func _now() -> void:
	_ideas = town.life.ideas()
	var v := _sheet(Words.two("What now?", "Co teraz?"), 960)
	var how_far: Array = preload("res://scripts/year_end.gd").how_far(town.life)
	if not how_far.is_empty() and town.life.told.has("letter"):
		v.add_child(UI.text(Words.pick(how_far), 20, UI.GREEN))
	for i in _ideas.size():
		var q: Array = _ideas[i]
		var b := UI.button("", _follow.bind(i), UI.SOFT, 24, 128)
		b.name = "Idea%d" % (i + 1)
		var h := UI.row(18)
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(h)
		var num := UI.text(str(i + 1), 40, UI.RED)
		num.custom_minimum_size.x = 40
		h.add_child(num)
		if q[3] != "" and pics.of(q[3]):
			h.add_child(UI.picture(pics.of(q[3]), 92))
		var t := UI.column(2)
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(UI.stretch(t))
		t.add_child(UI.text(Words.pick(q[0]), 28))
		t.add_child(UI.text(Words.pick(q[1]), 20, Color(UI.INK, 0.75), 620))
		if q[2] != null:
			var far := Vector2(q[2].x - town.walker.global_position.x, q[2].z - town.walker.global_position.z).length()
			h.add_child(UI.text("%d m" % int(far), 24, UI.SKY))
		v.add_child(b)
	if town.map == "centre" and town.life.told.has("letter"):
		var m := UI.button(Words.two("What's still missing on my shelves?", "Czego jeszcze brakuje na półkach?"), func() -> void:
			_clear()
			page = ""
			open("larder"), UI.SKY, 22, 52)
		m.name = "Larder"
		v.add_child(m)
	v.add_child(UI.text(Words.two("Click one, or press 1, 2 or 3. The golden light shows you the way.", "Kliknij albo naciśnij 1, 2 lub 3. Złote światło pokaże ci drogę."), 20, Color(UI.INK, 0.7)))
	Sfx.read(Words.two("What now?", "Co teraz?") + " " + ". ".join(_ideas.map(func(q: Array) -> String: return Words.pick(q[0]))))


func _follow(i: int) -> void:
	if i >= _ideas.size():
		return
	var q: Array = _ideas[i]
	close()
	if q[2] != null:
		town.life.lead([q[0], q[2]])
	elif town.feasts and town.feasts.step().get("do", "") == "riddle":
		town.feasts._read_riddle()


# ---- the basket
func _bag() -> void:
	var l: Node = town.life
	var v := _sheet(Words.two("Your basket", "Twój koszyk"), 820)
	v.add_child(UI.text(Words.two("%d of %d places taken" % [l.bag.size(), l.room()], "Zajęte miejsca w koszyku: %d z %d" % [l.bag.size(), l.room()]), 20, Color(UI.INK, 0.65)))
	if l.bag.is_empty() and l.job == "":
		v.add_child(UI.text(Words.two("It's empty. There are good things to eat in the shops on the Rynek!", "Jest pusty. W sklepach przy Rynku jest mnóstwo pyszności!"), 26, UI.INK, 740))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	v.add_child(g)
	for f: String in l.bag:
		g.add_child(_food_tile(f))
	if l.job != "":
		var names: String = ", ".join(l.round_.map(func(w: String) -> String: return l.People.LIST[w]["name"]))
		v.add_child(UI.text(Words.two("And bread for: %s." % names, "I chleb dla %s." % ", ".join(l.round_.map(func(w: String) -> String: return l.People.LIST[w]["pl"][0]))), 24, UI.INK, 740))
	town.gear.row(v)
	town.makers.row(v)
	if not l.bag.is_empty():
		v.add_child(UI.text(Words.two("Take it all home, and put it on the shelves.", "Zanieś wszystko do domu i ustaw na półkach."), 22, Color(UI.INK, 0.75), 740))


## Everybody you can play with or work for, and how many stars you have with them
## Something long: a window onto it, no higher than the screen; the wheel or the arrows move it
func _scroll(c: Control) -> ScrollContainer:
	var q := ScrollContainer.new()
	q.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	q.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	q.custom_minimum_size.y = _root.get_viewport_rect().size.y - 260.0
	q.name = "Scroll"
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.add_child(c)
	return q


func _friends() -> void:
	var l: Node = town.life
	var v := _sheet(Words.two("Your friends", "Twoi przyjaciele"), 1240)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 34)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(_scroll(g))
	for who: String in l.People.FRIENDS:
		var h := UI.row(12)
		h.custom_minimum_size.x = 560
		g.add_child(h)
		var n := int(l.stars.get(who, 0))
		var c := UI.column(0)
		h.add_child(UI.stretch(c))
		var q: Dictionary = l.People.LIST.get(who, l.People.OTHERS.get(who, {}))
		c.add_child(UI.text(Words.pick(l.People.name_of(who)), 26))
		c.add_child(UI.text("%s, %s" % [Words.pick(q["does"]), Words.pick(q["where"])], 17, Color(UI.INK, 0.7), 420))
		h.add_child(UI.text("★".repeat(n) + "☆".repeat(3 - n), 36, Color("e0a010")))
		var b := UI.button("?", how_of.bind(who), UI.SKY, 24, 46)          # how it goes
		b.name = "How_" + who
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
	v.add_child(UI.text(Words.two("Warm loaves so far: %d." % l.hot, "Ciepłe bochenki: %d." % l.hot), 20, Color(UI.INK, 0.7), 780))


## The spotter's book (asked: "spotting animals is also really cool"): fifteen animals, each with a line once you've seen it; until then only where to look
func _book(about := "") -> void:
	const Animals := preload("res://scripts/data/animals.gd")
	var l: Node = town.life
	_clear()
	var v := _sheet(Words.two("Your animal book: %d of %d" % [l.seen.size(), Animals.LIST.size()], "Atlas zwierząt: %d z %d" % [l.seen.size(), Animals.LIST.size()]), 1420)
	var g := GridContainer.new()
	g.columns = 11
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for k: String in Animals.LIST:
		var has: bool = l.seen.has(k)
		var b := UI.button("", func() -> void: _book(k), UI.GOLD if k == about else UI.SOFT, 18, 158)
		b.name = "Animal_" + k
		b.custom_minimum_size.x = 118
		var c := UI.column(0)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
		var pic := UI.picture(pics.animal(k), 104)
		if not has:
			pic.modulate = Color(0.10, 0.14, 0.26, 0.55)                # (its shadow)
		c.add_child(pic)
		var t := UI.text(Words.pick(Animals.LIST[k]["name"]) if has else "?", 15, UI.INK, 118)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(t)
		g.add_child(b)
	var q: Dictionary = Animals.LIST.get(about, {})
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UI.style(Color.WHITE, 18, 16.0))
	box.custom_minimum_size.y = 118
	v.add_child(box)
	var c2 := UI.column(2)
	box.add_child(c2)
	if q.is_empty():
		c2.add_child(UI.text(Words.two("Look at an animal quietly for a moment, and it's in your book. Some run away from people who run!", "Popatrz chwilę cichutko na zwierzę, a trafi do atlasu. Niektóre uciekają przed kimś, kto biegnie!"), 24, UI.INK, 1080))
	elif l.seen.has(about):
		c2.add_child(UI.text("%s  (%s)" % [Words.pick(q["name"]), Words.other(q["name"])], 26, UI.GREEN))
		c2.add_child(UI.text(Words.pick(q["say"]), 23, UI.INK, 1080))
		Sfx.both(q["name"])
	else:
		c2.add_child(UI.text(Words.two("Where to look: %s." % q["where"][0], "Gdzie szukać: %s." % q["where"][1]), 25, UI.SKY, 1080))


## How a game goes, on one card: the steps with their keys, and what the star's for (asked). The first time only; again: from the friends' page. then: what comes after
var _go_on: Callable
func how(id: String, then := Callable(), again := false) -> void:
	var l: Node = town.life
	if not How.LIST.has(id) or (not again and (l.told.has("how_" + id) or l.told.has("how_all"))):
		if then.is_valid():
			then.call()
		return
	l.told["how_" + id] = true
	l.save()
	_clear()
	page = ""
	open("how")
	_go_on = then
	var q: Dictionary = How.LIST[id]
	var v := _sheet(Words.pick(q["name"]), 920, false)
	var n := 0
	for s: Array in q["steps"]:
		n += 1
		var h := UI.row(16)
		v.add_child(h)
		var num := PanelContainer.new()
		num.add_theme_stylebox_override("panel", UI.style(UI.SKY, 26, 6.0))
		num.custom_minimum_size = Vector2(52, 52)
		num.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var t := UI.text(str(n), 28, Color.WHITE)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.add_child(t)
		h.add_child(num)
		if not (s[0] as Array).is_empty():
			var k := Control.new()
			k.custom_minimum_size = Vector2(Keys.wide(_font(), s[0], 46.0), 50)
			k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			k.draw.connect(func() -> void: Keys.paint(k, k.get_theme_default_font(), Vector2(0, 2), s[0], 46.0))
			h.add_child(k)
		var c := UI.column(0)
		h.add_child(UI.stretch(c))
		c.add_child(UI.text(Words.pick([s[1], s[2]]), 26, UI.INK, 500))
		c.add_child(UI.text(Words.other([s[1], s[2]]), 15, Color(UI.INK, 0.5), 500))
	var g := PanelContainer.new()
	g.add_theme_stylebox_override("panel", UI.style(UI.GOLD, 18, 14.0))
	v.add_child(g)
	g.add_child(UI.text("★  " + Words.pick(q["goal"]), 27, UI.INK, 820))
	var b := UI.button(Words.two("Let's go!", "Zaczynamy!") if then.is_valid() else Words.two("Got it!", "Jasne!"), start_it, UI.GREEN, 30, 72)
	b.name = "Start"
	v.add_child(b)
	Sfx.read(". ".join((q["steps"] as Array).map(func(s: Array) -> String: return Words.pick([s[1], s[2]]))) + " " + Words.pick(q["goal"]), (q["steps"] as Array).map(func(s: Array) -> String: return s[2]) + [q["goal"][1]])


func start_it() -> void:
	var f := _go_on
	_go_on = Callable()
	close()
	if f.is_valid():
		f.call()


## A friend's games, one card after another
func how_of(who: String, i := 0) -> void:
	var ids: Array = How.OF.get(who, [])
	if i < ids.size():
		how(ids[i], how_of.bind(who, i + 1) if i + 1 < ids.size() else Callable(), true)


## At a bus stop: where to?
func _bus() -> void:
	var v := _sheet(Words.two("Where to?", "Dokąd jedziemy?"), 1100)
	v.add_child(UI.text(Words.two("A ticket is %d zł. You've got %d zł." % [town.bus.FARE, town.life.money], "Bilet kosztuje %d zł. Masz %d zł." % [town.bus.FARE, town.life.money]), 23))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for q: Array in town.bus.choices():
		var far: bool = q[0] != town.map
		var b := UI.button(Words.pick(q[1]), func() -> void:
			close()
			town.bus.ride(q), UI.GREEN if far else UI.SKY, 24, 56)
		b.name = "To_" + str(q[1][1]).get_slice(":", 0)
		b.disabled = far and Net.is_online()
		b.custom_minimum_size.x = 520
		g.add_child(b)
	Sfx.read(Words.two("Where to?", "Dokąd jedziemy?"))


## Somebody asks what you'd like to do: buttons, each [English, Polish, what happens]
func ask(title: Array, text: Array, ways: Array) -> void:
	open("ask")
	var v := _sheet(Words.pick(title), 820)
	v.add_child(UI.text(Words.pick(text), 25, UI.INK, 750))
	v.add_child(UI.text(Words.other(text), 16, Color(UI.INK, 0.5), 750))
	for i in ways.size():
		var b := UI.button(Words.two(ways[i][0], ways[i][1]), func() -> void:
			close()
			(ways[i][2] as Callable).call(), UI.SKY, 26, 68)
		b.name = "Way%d" % (i + 1)
		v.add_child(b)
	Sfx.read(Words.pick(text))


func _food_tile(f: String) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.SOFT, 18, 10.0))
	p.mouse_entered.connect(Sfx.both.bind(Foods.LIST[f]["name"]))
	var v := UI.column(2)
	p.add_child(v)
	v.add_child(UI.picture(pics.of(f), 130))
	for q: Array in [[Words.pick(Foods.LIST[f]["name"]), 21, UI.INK], [Words.other(Foods.LIST[f]["name"]), 15, Color(UI.INK, 0.55)]]:
		var t := UI.text(q[0], q[1], q[2])
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
	return p


# ---- a shop: choose something, count out the coins
func _shop(k: String) -> void:
	_want = ""
	_coins = 0
	_draw_shop(k)
	Sfx.read(Words.pick(Foods.SHOPS[k]["say"]))


func _draw_shop(k: String) -> void:
	_clear()
	var l: Node = town.life
	var s: Dictionary = Foods.SHOPS[k]
	var v := _sheet(Words.pick(s["name"]), 1120)
	v.add_child(UI.text("%s: „%s”" % [Words.pick(s["who"]), Words.pick(s["say"])] if Words.lang() == "pl" else "%s: \"%s\"" % [Words.pick(s["who"]), Words.pick(s["say"])], 23, UI.SKY, 1000))
	var g := GridContainer.new()
	g.columns = 5 if Foods.sold(k).size() < 6 else 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for f: String in Foods.sold(k):
		var q: Dictionary = Foods.LIST[f]
		var got: bool = l.has(f)
		var b := UI.button("", _choose.bind(k, f), UI.GOLD if f == _want else UI.SOFT, 20, 222)
		b.name = "Food_" + f
		b.mouse_entered.connect(Sfx.both.bind(q["name"]))          # (point at it, and hear it in both languages)
		b.custom_minimum_size.x = 200
		b.disabled = got
		var c := UI.column(0)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
		c.add_child(UI.picture(pics.of(f), 108))
		for t: Array in [[Words.pick(q["name"]), 21, UI.INK], [Words.other(q["name"]), 14, Color(UI.INK, 0.55)], [Words.two("You've got it", "Już masz") if got else "%d zł" % q["price"], 22, UI.GREEN if got else UI.RED]]:
			var w := UI.text(t[0], t[1], t[2])
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(w)
		g.add_child(b)
	var pay := PanelContainer.new()
	pay.add_theme_stylebox_override("panel", UI.style(Color.WHITE, 20, 16.0))
	v.add_child(pay)
	var h := UI.row(14)
	pay.add_child(h)
	if _want == "":
		var t := UI.text(Words.two("You've got %d zł. What would you like?" % l.money, "Masz %d zł. Co chcesz kupić?" % l.money), 25)
		t.custom_minimum_size.y = 66
		h.add_child(UI.stretch(t))
	else:
		var price := int(Foods.LIST[_want]["price"])
		var t := UI.column(0)
		h.add_child(UI.stretch(t))
		t.add_child(UI.text(Words.two("It costs %d zł. Count it out!" % price, "To kosztuje %d zł. Odlicz pieniądze!" % price), 24))
		t.add_child(UI.text(Words.two("On the counter: %d zł" % _coins, "Na ladzie: %d zł" % _coins), 24, UI.GREEN if _coins >= price else UI.RED))
		if l.money < price:
			h.add_child(UI.text(Words.two("You need %d more. Somebody's sure to have a job for you!" % (price - l.money), "Brakuje ci %d zł. Ktoś na pewno ma dla ciebie pracę!" % (price - l.money)), 21, UI.RED, 420))
		elif l.bag.size() >= l.room():
			h.add_child(UI.text(Words.two("Your basket's full. Take it home first.", "Koszyk jest pełny. Najpierw zanieś zakupy do domu."), 21, UI.RED, 420))
		else:
			for c: int in [1, 2, 5, 10]:
				var b := Coin.new()
				b.worth = c
				b.name = "Coin%d" % c
				b.disabled = _coins + c > l.money
				b.pressed.connect(func() -> void:
					_coins += c
					Sfx.near("coin")
					_draw_shop(k))
				h.add_child(b)
			var again := UI.button("↺", func() -> void:
				_coins = 0
				_draw_shop(k), UI.SKY, 26, 66)
			h.add_child(again)
			var ok := UI.button(Words.two("Pay", "Płacę"), _pay.bind(k), UI.GREEN, 28, 66)
			ok.name = "Pay"
			ok.disabled = _coins < price
			h.add_child(ok)
	var need: Array = town.party.in_shop(k) if town.party else []          # what the recipe wants from here
	if not need.is_empty():
		var h3 := UI.row(12)
		v.add_child(h3)
		h3.add_child(UI.text(Words.two("For your dinner:", "Do obiadu:"), 24))
		for id: String in need:
			var th: Dictionary = town.party.Dinners.THINGS[id]
			var b := UI.button("%s  %d zł" % [Words.pick(th["name"]), th["price"]], func() -> void:
				if town.party.buy(id):
					_draw_shop(k)
				else:
					tell("You need %d zł for that." % th["price"], "To kosztuje %d zł." % th["price"]), UI.GOLD, 24, 60)
			b.name = "Need_" + id
			b.disabled = l.money < int(th["price"])
			h3.add_child(b)
	if k == "milkbar" and town.fishing.fried_today() > 0:
		var fb := UI.button(Words.two("Sell your fried fish: %d zł" % town.fishing.fried_today(), "Sprzedaj smażone ryby: %d zł" % town.fishing.fried_today()), func() -> void:
			var n: int = town.fishing.sell_fried()
			_draw_shop(k)
			tell("Pani Bożenka is delighted: + %d zł!" % n, "Pani Bożenka jest zachwycona: + %d zł!" % n), UI.GREEN, 25, 62)
		fb.name = "Fried"
		v.add_child(fb)
	if k == "deli":
		var cf := UI.button(Words.two("Cat food: 2 zł   (you've got %d)" % int(l.pocket.get("catfood", 0)), "Karma dla kotów: 2 zł   (masz %d)" % int(l.pocket.get("catfood", 0))), func() -> void:
			l.money -= 2
			l.pocket["catfood"] = int(l.pocket.get("catfood", 0)) + 1
			l.save()
			Sfx.near("coin")
			_draw_shop(k), UI.SKY, 23, 56)
		cf.name = "CatFood"
		cf.disabled = l.money < 2 or int(l.pocket.get("catfood", 0)) >= 9
		v.add_child(cf)
	if k == "bakery" and l.job == "":
		var h2 := UI.row(12)
		v.add_child(h2)
		for n: int in [1, 2, 3]:                              # more loaves at once, once you know your way about
			if n > 1 and l.loaves < [0, 0, 3, 6][n]:
				continue
			var b := UI.button([Words.two("Can I help? I'll take bread to somebody.", "Pomogę! Zaniosę komuś chleb.") if l.loaves < 3 else Words.two("1 loaf", "1 bochenek"), Words.two("2 loaves", "2 bochenki"), Words.two("3 loaves", "3 bochenki")][n - 1], func() -> void:
				close()
				how("bread", l.take_job.bind(n)), UI.SKY, 25, 66)
			b.name = "Job%d" % n
			h2.add_child(UI.stretch(b))


func _choose(k: String, f: String) -> void:
	_want = f
	_coins = 0
	Sfx.read("%s. %s" % [Words.pick(Foods.LIST[f]["name"]), Words.two("It costs %d złoty." % Foods.LIST[f]["price"], "Kosztuje %d %s." % [Foods.LIST[f]["price"], zlote(int(Foods.LIST[f]["price"]))])])
	_draw_shop(k)


## 1 złoty, 2 złote, 5 złotych
static func zlote(n: int) -> String:
	return "złoty" if n == 1 else ("złote" if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else "złotych")


func _pay(k: String) -> void:
	var f := _want
	var back := _coins - int(Foods.LIST[f]["price"])
	if not town.life.buy(f):
		return
	Sfx.near("coin")
	_want = ""
	_coins = 0
	_draw_shop(k)
	if back > 0:
		tell("Thank you! And %d zł back." % back, "Dziękuję! I %d zł reszty." % back)
	else:
		tell("Exactly right! Thank you!", "Równo odliczone! Dziękuję!")


# ---- the food you've just put up: a picture, and one thing worth knowing about each
func new_foods(ids: Array, up: bool) -> void:
	_show_food(ids.duplicate(), up)


func _show_food(ids: Array, up: bool) -> void:
	if ids.is_empty():
		if up:
			var lv := Foods.home(town.life.home.size())
			card(["Your home has grown: %s!" % Foods.HOMES[lv][1], "Twój dom urósł: %s!" % Foods.HOMES[lv][2]], [["", ""], ["Look round! The stove's warm, and there are flowers on the table.", "Rozejrzyj się! Piec jest ciepły, a na stole stoją kwiaty."], ["It smells like a real pantry: garlic, onions and dried mushrooms are hanging from the beam.", "Pachnie jak w prawdziwej spiżarni: na belce wiszą czosnek, cebula i suszone grzyby."], ["There's a cuckoo clock on the wall now. And it's right!", "Na ścianie wisi zegar z kukułką. I dobrze chodzi!"], ["The last place on the last shelf is taken! And listen: there's somebody at the door...", "Ostatnie miejsce na ostatniej półce jest zajęte! Cicho... Ktoś stoi za drzwiami..."]][lv], "", town.feasts.grandma if lv == 4 else Callable())
		return
	var f: String = ids.pop_front()
	var q: Dictionary = Foods.LIST[f]
	card(q["name"], q.get("say", ["", ""]), f, _show_food.bind(ids, up))


## A friend's game (accordion_game.gd, chess_game.gd): it takes over the screen. seen: with the town still in view
func play(game: Control, seen := false) -> void:
	if page == "play":                                       # (one after another: open() would only shut it)
		_clear()
		page = ""
	open("play")
	game.hud = self
	game.town = town
	_shade.visible = not seen
	get_tree().paused = false                              # (he and his monkey have to move)
	_page = game
	_root.add_child(game)


func offer_bike(price: int) -> void:
	open("card")
	var v := _sheet(Words.two("A bicycle of your own", "Twój własny rower"), 760, false)
	v.add_child(UI.text(Words.two("Pan Józek: \"Blue, oiled, with a big basket. It's faster than the red ones, and every morning it'll be waiting at your door. %d zł, and it's yours!\"" % price, "Pan Józek: „Niebieski, naoliwiony, z dużym koszykiem. Jest szybszy od czerwonych i co rano będzie czekał pod twoimi drzwiami. %d zł i jest twój!”" % price), 26, UI.INK, 690))
	var h := UI.row()
	v.add_child(h)
	var yes := UI.button(Words.two("Yes, please!", "Biorę!"), func() -> void:
		close()
		town.life.buy_bike()
		tell("Your own bicycle! Press E beside it, and off you go.", "Twój własny rower! Podejdź i naciśnij E."), UI.GREEN, 28, 70)
	yes.name = "Yes"
	h.add_child(UI.stretch(yes))
	h.add_child(UI.stretch(UI.button(Words.two("Not today", "Nie dzisiaj"), close, UI.SKY, 28, 70)))


func good_night(day: int, slept := true) -> void:
	open("night")
	_shade.color = Color(0.03, 0.05, 0.14, 1.0)
	var v := _sheet(Words.two("Good night!", "Dobranoc!") if slept else Words.two("The calendar turns...", "Kartki z kalendarza lecą..."), 620, false)
	v.add_child(UI.text((Words.two("And good morning! It's %s.", "I dzień dobry! Dziś %s.") if slept else Words.two("Good morning! It's %s.", "Dzień dobry! Dziś %s.")) % Words.pick(town.life.Year.text(day)), 30, UI.INK, 540))
	if town.life.Year.spare(day) > 0:
		v.add_child(UI.text(Words.two("A free day.", "Wolny dzień."), 26, UI.GREEN))
	Sfx.read(Words.two("Good night!", "Dobranoc!") if slept else "")
	await get_tree().create_timer(2.2).timeout
	if page == "night":
		close()
		town.life.morning()
	create_tween().tween_property(_shade, "color", Color(0.05, 0.08, 0.18, 0.62), 0.1)


# ---- the calendar and the save points (memories.gd)
func _calendar() -> void:
	var l: Node = town.life
	var v := _sheet(Words.two("Calendar and save points", "Kalendarz i zapisy gry"), 1180)
	v.add_child(UI.text(Words.two("Today: %s" % l.Year.text(l.day)[0], "Dziś: %s" % l.Year.text(l.day)[1]) + (Words.two(", a free day", ", wolny dzień") if l.Year.spare(l.day) > 0 else ""), 24, UI.GREEN))
	l.save()
	var again := func() -> void:
		_clear()
		page = ""
		open("calendar")
	Memories.into(v, Profile.data["life"], func(m: int) -> void:
			close()
			var a := Memories.about(m)
			ask(["Turn to %s?" % l.Year.IN[m][0], "%s?" % (l.Year.IN[m][1] as String).capitalize()], a, [["Yes, let's go!", "Tak, chodźmy!", l.jump.bind(m)], ["No, stay here", "Nie, zostaję", func() -> void: open("calendar")]]),
		func(id: int) -> void:
			close()
			ask(["Go back to this save?", "Wrócić do tego zapisu?"], ["Where you are now is kept as a save point, too.", "To, co masz teraz, też zostanie zapisane."], [["Yes, go back", "Tak, wracam", func() -> void:
				if Memories.go_back(id):
					l.gone = true
					get_tree().paused = false
					Settings.args.erase("map")
					Net.start_offline({"map": "centre"})], ["No, stay here", "Nie, zostaję", func() -> void: open("calendar")]]),
		func() -> void:
			l.save()
			if Memories.keep(["You saved it", "Zapis zrobiony przez ciebie"]):
				again.call()
				tell("Saved!", "Zapisane!")
			else:
				_full_up(v),
		again, ["In a town with friends the calendar and going back have to wait: open them in your own town.", "W mieście z przyjaciółmi kalendarz i powrót do zapisu muszą poczekać: otwórz je u siebie."] if Net.is_online() else [])


func _full_up(v: VBoxContainer) -> void:
	if v.find_child("Full", false, false) == null:
		var t := UI.text(Words.two("You've six save points of your own already. Throw one away first (×).", "Masz już sześć własnych zapisów. Najpierw usuń któryś (×)."), 21, UI.RED, 1080)
		t.name = "Full"
		v.add_child(t)
		v.move_child(t, 2)


# ---- the menu
func _menu() -> void:
	var v := _sheet(Words.two("Racibórz Explorers", "Odkrywcy Raciborza"), 560)
	if Net.is_online():
		v.add_child(UI.text(Words.two("Here now: %s" % ", ".join(Net.players.values().map(func(q: Dictionary) -> String: return str(q["name"]))), "Są tu teraz: %s" % ", ".join(Net.players.values().map(func(q: Dictionary) -> String: return str(q["name"])))), 21, UI.SKY, 520))
		if Net.is_host() and Net.join_code != "":
			v.add_child(UI.text(Words.two("The code for friends: %s" % Net.join_code, "Kod dla przyjaciół: %s" % Net.join_code), 26, UI.RED))
	for q: Array in [["Back to the town", "Wróć do miasta", close, UI.GREEN], ["Take me home", "Zabierz mnie do domu", go_home, UI.SKY], ["Your friends", "Twoi przyjaciele", open.bind("friends"), UI.SKY], ["Calendar and save points", "Kalendarz i zapisy gry", open.bind("calendar"), UI.GOLD], ["I'm stuck: get me out", "Nie mogę wyjść! Pomocy!", func() -> void:
				close()
				town.walker.get_out(), UI.SKY], ["Settings", "Ustawienia", open.bind("settings"), UI.SKY], ["To the first screen", "Ekran początkowy", func() -> void:
				get_tree().paused = false
				town.life.save()
				Net.leave(), UI.SKY], ["Quit", "Wyjdź z gry", func() -> void:
				town.life.save()
				get_tree().quit(), UI.RED]]:
		v.add_child(UI.button(Words.two(q[0], q[1]), q[2], q[3], 26, 64))


func go_home() -> void:
	close()
	if town.flat:
		town.life.alight()
		if town.bikes.own_now:                                      # (your own comes home with you)
			town.bikes._gone()
			town.bikes.own_now = false
		town.bikes.bring_home()
		town.walker.flying = false
		town.walker.place(town.flat.start(), town.flat.start_way())
	else:
		Places.arrive = []
		travel("centre")


func travel(map: String) -> void:
	town.life.save()
	Settings.args.erase("map")
	Net.start_offline({"map": map})


func _settings() -> void:
	settings_into(_sheet(Words.two("Settings", "Ustawienia"), 760), func() -> void:
		_clear()
		_settings()
		refresh())


## Whose work is in it: the map's makers, and Godot, whose licence has to come with every copy
static func thanks_into(v: VBoxContainer, again: Callable) -> void:
	for c in v.get_children():
		v.remove_child(c)
		c.queue_free()
	v.add_child(UI.text(Words.two("Thank you", "Podziękowania"), 36))
	v.add_child(UI.text(Words.two("The town was built from open data of GUGiK, the Polish national mapping agency (geoportal.gov.pl).", "Miasto powstało z otwartych danych GUGiK, Głównego Urzędu Geodezji i Kartografii (geoportal.gov.pl)."), 20, UI.INK, 640))
	v.add_child(UI.text(Words.two("The outlines of the pools, of some of the town wall and of Tworków: © OpenStreetMap contributors, ODbL (openstreetmap.org/copyright).", "Zarysy basenów, części muru miejskiego i Tworkowa: © autorzy OpenStreetMap, ODbL (openstreetmap.org/copyright)."), 20, UI.INK, 640))
	v.add_child(UI.text(Words.two("Racibórz Explorers is free, under the MIT licence. The people in it are made up, except the famous ones on the stamps.", "Odkrywcy Raciborza to darmowa gra na licencji MIT. Postacie są zmyślone, oprócz sławnych ludzi na znaczkach."), 20, UI.INK, 640))
	v.add_child(UI.text(Words.two("Recorded sounds: Gregor Quendel (cheering, CC BY 4.0), Joseph Sardin, qubodup and others (CC0), and from Pixabay freesound_community, dragon-studio, traian1984 and others. All of them are in SOUNDS.md on GitHub.", "Nagrane dźwięki: Gregor Quendel (wiwaty, CC BY 4.0), Joseph Sardin, qubodup i inni (CC0) oraz z Pixabay freesound_community, dragon-studio, traian1984 i inni. Pełna lista: SOUNDS.md na GitHubie."), 17, UI.INK, 640))
	v.add_child(UI.text(Words.two("Made with Godot Engine:", "Zrobione w silniku Godot:"), 20, UI.SKY))
	var q := ScrollContainer.new()
	q.custom_minimum_size = Vector2(640, 190)
	q.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var all := Engine.get_license_text() + "\n\n"
	for c: Dictionary in Engine.get_copyright_info():
		all += "%s\n" % c["name"]
		for p: Dictionary in c["parts"]:
			all += "   © %s (%s)\n" % [", ".join(p["copyright"]), p["license"]]
	var names: Dictionary = Engine.get_license_info()
	for n: String in names:
		all += "\n\n%s\n%s" % [n, names[n]]
	var t := UI.text(all, 13, Color(UI.INK, 0.75), 610)
	t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	q.add_child(t)
	v.add_child(q)
	var b := UI.button(Words.two("Back to the settings", "Wróć do ustawień"), again, UI.GREEN, 26, 62)
	b.name = "Settings"
	v.add_child(b)


static func settings_into(v: VBoxContainer, again: Callable) -> void:
	var pl := Words.lang() == "pl"
	var r := UI.row()
	v.add_child(r)
	for q: Array in [["Polski", "pl"], ["English", "en"]]:
		r.add_child(UI.stretch(UI.button(q[0], func() -> void:
			Profile.data["lang"] = q[1]
			Profile.save()
			TranslationServer.set_locale(q[1])
			again.call(), UI.GREEN if Words.lang() == q[1] else UI.SKY)))
	var names := {"low": "Niska" if pl else "Low", "medium": "Średnia" if pl else "Medium", "high": "Wysoka" if pl else "High", "ultra": "Ultra"}
	var says := {"low": ["For older laptops: the lightest.", "Dla starszych laptopów: najlżejsza."], "medium": ["For most laptops.", "Dla większości laptopów."], "high": ["Sharp, with mist and fine shadows.", "Ostry obraz, mgła i dokładne cienie."], "ultra": ["Everything there is, for strong computers.", "Wszystko, co się da. Dla mocnych komputerów."]}
	v.add_child(UI.text(("Jakość obrazu. " if pl else "Picture quality. ") + Words.pick(says[Profile.data["picture"] if says.has(Profile.data["picture"]) else "high"]), 22))
	r = UI.row()
	v.add_child(r)
	for k: String in names:
		r.add_child(UI.stretch(UI.button(names[k], func() -> void:
			Profile.data["picture"] = k
			Profile.save()
			Settings.apply()
			again.call(), UI.GREEN if Profile.data["picture"] == k else UI.SKY)))
	for q: Array in [["read", "Czytaj na głos", "Read everything out loud"], ["music", "Muzyka", "Music"], ["full", "Pełny ekran", "Fill the whole screen"]]:
		var on := bool(Profile.data[q[0]])
		v.add_child(UI.button(("✓  " if on else "–  ") + str(q[1] if pl else q[2]), func() -> void:
			Profile.data[q[0]] = not on
			Profile.save()
			if q[0] == "full":
				Settings.window(not on)
			if q[0] == "read":
				Sfx.hush()
			again.call(), UI.GREEN if on else UI.SKY))
	for q: Array in [["volume", "Głośność", "How loud", 0.0, 1.0], ["mouse", "Szybkość myszki", "How fast the mouse turns you", 0.3, 2.5]]:
		var h := UI.row(20)
		v.add_child(h)
		var t := UI.text(q[1] if pl else q[2], 22)
		t.custom_minimum_size.x = 320
		h.add_child(t)
		var s := HSlider.new()
		s.min_value = q[3]
		s.max_value = q[4]
		s.step = 0.05
		s.value = float(Profile.data[q[0]])
		s.custom_minimum_size = Vector2(300, 40)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.value_changed.connect(func(x: float) -> void:
			Profile.data[q[0]] = x
			Settings.apply())
		s.drag_ended.connect(func(_c: bool) -> void: Profile.save())
		h.add_child(s)
	var b := UI.button(Words.two("Thank you, and licences", "Podziękowania i licencje"), func() -> void: thanks_into(v, again), UI.SOFT, 18, 44)
	b.name = "Thanks"
	v.add_child(b)


func _map() -> void:
	var m: Control = preload("res://scripts/map_page.gd").new()
	m.hud = self
	m.town = town
	_page = m
	_root.add_child(m)


## A coin you can pick up: gold and silver like real ones, and a green note for ten
class Coin extends Button:
	var worth := 1
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		flat = true
	func _ready() -> void:
		custom_minimum_size = Vector2(66, 66) if worth < 10 else Vector2(120, 66)
	func _draw() -> void:
		var a := 0.35 if disabled else 1.0
		var c := size * 0.5
		var f := get_theme_default_font()
		if worth < 10:
			var r := [0.0, 27.0, 26.0, 0.0, 0.0, 30.0][worth] as float
			var silver := Color(0.78, 0.79, 0.81, a)
			var gold := Color(0.90, 0.72, 0.34, a)
			draw_circle(c + Vector2(0, 2), r + 1.0, Color(0, 0, 0, 0.25 * a))
			draw_circle(c, r, silver if worth in [1, 5] else gold)
			if worth in [2, 5]:
				draw_circle(c, r * 0.66, gold if worth == 5 else silver)
			draw_arc(c, r - 1.5, 0, TAU, 40, Color(0.35, 0.33, 0.28, a), 2.0, true)
		else:
			draw_style_box(preload("res://scripts/ui.gd").style(Color(0.62, 0.72, 0.56, a), 8, 0.0, Color(0.30, 0.42, 0.28, a), 2), Rect2(4, 6, size.x - 8, size.y - 12))
		draw_string(f, Vector2(0, c.y + 10), "%d zł" % worth if worth >= 10 else str(worth), HORIZONTAL_ALIGNMENT_CENTER, size.x, 28, Color(0.14, 0.16, 0.20, a))
