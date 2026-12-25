extends "res://scripts/puzzle.gd"
## At the piano with Pan Fryderyk: he plays, you play it after him. First colours that grow by one each time (up to six), then two old tunes, a line at a time. Keys 1 to 8, or click.
const Synth := preload("res://scripts/audio/synth.gd")
const NOTES := [60, 62, 64, 65, 67, 69, 71, 72]
const NAMES := ["C", "D", "E", "F", "G", "A", "H", "C"]
const COLS := [Color("d8433a"), Color("e98a2e"), Color("f0c83c"), Color("5aa84a"), Color("3a9fb8"), Color("3a62b8"), Color("7a4fa8"), Color("d05a9a")]
## The tunes are traditional; the same notes as in accordion_game.gd. [what it's called, the lines]
const TUNES := {2: [["The Kitten on the Fence", "Wlazł kotek na płotek"], [[67, 64, 64], [65, 62, 62], [60, 64, 67]]], 3: [["Brother John", "Panie Janie"], [[60, 62, 64, 60], [60, 62, 64, 60], [64, 65, 67], [64, 65, 67]]]}
static var _wav := {}
var line: Array = []                       # what has to be played, as numbers of keys
var said := 0                              # how much of it he's played
var at_ := 0                               # how much of it you have
var part := 0
var stage := "listen"
var hearts := 4
var _t := 0.0
var _lit := {}                             # key -> how long it's still down
var _free: Array[AudioStreamPlayer] = []


func fresh() -> void:
	id = "fryderyk"
	hearts = 4
	part = 0
	line = [rng.randi() % 8, rng.randi() % 8] if level == 1 else _keys(0)
	_listen()


func _keys(i: int) -> Array:
	return (TUNES[level][1][i] as Array).map(func(n: int) -> int: return NOTES.find(n))


func parts() -> int:
	return 5 if level == 1 else (TUNES[level][1] as Array).size() + 1          # (a tune: every line, then all of it)


func _listen() -> void:
	stage = "listen"
	said = 0
	at_ = 0
	_t = 0.8
	task = ["Listen...", "Słuchaj..."]


func again() -> void:                          # (from the first note, with all four hearts)
	fresh()


func tip() -> void:
	if stage == "play":
		press(line[at_])


func click(p: Vector2, _right: bool) -> void:
	for i in 8:
		if _key(i).has_point(p):
			press(i)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_8:
		get_viewport().set_input_as_handled()
		press(e.physical_keycode - KEY_1)


func press(i: int) -> void:
	if stage != "play":
		return
	sound(i)
	if line[at_] == i:
		at_ += 1
		if at_ == line.size():
			part += 1
			stage = "good"
			_t = 0.9
			task = ["Lovely!", "Pięknie!"]
	else:
		hearts -= 1
		stage = "bad"
		_t = 1.0
		task = ["Not quite. Listen once more!", "Prawie. Posłuchaj jeszcze raz!"]


func step(dt: float) -> void:
	for k: int in _lit.keys():
		_lit[k] -= dt
		if _lit[k] <= 0.0:
			_lit.erase(k)
	if stage == "play":
		return
	_t -= dt
	if _t > 0.0:
		return
	match stage:
		"listen":
			if said < line.size():
				sound(line[said])
				said += 1
				_t = 0.62 if level == 1 else 0.52
			else:
				stage = "play"
				task = ["Now you! Keys 1 to 8, or click.", "Teraz ty! Klawisze 1–8 albo kliknij."]
		"bad":
			if hearts <= 0:
				lose(["The piano needs a rest", "Pianino musi odpocząć"], ["Say the numbers quietly to yourself while he plays: that helps musicians, too.", "Powtarzaj sobie cicho numery, kiedy on gra. Muzycy też tak robią."])
			else:
				_listen()
		"good":
			if part >= parts():
				_won()
				return
			if level == 1:
				line.append(rng.randi() % 8)
			elif part < parts() - 1:
				line = _keys(part)
			else:
				line = []
				for i in parts() - 1:
					line.append_array(_keys(i))
			_listen()


