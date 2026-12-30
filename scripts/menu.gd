extends Control
## The first screen: play, begin again, settings, Polish or English.

const Getting := preload("res://scripts/getting_ready.gd")
const Words := preload("res://scripts/data/words.gd")
const Foods := preload("res://scripts/data/foods.gd")
const UI := preload("res://scripts/ui.gd")
const Hud := preload("res://scripts/hud.gd")
const Memories := preload("res://scripts/memories.gd")
var _box: Control


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.quiet()
	for a in ["test", "solo"]:                               # started by a test, or straight into the town
		if Settings.has_arg(a) and not Settings.has_arg("host") and not Settings.has_arg("join"):
			Net.start_offline({})
			return
	Settings.window(bool(Profile.data["full"]), true)
	var pic := TextureRect.new()
	pic.texture = load("res://art/title.jpg")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(pic)
	_first()
	if Getting.needed():                      # (once on every computer: the graphics card gets each kind of material ready)
		var g := Getting.new()
		add_child(g)
		await g.done
	if not is_inside_tree():
		return
	Net.hosts_changed.connect(_hosts)
	Net.status.connect(_say)
	if Net.last_status != "":                    # (back from a friend's town, and why)
		_friends()
		_say(Net.last_status)
	if Settings.has_arg("host"):
		_open_town()
	elif Settings.arg("join", "") == "find":     # a test: the first town that turns up in the list
		_friends()
		while Net.found_hosts.is_empty():
			await get_tree().create_timer(0.2).timeout
		var h: Dictionary = Net.found_hosts.values()[0]
		print("FOUND ", h["host"])
		_join(h["ip"], h["port"])
	elif Settings.has_arg("join"):
		_join(Settings.arg("join"), 0)
	if Settings.has_arg("menu-page"):
		_friends()
	if Settings.has_arg("menu-shot") and is_inside_tree():
		await get_tree().create_timer(1.0).timeout
		get_viewport().get_texture().get_image().save_jpg(Settings.arg("menu-shot"), 0.9)
		get_tree().quit()


func _page(wide: float) -> VBoxContainer:
	if _box:
		_box.queue_free()
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for q in ["left", "top", "right", "bottom"]:
		m.add_theme_constant_override("margin_" + q, 60)
	add_child(m)
	_box = m
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(Color(UI.PAPER, 0.94), 30, 34.0, UI.GOLD, 6))
	p.custom_minimum_size.x = wide
	p.size_flags_horizontal = SIZE_SHRINK_BEGIN
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	m.add_child(p)
	var v := UI.column(16)
	p.add_child(v)
	return v


func _first() -> void:
	var v := _page(560)
	v.add_child(UI.text(Words.two("Racibórz Explorers", "Odkrywcy Raciborza"), 46, UI.RED))
	v.add_child(UI.text(Words.two("Fill your flat with good things to eat, and get to know the whole town!", "Zapełnij mieszkanie pysznościami i poznaj całe miasto!"), 24, UI.INK, 490))
	var l: Dictionary = Profile.data["life"]
	var begun: bool = not l.is_empty()
	v.add_child(UI.button(Words.two("Go on: %s", "Graj dalej: %s") % Words.pick(Memories.date_of(l)).get_slice(", ", 1) if begun else Words.two("Play", "Graj"), func() -> void: Net.start_offline({}), UI.GREEN, 34, 92))
	if begun:
		v.add_child(UI.text(Words.two("In your flat: %d of %d" % [(l.get("home", []) as Array).size(), Foods.LIST.size()], "W mieszkaniu: %d z %d" % [(l.get("home", []) as Array).size(), Foods.LIST.size()]), 20, Color(UI.INK, 0.7)))
		v.add_child(UI.button(Words.two("Begin again", "Zacznij od nowa"), _sure))
	var cal := UI.button(Words.two("Calendar and save points", "Kalendarz i zapisy gry"), _calendar, UI.GOLD)
	cal.name = "Calendar"
	v.add_child(cal)
	v.add_child(UI.button(Words.two("Play with friends", "Graj z przyjaciółmi"), _friends, UI.GREEN))
	v.add_child(UI.button(Words.two("Settings", "Ustawienia"), _settings))
	var r := UI.row()
	v.add_child(r)
	for q: Array in [["Polski", "pl"], ["English", "en"]]:
		r.add_child(UI.stretch(UI.button(q[0], func() -> void:
			Profile.data["lang"] = q[1]
			Profile.save()
			TranslationServer.set_locale(q[1])
			_first(), UI.GREEN if Words.lang() == q[1] else UI.SKY, 22, 50)))
	v.add_child(UI.button(Words.two("Quit", "Wyjdź"), func() -> void: get_tree().quit(), UI.RED, 22, 50))


