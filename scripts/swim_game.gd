extends "res://scripts/pool_game.gd"
## The swimming race in the two lanes (asked): left arm, right arm, in the rhythm of the ball that swings; and don't forget to breathe (Space). 25 metres, or there and back.

const BEAT := [0.0, 0.80, 0.72, 0.64]
const RIVAL := [0.0, 0.98, 1.10, 1.22]
const NAMES := ["", "Kuba", "Ola", "Pan Tomek"]
const FROM := -22.8
const TO := -46.2
var x := FROM
var v := 0.0
var way := -1.0                          # west first
var legs := 1                            # lengths still to swim
var breath := 100.0
var clock := -3.0
var other_x := FROM
var other_way := -1.0
var other_legs := 1
var other_t := 0.0
var _turn := 0.0
var _beat_n := -1                        # the last beat that's been used
var _mark := ""
var _mark_t := 0.0
var _breathing := 0.0
var _arm_t := [9.0, 9.0]
var _him: Node3D
var _own: Node3D


func begin() -> void:
	legs = 1 if level == 1 else 2
	other_legs = legs
	leave = Vector3(-20.6, lido.Y, -670.0)
	leave_way = PI * 0.5
	_own = Folk.new()                                              # your own arms
	_own.setup("today", 41)
	_own.hold("")
	Summer.wear(_own, Color(0.80, 0.60, 0.48), Color(0.10, 0.30, 0.56), false, "bare")
	put(_own)
	Summer.still(_own)
	_own._head.visible = false
	_own._torso.visible = false
	_him = Folk.new()                                              # who swims beside you
	_him.setup("today_w" if level == 2 else "today", [0, 34, 52, 47][level])
	_him.hold("")
	Summer.wear(_him, [Color.WHITE, Color.WHITE, Color(0.90, 0.32, 0.46), Color.WHITE][level], [Color.WHITE, Color(0.20, 0.50, 0.34), Color.WHITE, Color(0.86, 0.12, 0.10)][level], level == 2, "suit" if level == 2 else "bare")
	if level != 2:
		Summer.cap(_him, [Color.WHITE, Color(0.20, 0.55, 0.34), Color.WHITE, Color(0.88, 0.14, 0.12)][level])
	put(_him)
	Summer.still(_him)
	_place(0.0)


func beat() -> float:
	return BEAT[level]


func _process(dt: float) -> void:
	if over:
		return
	var was := clock
	clock += dt
	if clock < 0.0:
		if int(was) != int(clock) or was == -3.0:
			Sfx.near("tick")
	elif was < 0.0:
		Sfx.near("whistle")
		say("Go!", "Start!", 0.8)
		v = 1.7
		other_t = 0.0
	if clock >= 0.0:
		_turn = maxf(0.0, _turn - dt)
		_breathing = maxf(0.0, _breathing - dt)
		if _breathing > 0.0:
			breath = minf(100.0, breath + dt * 75.0)
		v = maxf(0.0, v - (0.42 * v * v + 0.10) * dt)
		if _turn <= 0.0:
			x += way * v * dt
		if (x <= TO and way < 0.0) or (x >= FROM and way > 0.0):
			legs -= 1
			x = clampf(x, TO, FROM)
			if legs <= 0:
				_end()
				return
			way = -way
			_turn = 0.55
			v = 1.9
			Sfx.near("splash")
			say("And back!", "I z powrotem!", 1.0)
		if other_legs > 0:
			other_t += dt
			other_x += other_way * RIVAL[level] * (1.0 + 0.08 * sin(other_t * 0.9)) * dt
			if (other_x <= TO and other_way < 0.0) or (other_x >= FROM and other_way > 0.0):
				other_legs -= 1
				other_x = clampf(other_x, TO, FROM)
				other_way = -other_way
	_place(dt)
	queue_redraw()