func _won() -> void:
	if level == 1:
		win(["Six in a row!", "Sześć po kolei!"], ["Your ear and your fingers remember together. In Poland the note B is called H.", "Ucho i palce zapamiętują razem. A dźwięk, który my nazywamy H, Anglicy nazywają B."])
	else:
		var n: Array = TUNES[level][0]
		win(["You can play it: %s!" % n[0], "Umiesz zagrać: %s!" % n[1]], ["Fryderyk Chopin, from Żelazowa Wola near Warsaw, played in front of an audience when he was seven.", "Fryderyk Chopin z Żelazowej Woli pod Warszawą grał przed publicznością, gdy miał siedem lat."])


func sound(i: int) -> void:
	_lit[i] = 0.34
	if not Sfx.on:
		return
	if not _wav.has(i):
		var f := 440.0 * pow(2.0, (NOTES[i] - 69) / 12.0)
		var b := Synth.make(1.5, 32000)
		b = Synth.ring(b, 32000, 0.0, 0.55, PackedFloat32Array([f, 1.0, 0.55, f * 2.003, 0.42, 0.34, f * 3.01, 0.20, 0.22, f * 4.02, 0.10, 0.14, f * 5.04, 0.05, 0.09]))
		_wav[i] = Synth.to_wav(b, 32000)
	var p: AudioStreamPlayer = null
	for q in _free:
		if not q.playing:
			p = q
	if p == null:
		p = AudioStreamPlayer.new()
		add_child(p)
		_free.append(p)
	p.stream = _wav[i]
	p.play()


func _key(i: int) -> Rect2:
	return Rect2(66 + i * 106, 250, 100, 290)


func paint(r: Rect2) -> void:
	var o := r.position
	draw_style_box(UI.style(Color("5a3420"), 24, 0.0, Color("3a2012"), 6), Rect2(o + Vector2(30, 34), Vector2(wide - 60, high - 60)))
	draw_style_box(UI.style(Color("f7efdb"), 8, 0.0), Rect2(o + Vector2(250, 58), Vector2(wide - 500, 140)))
	for i in 5:                                                           # the music: five lines, and a dot for every note
		draw_line(o + Vector2(270, 92 + i * 18), o + Vector2(wide - 270, 92 + i * 18), Color(0.2, 0.15, 0.1, 0.6), 2.0)
	for i in line.size():
		var x := 300.0 + i * minf(46.0, (wide - 600.0) / maxf(1.0, line.size() - 1))
		var done := i < at_ if stage in ["play", "good", "bad"] else i < said
		if stage == "listen" and not done:
			continue
		draw_circle(o + Vector2(x, 173 - int(line[i]) * 9), 10, (COLS[line[i]] if level < 3 or done else Color("6a6a6a")) if done or level < 3 and stage != "play" else Color(0.5, 0.5, 0.5, 0.5))
	for i in 4:
		draw_circle(o + Vector2(80 + i * 40, 120), 13, UI.RED if i < hearts else Color(0, 0, 0, 0.25))
	label(o + Vector2(wide - 145, 120), "%d / %d" % [mini(part + 1, parts()), parts()], 34, Color("f7efdb"), 160)
	for i in 8:
		var k := _key(i)
		var down: bool = _lit.has(i)
		draw_style_box(UI.style(Color("fffaf0") if not down else COLS[i].lightened(0.45), 10, 0.0, UI.INK, 3), Rect2(o + k.position + Vector2(0, 6 if down else 0), k.size))
		draw_style_box(UI.style(COLS[i], 8, 0.0), Rect2(o + k.position + Vector2(14, 214 + (6 if down else 0)), Vector2(72, 60)))
		label(o + k.position + Vector2(50, 244 + (6 if down else 0)), str(i + 1), 34, Color.WHITE, 72)
		label(o + k.position + Vector2(50, 186 + (6 if down else 0)), NAMES[i], 24, Color(UI.INK, 0.7), 72)
	for i: int in [0, 1, 3, 4, 5]:
		draw_style_box(UI.style(Color("1c1a1c"), 6, 0.0), Rect2(o + Vector2(66 + i * 106 + 74, 250), Vector2(58, 160)))
