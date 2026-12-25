extends Control
## Chess with Pan Bolek (asked: "really bad at chess", so that children can beat him, again and again). The rules are real (chess.gd). Click one of your men, and dots show where it can go; "Help me" shows a good move,
## and a move can always be taken back. He gives up when he's lost too much; on the third star you have to finish him.

const Chess := preload("res://scripts/chess.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const ON := 92.0                          # one square on the screen
const NAMES := [[], ["Pawn", "Pionek"], ["Knight", "Skoczek"], ["Bishop", "Goniec"], ["Rook", "Wieża"], ["Queen", "Hetman"], ["King", "Król"]]
const HOW := [[], ["Goes one step forward, two from the start. Takes to the side.", "Idzie o jedno pole do przodu, z początku o dwa. Bije na ukos."], ["Jumps: two squares and one to the side. Over everybody!", "Skacze: dwa pola i jedno w bok. Nad wszystkimi!"],
	["Runs on the slant, as far as it likes.", "Biega na ukos, jak daleko chce."], ["Goes straight, as far as it likes.", "Jeździ prosto, jak daleko chce."], ["The strongest: straight and on the slant.", "Najsilniejszy: prosto i na ukos."],
	["One step, any way. Look after him!", "Jeden krok w każdą stronę. Pilnuj go!"]]
const OOPS := [["Oh! I'd forgotten about that one!", "Oj! Zupełnie o niej zapomniałem!"], ["Now, is that a good move? We'll see, we'll see.", "Czy to dobry ruch? Zobaczymy, zobaczymy."], ["My glasses! Where are my glasses?", "Okulary! Gdzie ja mam okulary?"], ["I go here. Nobody will notice.", "Pójdę tutaj. Nikt nie zauważy."]]
const HM := [["Hm, hm, hm.", "Hm, hm, hm."], ["Lovely weather for chess.", "Ładna dziś pogoda na szachy."], ["I once beat the postman, you know.", "A wiesz, że kiedyś ograłem listonosza?"], ["Your move, champion!", "Twój ruch, mądra głowo!"]]
const OW := [["Ouch! Well seen!", "Auć! Dobrze widzisz!"], ["My favourite! Never mind.", "Moja ulubiona! No trudno."], ["You've got sharp eyes!", "Masz oko!"]]
var hud: CanvasLayer
var town: Node3D
var level := 0
var game: RefCounted
var _back: Array = []                     # the positions before, to take a move back
var _on := -1
var _to: Array = []                       # where the chosen one can go
var _last: Array = []
var _show: Array = []                     # "help me"
var _said: Array = HM[3]
var _tip: Array = ["Click one of the white pieces.", "Kliknij jedną z jasnych figur."]
var _busy := false
var _over := ""
var _g := RandomNumberGenerator.new()
var _side: VBoxContainer
var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_g.randomize()
	level = clampi(int(town.life.stars.get("bolek", 0)), 0, 2)
	begin(level)


func begin(l: int) -> void:
	level = l
	game = Chess.new()
	_back.clear()
	_on = -1
	_to.clear()
	_last.clear()
	_show.clear()
	_over = ""
	_busy = false
	_said = [["Sit down, sit down! You're white, so you begin.", "Siadaj, siadaj! Grasz białymi, więc zaczynasz."], ["Again? This time I'll be careful. Probably.", "Znowu? Tym razem będę uważać. Chyba."], ["Now it's serious. I've cleaned my glasses.", "Teraz na poważnie. Wyczyściłem okulary."]][level]
	Sfx.read(Words.pick(_said))
	_panel()


func _o() -> Vector2:                      # the board's top left corner
	return Vector2(size.x * 0.5 - ON * 4.0 - 250.0, (size.y - ON * 8.0) * 0.5)


func _at(s: int) -> Rect2:
	return Rect2(_o() + Vector2(s % 8, 7 - s / 8) * ON, Vector2(ON, ON))


func _panel() -> void:
	if _side:
		_side.get_parent().queue_free()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.style(UI.PAPER, 26, 24.0, UI.GOLD, 6))
	add_child(p)
	p.position = _o() + Vector2(ON * 8.0 + 44.0, 0)
	p.custom_minimum_size = Vector2(440, ON * 8.0)
	_side = UI.column(12)
	p.add_child(_side)
	_side.add_child(UI.text("Pan Bolek  " + "★".repeat(level + 1) + "☆".repeat(2 - level), 32))
	_side.add_child(UI.text(Words.pick(_said), 25, UI.SKY, 390))
	_side.add_child(UI.text(Words.other(_said), 16, Color(UI.INK, 0.5), 390))
	var gap := Control.new()
	gap.size_flags_vertical = SIZE_EXPAND_FILL
	_side.add_child(gap)
	if _over == "":
		if _on >= 0:
			_side.add_child(UI.text(Words.pick(NAMES[game.b[_on]]), 28))
			_side.add_child(UI.text(Words.pick(HOW[game.b[_on]]), 21, UI.INK, 390))
		else:
			_side.add_child(UI.text(Words.pick(_tip), 23, UI.INK, 390))
		var h := UI.button(Words.two("Help me", "Podpowiedz mi"), help, UI.GOLD, 25, 60)
		h.name = "Help"
		_side.add_child(h)
		var b := UI.button(Words.two("Take my move back", "Cofnij mój ruch"), undo, UI.SKY, 25, 60)
		b.name = "Undo"
		b.disabled = _back.is_empty()
		_side.add_child(b)
	else:
		var b := UI.button(Words.two("Another game", "Jeszcze jedna partia"), begin.bind(clampi(int(town.life.stars.get("bolek", 0)), 0, 2)), UI.GOLD, 26, 66)
		b.name = "Again"
		_side.add_child(b)
	var x := UI.button(Words.two("Goodbye, Pan Bolek", "Do widzenia, panie Bolku"), hud.close, UI.RED, 23, 56)
	x.name = "Bye"
	_side.add_child(x)


