extends "res://scripts/puzzle.gd"
## Ping-pong in the yard behind the flats (asked), seen over your own bat: the mouse or A and D move it, and it hits by itself if it's where the ball comes. Where on the bat you take the ball decides where it goes;
## Space just before the hit is a smash. First to 5 (Kuba), 7 (Ola), 11 (Wiktoria, the school's champion), two points ahead.
const NAMES := ["Kuba", "Ola", "Wiktoria"]
const TO := [5, 7, 11]
const REACH := 0.25
const FLIGHT := [1.30, 1.08, 0.92]
const THEIRS := [0.62, 0.92, 1.22]          # how fast the other one moves
const SMASHES := [0.0, 0.10, 0.22]
var bat := 0.0
var foe := 0.0
var mine := 0
var theirs := 0
var dir := 0                               # 1: flying away from you, -1: towards you, 0: nobody's served yet
var from := 0.0
var to := 0.0
var u := 0.0
var secs := 1.3
var rally := 0
var longest := 0
var _wait := 0.0
var _smash := 0.0
var _hot := 0.0                            # just after a smash
var _said: Array = ["", ""]
var _said_t := 0.0
var _lean := 0.0                           # how far off the other one is this time
var _used_mouse := false
var _last_mouse := Vector2.ZERO
var friend := 0                            # somebody on the Wi-Fi across the table (together.gd): their computer says whether they got the ball
var first := true                          # who serves first
var _theirs := 0.0                         # where their bat is
var _sent := 9.0
var _quiet := 0.0
var ball := Vector3.ZERO                   # x, how high, how far


func fresh() -> void:
	id = "kuba" if friend == 0 else ""
	free_tips = true
	mine = 0
	theirs = 0
	rally = 0
	longest = 0
	bat = 0.0
	foe = 0.0
	task = ["%s: first to %d! Move the bat with the mouse or A and D. Space: a smash." % [foe_name(), TO[level - 1]], "%s: gramy do %d! Ruszaj rakietką myszką albo A i D. Spacja: ścięcie." % [foe_name(), TO[level - 1]]]
	_ready_to_serve()


func my_serve() -> bool:
	return (((mine + theirs) / 2) % 2 == 0) == first


func foe_name() -> String:
	return NAMES[level - 1] if friend == 0 else Net.player_name(friend)


## From the friend's computer. Their left is my right
func heard(what: String, q: Array) -> void:
	_quiet = 0.0
	match what:
		"bat":
			if q.size() == 1:
				_theirs = -clampf(q[0], -1.2, 1.2)
		"ball":
			if q.size() == 3 and not over:
				dir = -1
				from = -clampf(q[0], -1.3, 1.3)
				to = -clampf(q[1], -1.3, 1.3)
				secs = clampf(q[2], 0.3, 2.0)
				u = 0.0
				rally += 1
				longest = maxi(longest, rally)
				Sfx.near("pong" if Sfx.has("pong") else "tick", -4.0)
		"point":
			if q.size() == 1 and not over:
				if q[0] > 0.5:
					_point(true, "Your point!", "Punkt dla ciebie!")
				else:
					_point(false, "Out!", "Aut!")
		"bye":
			if not over:
				town.together.game = null
				hud.close()
				hud.tell("%s has gone from the table." % foe_name(), "%s odchodzi od stołu." % foe_name())


func _ready_to_serve() -> void:
	dir = 0
	_wait = 1.3
	_hot = 0.0
	rally = 0


func _say(en: String, pl: String) -> void:
	_said = [en, pl]
	_said_t = 1.3


func _fly(d: int, a: float, b: float, quick := 1.0) -> void:
	dir = d
	from = a
	to = b
	u = 0.0
	secs = FLIGHT[level - 1] * maxf(0.72, 1.0 - 0.018 * rally) * quick
	rally += 1
	longest = maxi(longest, rally)
	Sfx.near("pong" if Sfx.has("pong") else "tick", -4.0)
	if friend != 0 and d > 0:
		town.together.pong(friend, "ball", [a, b, secs])
	if d > 0:
		_lean = rng.randf_range(-1.0, 1.0) * [0.26, 0.19, 0.13][level - 1] * (1.0 + 0.055 * maxi(0, rally - 4))          # (in a long rally anybody gets careless)


func smash() -> void:
	if dir == 0 and my_serve() and _wait < 0.9:
		_serve()
	elif _smash <= 0.0:
		_smash = 0.55


