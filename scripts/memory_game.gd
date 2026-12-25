extends "res://scripts/puzzle.gd"
## The owls that hoot (the science centre): they light up and sound one after another, and you repeat it. One more each time: up to 4, 6 and 8; on the third level you repeat it backwards.

const UPTO := [0, 4, 6, 6]
const COLS := [Color("e2453c"), Color("3e7cb1"), Color("2f9e57"), Color("ffc93c"), Color("9b59b6"), Color("e67e22")]
const NOTE := [60, 64, 67, 72, 76, 79]
var row: Array = []
var say_i := -1                           # which one it's saying
var say_t := 0.0
var mine := 0                             # how many you've repeated
var lit := -1
var lit_t := 0.0
var shaky := 0.0
var lives := 3
var _hit := -1                            # the last one you got right, and when
var _hit_t := 0.0
var _ear: AudioStreamPlayer
var _notes := {}


func fresh() -> void:
	id = "ex:memory"
	free_tips = true
	task = [["", ""], ["Watch, listen, then click the owls in the same order.", "Patrz i słuchaj, a potem klikaj sowy w tej samej kolejności."], ["The same, but longer: up to six.", "Tak samo, ale dłużej: aż do sześciu."], ["Now repeat it BACKWARDS: the last one first!", "Teraz powtórz OD KOŃCA: najpierw ostatnia!"]][level]
	row = []
	lives = 3
	_more()


func _more() -> void:
	var k := rng.randi() % 6
	while not row.is_empty() and k == row[-1]:
		k = rng.randi() % 6
	row.append(k)
	_tell()


func _tell() -> void:
	say_i = 0
	say_t = 0.8
	mine = 0


func _spot(i: int) -> Vector2:
	return Vector2(wide * (0.2 + 0.3 * (i % 3)), 185 + 245 * (i / 3))


func _light(i: int, secs: float) -> void:
	lit = i
	lit_t = secs
	if not Sfx.on:
		return
	if _ear == null:
		_ear = AudioStreamPlayer.new()
		add_child(_ear)
	if not _notes.has(i):
		_notes[i] = preload("res://scripts/audio/music.gd").accordion(NOTE[i], 0.42)
	_ear.stream = _notes[i]
	_ear.play()


func click(p: Vector2, _right: bool) -> void:
	for i in 6:
		if _spot(i).distance_to(p) < 100.0:
			press(i)
			return


func wanted() -> int:
	return row[mine] if level < 3 else row[row.size() - 1 - mine]


func press(i: int) -> void:
	if say_i >= 0:
		return
	if i == _hit and t - _hit_t < 0.35 and i != wanted():          # (a double click: the same owl never comes twice running)
		return
	if i == wanted():
		_hit = i
		_hit_t = t
		_light(i, 0.3)
		mine += 1
		if mine >= row.size():
			if row.size() >= UPTO[level]:
				win(["What a memory!", "Co za pamięć!"], [["", ""], ["Your head remembers best in little groups. Try saying the colours to yourself: red-blue, green-red.", "Głowa najlepiej pamięta małymi porcjami. Spróbuj mówić sobie kolory: czerwony-niebieski, zielony-czerwony."], ["While you sleep, your brain goes over what you've learnt during the day.", "Gdy śpisz, mózg powtarza to, czego uczysz się w ciągu dnia."], ["Owls turn their heads almost right round, because their eyes can't move.", "Sowy obracają głowę prawie dookoła, bo ich oczy nie mogą się poruszać."]][level])
			else:
				Sfx.near("coin", -6.0)
				_more()
				say_t = 1.0
	else:
		lives -= 1
		shaky = 0.5
		Sfx.near("thunk")
		if lives <= 0:
			lose(["%d in a row" % (row.size() - 1), "Zapamiętane: %d" % (row.size() - 1)], ["Say the colours out loud while the owls light up. That helps!", "Mów kolory na głos, gdy sowy się zapalają. To pomaga!"])
		else:
			_tell()


func tip() -> void:                                                # says it again
	if say_i < 0:
		_tell()


func step(dt: float) -> void:
	lit_t -= dt
	shaky = maxf(0.0, shaky - dt)
	if lit_t <= 0.0:
		lit = -1
	if say_i >= 0:
		say_t -= dt
		if say_t <= 0.0:
			if say_i >= row.size():
				say_i = -1
				return
			_light(row[say_i], 0.42)
			say_t = 0.62
			say_i += 1
			if say_i >= row.size():
				say_t = 0.5


func paint(r: Rect2) -> void:
	var a := r.position + Vector2(sin(shaky * 60.0) * 9.0 * shaky, 0)
	for i in 6:
		var c := a + _spot(i)
		var on := lit == i
		var col: Color = COLS[i]
		if on:
			draw_circle(c, 112, Color(col, 0.40))
		var b := col.lightened(0.35) if on else col.darkened(0.12)
		draw_circle(c + Vector2(0, 18), 76, b)                         # an owl: body, ears, eyes, beak
		draw_circle(c - Vector2(0, 32), 66, b)
		for s: float in [-1.0, 1.0]:
			draw_colored_polygon(PackedVector2Array([c + Vector2(s * 60, -52), c + Vector2(s * 54, -112), c + Vector2(s * 20, -90)]), b)
			draw_circle(c + Vector2(s * 27, -36), 27, Color(1, 1, 1))
			draw_circle(c + Vector2(s * 27, -36), 15 if not on else 20, Color(0.10, 0.10, 0.14))
			draw_circle(c + Vector2(s * 27 + 5, -42), 5, Color(1, 1, 1))
			draw_arc(c + Vector2(s * 70, 20), 44, PI * 0.5 - s * 1.2, PI * 0.5 + s * 0.9, 14, col.darkened(0.4), 5.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -18), c + Vector2(9, -18), c + Vector2(0, 6)]), Color("f39c12"))
		for k in 3:
			draw_arc(c + Vector2((k - 1) * 26, 44), 13, 0.2, PI - 0.2, 8, col.darkened(0.35), 4.0, true)
	label(a + Vector2(wide * 0.5, 34), Words.two("Watch!", "Patrz!") if say_i >= 0 else Words.two("Your turn: %d of %d" % [mine, row.size()], "Teraz ty: %d z %d" % [mine, row.size()]), 28, UI.SKY if say_i >= 0 else UI.GREEN, 500)
	label(a + Vector2(wide - 110, 34), "♥".repeat(lives), 32, UI.RED, 200)