func _say(q: Array, aloud := true) -> void:
	_said = q
	if aloud:
		Sfx.read(Words.pick(q))
	_panel()


func help() -> void:
	if _busy or _over != "":
		return
	_show = game.hint()
	_on = _show[0]
	_to = game.moves(_on)
	_panel()


func undo() -> void:
	if _back.is_empty() or _busy:
		return
	game = _back.pop_back()
	_over = ""
	_on = -1
	_to.clear()
	_last.clear()
	_show.clear()
	_say(["Of course! I take mine back all the time.", "Oczywiście! Ja swoje cofam cały czas."])


## A square's been clicked
func pick(s: int) -> void:
	if _busy or _over != "":
		return
	for m: Array in _to:
		if m[1] == s and (m.size() < 3 or m[2] == 5):
			_mine(m)
			return
	_show.clear()
	if game.b[s] > 0:
		_on = s
		_to = game.moves(s)
		if _to.is_empty():
			_tip = ["This one can't move just now. Try another.", "Ta figura nie może teraz ruszyć. Spróbuj innej."]
			_on = -1
	else:
		_on = -1
		_to.clear()
	Sfx.near("tick")
	_panel()


func _mine(m: Array) -> void:
	_back.append(game.copy())
	var took: int = game.play(m)
	_last = m
	_on = -1
	_to.clear()
	_show.clear()
	Sfx.near("piece")
	if _finished():
		return
	_busy = true
	if took != 0:
		_say(OW[_g.randi() % OW.size()])
	else:
		_panel()
	await get_tree().create_timer(0.9 if DisplayServer.get_name() != "headless" else 0.05).timeout
	if not is_inside_tree():
		return
	var r: Array = game.bolek(level, _g)
	game.play(r[0])
	_last = r[0]
	_busy = false
	Sfx.near("piece")
	if _finished():
		return
	if game.checked(1):
		_say(["Check! Oh dear, sorry. Look after your king.", "Szach! Ojej, przepraszam. Pilnuj króla."])
	elif r[1] >= 3:
		_say(OOPS[_g.randi() % OOPS.size()])
	elif _g.randf() < 0.3:
		_say(HM[_g.randi() % HM.size()])
	else:
		_panel()