func _serve() -> void:
	if my_serve():
		_fly(1, bat, rng.randf_range(-0.45, 0.45))
	else:
		_fly(-1, foe, rng.randf_range(-0.6, 0.6) * [0.6, 0.85, 1.0][level - 1])


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		smash()


func click(_p: Vector2, _right: bool) -> void:
	smash()


func tip() -> void:
	task = ["Take the ball with the left side of your bat, and it flies left. Aim where they aren't!", "Odbij lewą stroną rakietki, a piłka poleci w lewo. Celuj tam, gdzie nikogo nie ma!"]


func step(dt: float) -> void:
	_said_t -= dt
	_smash = maxf(0.0, _smash - dt)
	_hot = maxf(0.0, _hot - dt)
	if has_meta("bat"):                                                 # (a test's own hand)
		bat = move_toward(bat, get_meta("bat"), dt * 2.4)
	else:
		var m := get_local_mouse_position()
		if m.distance_to(_last_mouse) > 1.5:
			_used_mouse = true
		_last_mouse = m
		var k := float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		if k != 0.0:
			_used_mouse = false
			bat += k * dt * 2.3
		elif _used_mouse:
			bat = lerpf(bat, (m.x - board.position.x - wide * 0.5) / 360.0, minf(1.0, dt * 22.0))
	bat = clampf(bat, -1.15, 1.15)
	_sent += dt
	if friend != 0 and _sent > 0.08:
		_sent = 0.0
		town.together.pong(friend, "bat", [bat])
	if dir == 0:
		_wait -= dt
		foe = move_toward(foe, 0.0, dt)
		ball = Vector3((bat if my_serve() else foe), 0.16, 0.02 if my_serve() else 0.98)
		if friend != 0:
			foe = _theirs
			_quiet += dt
			if _quiet > 25.0:
				heard("bye", [])
		if _wait <= 0.0 and (not my_serve() and friend == 0 or my_serve() and (_wait < -4.0 or has_meta("bat"))):
			_serve()
		return
	var goal := (to + _lean) if dir > 0 else 0.0
	if friend != 0:
		foe = lerpf(foe, _theirs, minf(1.0, dt * 14.0))
		_quiet += dt
	else:
		foe = move_toward(foe, goal, dt * THEIRS[level - 1] * (1.0 if dir > 0 else 0.6))
	var before := u
	u += dt / secs
	if before < 0.74 and u >= 0.74:
		Sfx.near("thunk", -16.0)
	ball = Vector3(lerpf(from, to, u), high_(u), u if dir > 0 else 1.0 - u)
	if u < 1.0:
		return
	if friend != 0 and dir > 0:                                         # (it's with them now: their word on it is on its way)
		if u > 1.0 + 4.0 / secs:
			heard("bye", [])
		return
	if friend != 0 and dir < 0 and absf(to) > 1.02:
		town.together.pong(friend, "point", [0])
		_point(true, "Out! Your point!", "Aut! Punkt dla ciebie!")
		return
	if dir < 0:
		var d := (to - bat) / REACH
		if absf(d) > 1.0:
			if friend != 0:
				town.together.pong(friend, "point", [1])
			_point(false, "Missed!", "Pudło!")
			return
		var hard := _smash > 0.0 and _smash < 0.55 - 0.03
		_smash = 0.0
		var aim := d * 0.98 + rng.randf_range(-0.05, 0.05)
		if hard:
			_hot = 0.4
			Sfx.near("clap", -18.0)
			if absf(aim) > 0.90:
				_fly(1, to, signf(aim) * 1.25, 0.6)
				return
		_fly(1, to, clampf(aim, -0.92, 0.92), 0.62 if hard else 1.0)
	else:
		if absf(to) > 1.02:
			_point(false, "Out!", "Aut!")
			return
		if absf(foe - to) > REACH * 1.05:
			_point(true, "Your point!", "Punkt dla ciebie!")
			return
		var hard: Variant = rng.randf() < SMASHES[level - 1]
		var aim: float = clampf(-signf(bat) * rng.randf_range(0.1, 0.85) if rng.randf() < [0.35, 0.6, 0.8][level - 1] else rng.randf_range(-0.85, 0.85), -0.9, 0.9) * [0.72, 0.9, 1.0][level - 1]
		_fly(-1, to, aim, 0.78 if hard else 1.0)


func high_(k: float) -> float:                                         # over the net, one bounce, up again
	if k < 0.74:
		var a := k / 0.74
		return 0.20 * (1.0 - a) + 0.62 * a * (1.0 - a)
	var a := (k - 0.74) / 0.26
	return 0.62 * a * (1.0 - a) + 0.20 * a