func _place(dt: float) -> void:
	var t := maxf(0.0, clock)
	var face := PI * 0.5 if way < 0.0 else -PI * 0.5
	if _turn > 0.0:
		face += PI * _turn / 0.55
	var roll := 0.10 * sin(t / beat() * PI) if clock > 0.0 else 0.0
	cam.global_position = Vector3(x, lido.W + 0.34 + 0.03 * sin(t * 3.0) + (0.10 if _breathing > 0.0 else 0.0), -670.75)
	cam.global_rotation = Vector3(-0.10, face, roll)
	var d := Vector3(-sin(face), 0, -cos(face))
	_own.global_position = Vector3(x, lido.W + 0.07, -670.75) - d * 1.10
	_own.rotation = Vector3(-PI * 0.5, face, 0)
	_own.rotation_order = EULER_ORDER_YXZ
	for i in 2:                                                      # an arm comes over, lies ahead, pulls through
		_arm_t[i] += dt
		var a: float = clampf(_arm_t[i] / 1.0, 0.0, 1.0)
		Summer.arm(_own, 1 - i, -PI * smoothstep(0.0, 0.42, a) if a < 0.5 else PI * (1.0 - smoothstep(0.62, 1.0, a)))
		_own._leg[i].rotation.x = 0.2 * sin(t * 9.0 + PI * i)
	var way_ := Vector3(other_way, 0, 0)
	Summer.crawl(_him, other_t * 4.0 if other_legs > 0 else 0.0)
	_him.rotation_order = EULER_ORDER_YXZ
	_him.rotation = Vector3(-PI * 0.5, PI * 0.5 if other_way < 0.0 else -PI * 0.5, 0)
	_him.global_position = Vector3(other_x, lido.W - 0.05 + 0.02 * sin(other_t * 4.0), -668.2) - way_ * 1.36


## An arm: 0 left, 1 right
func stroke(side: int) -> void:
	if clock < 0.0 or over:
		return
	var n := roundi(clock / beat())
	var off := absf(clock - n * beat())
	_arm_t[side] = 0.0
	var weak := 0.5 if breath < 12.0 else 1.0
	if n == _beat_n or n % 2 != side:
		breath = maxf(0.0, breath - 7.0)
		v += 0.04
		_note("Wait for the ball", "Poczekaj na kulkę")
		return
	_beat_n = n
	breath = maxf(0.0, breath - 5.0)
	if off < beat() * 0.17:
		v += 0.68 * beat() / 0.72 * weak
		_note("Good!", "Dobrze!")
	elif off < beat() * 0.36:
		v += 0.42 * beat() / 0.72 * weak
		_note("Nearly", "Prawie")
	else:
		v += 0.12 * weak
	Sfx.near("splash", -16.0)
	if weak < 1.0:
		say("Breathe! Space!", "Oddychaj! Spacja!", 0.9)


func _note(en: String, pl: String) -> void:
	_mark = Words.two(en, pl)
	_mark_t = 0.5


func breathe() -> void:
	if clock >= 0.0 and _breathing <= 0.0:
		_breathing = 0.65


func _input(e: InputEvent) -> void:
	if over:
		return
	for q: Array in [[[KEY_A, KEY_LEFT], 0], [[KEY_D, KEY_RIGHT], 1], [[KEY_SPACE], 2]]:
		if pressed(e, q[0]):
			get_viewport().set_input_as_handled()
			if q[1] == 2:
				breathe()
			else:
				stroke(q[1])


func _end() -> void:
	var win := other_legs > 0
	var secs := ("%.1f" % clock)
	var ahead := absf(other_x - x) if other_legs == 1 else 25.0
	finish(["First at the wall!", "Pierwsze miejsce!"] if win else ["%s was first" % NAMES[level], "Tym razem wygrywa %s" % NAMES[level]], ["%s seconds, %d metres ahead of %s." % [secs, int(ahead), NAMES[level]], "Czas: %s s. Przewaga: %d m." % [secs.replace(".", ","), int(ahead)]] if win else ["Press each arm when the ball reaches it, and breathe before you run out.", "Naciskaj wtedy, gdy kulka dotknie brzegu, i oddychaj, zanim zabraknie ci tchu."], win, "tomek", [6, 8, 10][level - 1])