func _sure() -> void:
	var v := _page(560)
	v.add_child(UI.text(Words.two("Begin again?", "Zacząć od nowa?"), 38))
	v.add_child(UI.text(Words.two("You start with an empty flat. Your game so far stays as a save point in the calendar.", "Zaczynasz z pustym mieszkaniem. Dotychczasowa gra zostanie jako zapis w kalendarzu."), 24, UI.INK, 480))
	v.add_child(UI.button(Words.two("No, keep it", "Nie, zostaw"), _first, UI.GREEN, 28, 76))
	v.add_child(UI.button(Words.two("Yes, begin again", "Tak, od nowa"), func() -> void:
		Memories.keep(["Before you began again", "Przed rozpoczęciem od nowa"], true)
		load("res://scripts/snaps.gd").forget_all()
		Profile.data["life"] = {}
		Profile.save()
		_first(), UI.RED, 22, 54))


func _calendar() -> void:
	var v := _page(1180)
	v.add_child(UI.text(Words.two("Calendar and save points", "Kalendarz i zapisy gry"), 38))
	Memories.into(v, Profile.data["life"], _turn, func(id: int) -> void:
			if Memories.go_back(id):
				Net.start_offline({}),
		Callable(), _calendar)
	v.add_child(UI.button(Words.two("Back", "Wróć"), _first, UI.GREEN, 26, 60))


func _turn(m: int) -> void:
	var v := _page(640)
	var y: Array = preload("res://scripts/data/year.gd").IN[m]
	v.add_child(UI.text(Words.two("Start in %s?" % y[0], "Zacząć? %s" % (y[1] as String).capitalize()), 38))
	v.add_child(UI.text(Words.pick(Memories.about(m)), 24, UI.INK, 560))
	var b := UI.button(Words.two("Yes, let's go!", "Tak, chodźmy!"), func() -> void:
		Memories.keep(["Before you turned the pages of the calendar", "Przed zmianą miesiąca"], true)
		Profile.data["life"] = Memories.turn(Profile.data["life"], m)
		Profile.save()
		Net.start_offline({}), UI.GREEN, 28, 76)
	b.name = "Yes"
	v.add_child(b)
	v.add_child(UI.button(Words.two("No, back", "Nie, wróć"), _calendar, UI.SKY, 22, 54))


func _settings() -> void:
	var v := _page(680)
	v.add_child(UI.text(Words.two("Settings", "Ustawienia"), 38))
	Hud.settings_into(v, _settings)
	v.add_child(UI.button(Words.two("Back", "Wróć"), _first, UI.GREEN, 28, 66))


# ------------------------------------------------------------------ friends on the same Wi-Fi
var _list: VBoxContainer
var _status: Label
var _code: LineEdit


func _friends() -> void:
	Net.start_listening()
	var v := _page(760)
	v.add_child(UI.text(Words.two("Play with friends", "Graj z przyjaciółmi"), 40, UI.RED))
	v.add_child(UI.text(Words.two("On the same Wi-Fi: one of you opens a town, the others come in. Everybody keeps their own flat, food and stamps.", "W tej samej sieci Wi-Fi: jedna osoba otwiera miasto, reszta wchodzi. Każdy ma swoje mieszkanie, jedzenie i znaczki."), 21, UI.INK, 680))
	var r := UI.row(10)
	v.add_child(r)
	r.add_child(UI.text(Words.two("Your name:", "Twoje imię:"), 22))
	var name_ := LineEdit.new()
	name_.text = str(Profile.data["name"])
	name_.placeholder_text = Words.two("a nickname will do", "może być przezwisko")
	name_.max_length = 16
	name_.add_theme_font_size_override("font_size", 22)
	name_.size_flags_horizontal = SIZE_EXPAND_FILL
	name_.text_changed.connect(func(s: String) -> void:
		Profile.data["name"] = s.strip_edges()
		Profile.save())
	r.add_child(name_)
	var h := UI.button(Words.two("Open my town to friends", "Otwórz moje miasto dla przyjaciół"), _open_town, UI.GREEN, 25, 66)
	h.name = "Host"
	v.add_child(h)
	var tick := CheckBox.new()
	tick.text = Words.two("Friends need a code", "Przyjaciele muszą znać kod")
	tick.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	tick.button_pressed = Profile.data.get("ask_code", false) == true
	tick.add_theme_font_size_override("font_size", 19)
	for k: String in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
		tick.add_theme_color_override(k, UI.INK)
	tick.toggled.connect(func(on: bool) -> void: Net.set_ask_code(on))
	v.add_child(tick)
	v.add_child(UI.text(Words.two("Open towns:", "Otwarte miasta:"), 24, UI.SKY))
	_list = UI.column(8)
	v.add_child(_list)
	_code = LineEdit.new()
	_code.placeholder_text = Words.two("the four digits from your friend's screen", "cztery cyfry z ekranu kolegi albo koleżanki")
	_code.max_length = 4
	_code.add_theme_font_size_override("font_size", 22)
	_code.visible = Net.need_code
	v.add_child(_code)
	_status = UI.text("", 19, UI.RED, 680)
	v.add_child(_status)
	v.add_child(UI.button(Words.two("Back", "Wróć"), func() -> void:
		Net.leave(false)
		Net.stop_listening()
		_status = null
		_first(), UI.SKY, 24, 56))
	_hosts()