func _finished() -> bool:
	var end: String = game.over()
	if end == "" and (game.worth(1) - game.worth(-1) >= [8, 14, 30][level] or game.worth(-1) == 0):
		end = "gives up"
	var ahead: int = game.worth(1) - game.worth(-1)
	if end == "" and (_back.size() >= 60 and ahead >= 5 or _back.size() >= 90):          # (two kings chasing each other for ever is no fun: he wants his soup)
		end = "gives up" if ahead > 0 else "draw"
	if end == "":
		return false
	_over = end
	if end == "draw":
		var pay: int = town.life.won("bolek", int(town.life.stars.get("bolek", 0)), 4)
		_say(["A draw! Nobody wins, and we both do. Here's %d zł for ice cream." % pay, "Remis! Nikt nie przegrał! Masz tu %d zł na lody." % pay])
	else:
		Sfx.near("clap")
		var pay: int = town.life.won("bolek", maxi(int(town.life.stars.get("bolek", 0)), level + 1), [10, 12, 15][level])
		_say((["Checkmate! Bravo! I didn't see that at all. You've won %d zł!" % pay, "Szach-mat! Brawo! Zupełnie tego nie widziałem. Wygrywasz %d zł!" % pay]) if end == "mate" else ["That's enough, I give up! You've won %d zł. What a player!" % pay, "Dosyć, poddaję się! Wygrywasz %d zł. Co za gra!" % pay])
	return true


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for s in 64:
			if _at(s).has_point(e.position):
				pick(s)
				return


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	var o := _o()
	draw_style_box(UI.style(Color(0.36, 0.20, 0.11), 18, 0.0), Rect2(o - Vector2.ONE * 34.0, Vector2.ONE * (ON * 8.0 + 68.0)))
	for i in 8:
		draw_string(f, o + Vector2(i * ON, ON * 8.0 + 26.0), "abcdefgh"[i], HORIZONTAL_ALIGNMENT_CENTER, ON, 20, Color(0.95, 0.86, 0.68))
		draw_string(f, o + Vector2(-30.0, (7.5 - i) * ON + 8.0), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 26, 20, Color(0.95, 0.86, 0.68))
	for s in 64:
		var r := _at(s)
		draw_rect(r, Color("f0dcb4") if (s % 8 + s / 8) % 2 == 1 else Color("b07f4f"))
		if _last.size() > 1 and s in [_last[0], _last[1]]:
			draw_rect(r, Color(1.0, 0.85, 0.2, 0.35))
		if s == _on:
			draw_rect(r, Color(0.25, 0.7, 0.35, 0.55))
		if absi(game.b[s]) == 6 and game.checked(signi(game.b[s])):
			draw_rect(r, Color(0.9, 0.15, 0.1, 0.45))
	for s in 64:
		var q: int = game.b[s]
		if q == 0:
			continue
		var r := _at(s)
		var t: Texture2D = hud.pics.man(absi(q), q > 0)
		if t:
			draw_texture_rect(t, r.grow(-3.0 + (3.0 if s == _on else 0.0)), false)
		else:
			draw_string(f, r.position + Vector2(0, 60), "PNBRQK"[absi(q) - 1], HORIZONTAL_ALIGNMENT_CENTER, ON, 44, Color.WHITE if q > 0 else Color.BLACK)
	for m: Array in _to:
		var c := _at(m[1]).get_center()
		if game.b[m[1]] != 0:
			draw_arc(c, ON * 0.43, 0, TAU, 40, UI.RED, 6.0, true)
		else:
			draw_circle(c, 13.0, Color(0.15, 0.55, 0.28, 0.85))
	if _show.size() > 1:                                      # "help me": from here to there
		var a := _at(_show[0]).get_center()
		var b := _at(_show[1]).get_center()
		var d := (b - a).normalized()
		var k := 0.75 + 0.25 * sin(_t * 5.0)
		draw_line(a, b - d * 22.0, Color(UI.GOLD, k), 12.0, true)
		draw_colored_polygon(PackedVector2Array([b, b - d * 34.0 + d.orthogonal() * 20.0, b - d * 34.0 - d.orthogonal() * 20.0]), Color(UI.GOLD, k))