func again() -> void:                                                # (not with a friend: it's their game too)
	if friend == 0:
		fresh()


func _sheet(title: Array, line: Array, good: bool) -> void:
	super(title, line, good)
	if friend != 0 and _page:
		var more: Node = _page.find_child("More", true, false)
		if more:
			more.visible = false


func _point(me: bool, en: String, pl: String) -> void:
	if me:
		mine += 1
		Sfx.near("coin", -6.0)
	else:
		theirs += 1
		Sfx.near("thunk", -6.0)
	_say(en, pl)
	var n: int = TO[level - 1]
	if maxi(mine, theirs) >= n and absi(mine - theirs) >= 2:
		var line: Variant = [["The longest rally: %d hits. In Poland it's called tenis stołowy, table tennis, and in every second yard there's a concrete table like this one." % longest, "Odbicia w najdłuższej wymianie: %d. Prawdziwa nazwa to tenis stołowy, a taki betonowy stół stoi prawie na każdym osiedlu." % longest],
			["The longest rally: %d hits. The ball weighs 2.7 grams: less than a sheet of paper." % longest, "Odbicia w najdłuższej wymianie: %d. Piłeczka waży 2,7 grama: mniej niż kartka papieru." % longest],
			["The longest rally: %d hits. A champion's ball spins more than a hundred times a second!" % longest, "Odbicia w najdłuższej wymianie: %d. Piłka mistrza kręci się ponad sto razy na sekundę!" % longest]][level - 1]
		if mine > theirs:
			if friend != 0:
				Sfx.near("clap")
			win(["You win %d : %d!" % [mine, theirs], "Wygrywasz %d : %d!" % [mine, theirs]], line)
		else:
			lose(["%s wins %d : %d" % [foe_name(), theirs, mine], "%s wygrywa %d : %d" % [foe_name(), theirs, mine]], ["Good game! Watch the ball, not the bat, and be where it's going to land.", "Dobra gra! Patrz na piłkę, nie na rakietkę, i czekaj tam, gdzie spadnie."])
		return
	_ready_to_serve()


## A point over the table on the screen: x across, y how high, z how far (0 you, 1 them)
func spot(x: float, y: float, z: float) -> Vector2:
	var k := 1.0 / (1.0 + z * 1.15)
	return board.position + Vector2(wide * 0.5 + x * 375.0 * k * 1.0, 118.0 + 400.0 * k - y * 330.0 * k)


func paint(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(8, 8), Vector2(wide - 16, 250)), Color("cfe6f2"))
	for i in 5:                                                         # the flats round the yard
		var x := 8 + i * 195.0
		var c: Color = [Color("e6d9a8"), Color("dcd0b8"), Color("e9dcb0"), Color("d9cbb5"), Color("e6d9a8")][i]
		draw_rect(Rect2(r.position + Vector2(x, 50), Vector2(188, 200)), c)
		for j in 12:
			draw_rect(Rect2(r.position + Vector2(x + 18 + (j % 4) * 42, 66 + (j / 4) * 56), Vector2(26, 32)), Color("5d7688"))
			if j % 4 == i % 4:
				draw_rect(Rect2(r.position + Vector2(x + 13 + (j % 4) * 42, 92 + (j / 4) * 56), Vector2(36, 15)), [Color("4e9a7a"), Color("c9634f")][(i + j) % 2])
	draw_rect(Rect2(r.position + Vector2(8, 250), Vector2(wide - 16, high - 258)), Color("b9b3a6"))
	_player(r)
	var q := [spot(-1, 0, 0), spot(1, 0, 0), spot(1, 0, 1), spot(-1, 0, 1)]
	draw_colored_polygon(PackedVector2Array([q[0] + Vector2(0, 26), q[1] + Vector2(0, 26), q[1], q[0]]), Color("8f8b82"))
	draw_colored_polygon(PackedVector2Array(q), Color("2f7a68"))
	for l: Array in [[q[0], q[1]], [q[1], q[2]], [q[2], q[3]], [q[3], q[0]], [spot(0, 0, 0), spot(0, 0, 1)]]:
		draw_line(l[0], l[1], Color(1, 1, 1, 0.9), 4.0, true)
	var over_net := ball.z > 0.5
	if over_net:
		_ball()
	var a := spot(-1.06, 0, 0.5)
	var b := spot(1.06, 0, 0.5)
	draw_rect(Rect2(a.x, a.y - 34, b.x - a.x, 34), Color(0.93, 0.95, 0.96, 0.55))
	for i in 25:
		draw_line(Vector2(lerpf(a.x, b.x, i / 24.0), a.y - 34), Vector2(lerpf(a.x, b.x, i / 24.0), a.y), Color(0.3, 0.35, 0.4, 0.35), 1.0)
	draw_line(a - Vector2(0, 34), b - Vector2(0, 34), Color.WHITE, 5.0)
	if not over_net:
		_ball()
	_bat(spot(bat, 0.13, 0.0) + Vector2(0, 12), 58.0, UI.RED if _smash <= 0.0 else UI.GOLD)
	for i in 2:
		var p := r.position + Vector2(60 if i == 0 else wide - 210, 22)
		draw_style_box(UI.style(UI.PAPER, 16, 0.0, UI.GOLD if my_serve() == (i == 0) else Color("8a6a43"), 4), Rect2(p, Vector2(150, 84)))
		label(p + Vector2(75, 20), Words.two("You", "Ty") if i == 0 else foe_name(), 20)
		label(p + Vector2(75, 54), str(mine if i == 0 else theirs), 42, UI.GREEN if i == 0 else UI.RED)
	if _said_t > 0.0:
		draw_style_box(UI.style(UI.PAPER, 16, 0.0, UI.GOLD, 4), Rect2(r.position + Vector2(wide * 0.5 - 150, 26), Vector2(300, 58)))
		label(r.position + Vector2(wide * 0.5, 54), Words.pick(_said), 28)
	elif dir == 0 and my_serve():
		label(r.position + Vector2(wide * 0.5, 40), Words.two("Your serve: Space or a click", "Twój serwis: spacja albo kliknięcie"), 24, UI.INK, 420)