func _open_town() -> void:
	var e := Net.host_game()
	if e != "":
		_say(e)
		return
	Net.start_game({"map": "centre"})


func _join(ip: String, port: int) -> void:
	Net.typed_code = _code.text.strip_edges() if is_instance_valid(_code) else str(Settings.arg("code", ""))
	var e := Net.join_game(ip, port)
	if e != "":
		_say(e)


func _hosts() -> void:
	if not is_instance_valid(_list) or not _list.is_inside_tree():
		return
	for c in _list.get_children():
		c.queue_free()
	if Net.found_hosts.is_empty():
		_list.add_child(UI.text(Words.two("Nobody yet. A friend's town turns up here by itself.", "Jeszcze nikogo. Miasto przyjaciela pojawi się tu samo."), 20, Color(UI.INK, 0.65), 680))
	for k: String in Net.found_hosts:
		var h: Dictionary = Net.found_hosts[k]
		var b := UI.button(Words.two("To %s's town  (%d there)" % [h["host"], h["players"]], "Miasto: %s  (jest tam: %d)" % [h["host"], h["players"]]), _join.bind(h["ip"], h["port"]), UI.GOLD, 24, 62)
		b.disabled = not h["same"]
		_list.add_child(b)
		if not h["same"]:
			_list.add_child(UI.text(Words.two("They have another version of the game. Put the newest one on both computers.", "Tam jest inna wersja gry. Zainstalujcie najnowszą na obu komputerach."), 17, UI.RED, 680))
		elif h["busy"]:
			_list.add_child(UI.text(Words.two("Their town's still loading. You can press already.", "Tamto miasto jeszcze się wczytuje. Możesz już kliknąć."), 17, UI.INK, 680))
		if h["code"]:
			_code.visible = true


## What the Wi-Fi says (net.gd, in English), for children and in Polish: the long version stays in the connection log
func _say(t: String) -> void:
	if Settings.has_arg("test"):
		print("WIFI ", t)
	if not is_instance_valid(_status) or not _status.is_inside_tree():
		return
	var out := t
	for q: Array in [["Connecting", "Connecting...", "Łączę..."], ["No answer yet", "No answer yet, trying again...", "Jeszcze nie ma odpowiedzi, próbuję dalej..."], ["Connected", "There! Just a moment...", "Jest! Jeszcze chwilka..."], ["No answer from", "No answer from that town. Are you on the same Wi-Fi? A grown-up can look here: System Settings, Privacy & Security, Local Network (Mac), or the firewall (Windows).", "Tamto miasto nie odpowiada. Czy to na pewno ta sama sieć Wi-Fi? Dorosły może zajrzeć tu: Ustawienia systemowe, Prywatność i ochrona, Sieć lokalna (Mac) albo do zapory (Windows)."],
			["This Mac is keeping", "This Mac keeps the game off the Wi-Fi. A grown-up can allow it: System Settings, Privacy & Security, Local Network.", "Ten Mac nie wpuszcza gry do Wi-Fi. Dorosły może na to pozwolić: Ustawienia systemowe, Prywatność i ochrona, Sieć lokalna."], ["This computer isn't on", "This computer isn't on a Wi-Fi.", "Ten komputer nie jest połączony z Wi-Fi."], ["The Wi-Fi is working", "The Wi-Fi's working again.", "Wi-Fi znów działa."],
			["Too many wrong codes", "Too many wrong codes. Wait a minute, then try again.", "Za dużo błędnych kodów. Poczekaj minutę i spróbuj jeszcze raz."], ["That town is full", "That town is full.", "W tamtym mieście nie ma już miejsca."], ["That game is a different version", "They have another version of the game. Put the newest one on both computers.", "Tam jest inna wersja gry. Zainstalujcie najnowszą na obu komputerach."],
			["This computer is keeping", "This computer keeps the game off the Wi-Fi. A grown-up can allow it in the firewall.", "Ten komputer nie wpuszcza gry do Wi-Fi. Dorosły może na to pozwolić w zaporze."], ["This computer can HEAR", "I can see that town, but I can't get in. Ask a grown-up to look at the firewall.", "Widzę to miasto, ale nie mogę wejść. Poproś dorosłego, żeby sprawdził zaporę."], ["Couldn't start connecting", "Couldn't connect. Try again!", "Nie udało się połączyć. Spróbuj jeszcze raz!"],
			["Wrong code", "That's not the code. Look at your friend's screen.", "To nie ten kod. Popatrz na ekran w tamtym mieście."], ["Lost the connection", "The connection broke. Your things are safe: go in again!", "Połączenie się zerwało. Twoje rzeczy są bezpieczne: wejdź jeszcze raz!"], ["The host", "That town's closed now. Your things are safe.", "Tamto miasto jest już zamknięte. Twoje rzeczy są bezpieczne."], ["Couldn't host", "The game's already open on this computer.", "Gra jest już otwarta na tym komputerze."]]:
		if t.begins_with(q[0]):
			out = Words.two(q[1], q[2])
			break
	_status.text = out