func _draw() -> void:
	if over:
		return
	var f := get_theme_default_font()
	if clock < 0.0:
		big(str(int(ceilf(-clock))), size.y * 0.40, 120, UI.GOLD)
	var c := Vector2(size.x * 0.5, size.y - 150)                       # the ball swings from arm to arm
	draw_style_box(UI.style(Color(UI.INK, 0.75), 40, 0.0), Rect2(c - Vector2(270, 40), Vector2(540, 80)))
	var t := maxf(0.0, clock) / beat()
	for s: float in [-1.0, 1.0]:
		var hot := absf(t - roundf(t)) < 0.17 and (int(roundf(t)) % 2 == 0) == (s < 0.0)
		draw_circle(c + Vector2(s * 225, 0), 36, Color("5fe08a") if hot else Color(1, 1, 1, 0.25))
		draw_string(f, c + Vector2(s * 225 - 40, 11), "A" if s < 0.0 else "D", HORIZONTAL_ALIGNMENT_CENTER, 80, 32, UI.INK if hot else Color.WHITE)
	draw_circle(c + Vector2(-225 * cos(t * PI), 0), 20, UI.GOLD)
	_mark_t -= get_process_delta_time()
	if _mark_t > 0.0:
		big(_mark, c.y - 58, 34, UI.GOLD)
	var b := Vector2(40, size.y - 200)                                   # breath
	draw_string_outline(f, b, Words.two("Breath", "Oddech"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UI.INK)
	draw_string(f, b, Words.two("Breath", "Oddech"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_style_box(UI.style(Color(UI.INK, 0.75), 12, 0.0), Rect2(b + Vector2(0, 12), Vector2(260, 30)))
	if breath > 2.0:
		draw_style_box(UI.style(Color(0.35, 0.75, 1.0) if breath > 30.0 else Color(1.0, 0.35, 0.25), 9, 0.0), Rect2(b + Vector2(5, 17), Vector2(maxf(18.0, 250.0 * breath / 100.0), 20)))
	var all := 23.4 * (1 if level == 1 else 2)
	for q: Array in [[_gone(other_x, other_way, other_legs), Color(0.92, 0.36, 0.50), NAMES[level]], [_gone(x, way, legs), UI.GOLD, Words.two("You", "Ty")]]:
		var px: float = size.x * 0.5 - 320 + 640 * clampf(q[0] / all, 0.0, 1.0)
		if q[1] != UI.GOLD:
			draw_style_box(UI.style(Color(UI.INK, 0.6), 8, 0.0), Rect2(size.x * 0.5 - 320, 72, 640, 12))
		draw_circle(Vector2(px, 78), 14, q[1])
		draw_string_outline(f, Vector2(px - 60, 52 if q[1] == UI.GOLD else 118), q[2], HORIZONTAL_ALIGNMENT_CENTER, 120, 20, 6, UI.INK)
		draw_string(f, Vector2(px - 60, 52 if q[1] == UI.GOLD else 118), q[2], HORIZONTAL_ALIGNMENT_CENTER, 120, 20, Color.WHITE)
	_draw_say(get_process_delta_time())
	keys_line([[["A", "D"], Words.two("Left arm, right arm", "Lewa ręka, prawa ręka")], [["Space"], Words.two("Breathe", "Oddech")], [["Esc"], Words.two("Leave", "Wyjdź")]])


func _gone(at_: float, w: float, left: int) -> float:
	var done := (1 if level == 1 else 2) - left
	return done * 23.4 + (absf(at_ - FROM) if w < 0.0 else absf(at_ - TO)) if left > 0 else 99.0