func _ball() -> void:
	var k := 1.0 / (1.0 + ball.z * 1.15)
	if absf(ball.x) <= 1.05:
		draw_set_transform(spot(ball.x, 0.0, ball.z), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 13.0 * k, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2.ZERO)
	var p := spot(ball.x, ball.y, ball.z)
	if _hot > 0.0:
		draw_circle(p, 21.0 * k, Color(1.0, 0.7, 0.2, 0.5))
	draw_circle(p, 14.0 * k, Color("f7f3e6"))
	draw_circle(p + Vector2(-4, -4) * k, 5.0 * k, Color.WHITE)
	draw_arc(p, 14.0 * k, 0, TAU, 20, Color(0.3, 0.3, 0.3, 0.6), 1.5)


func _bat(p: Vector2, s: float, col: Color) -> void:
	draw_line(p + Vector2(0, s * 0.8), p + Vector2(0, s * 1.55), Color("a8753f"), s * 0.32)
	draw_set_transform(p, 0.0, Vector2(1.0, 0.95))
	draw_circle(Vector2.ZERO, s, UI.INK)
	draw_circle(Vector2.ZERO, s * 0.92, col)
	draw_circle(Vector2(-s * 0.25, -s * 0.3), s * 0.42, col.lightened(0.10))
	draw_set_transform(Vector2.ZERO)


func _player(r: Rect2) -> void:                                        # whoever's across the table, to the waist
	var p := spot(foe, 0.0, 1.0) + Vector2(-26, -10)
	var shirt: Color = [Color("3a78c2"), Color("d9566b"), Color("7a4fa8")][level - 1]
	var hair: Color = [Color("6b4a2c"), Color("c79a4a"), Color("2c2624")][level - 1]
	if level > 1:                                                       # a plait or a pony tail behind
		draw_line(p + Vector2(14, -152), p + Vector2(30 + 4 * sin(t * 5.0), -96), hair, 13.0)
	draw_style_box(UI.style(shirt, 20, 0.0, UI.INK, 3), Rect2(p + Vector2(-38, -108), Vector2(76, 118)))
	draw_line(p + Vector2(30, -88), p + Vector2(46, -44), shirt.darkened(0.12), 19.0)
	draw_line(p + Vector2(46, -44), spot(foe, 0.13, 1.0) + Vector2(0, 14), Color("eabf9a"), 13.0)
	draw_circle(p + Vector2(0, -138), 31, Color("eabf9a"))
	draw_arc(p + Vector2(0, -142), 27, PI * 1.02, TAU * 0.99, 20, hair, 15.0)
	for e: float in [-10.0, 10.0]:
		draw_circle(p + Vector2(e + clampf((ball.x - foe) * 8.0, -4, 4), -136), 3.4, UI.INK)
	draw_arc(p + Vector2(0, -128), 10, 0.3, PI - 0.3, 10, Color("a3483c"), 3.0)
	_bat(spot(foe, 0.13, 1.0), 25.0, Color("2b2b30"))
