extends "res://scripts/pool_game.gd"
## The Sobieski Oak (reserve.gd): how many children, hand in hand, does it take to hug it? You guess, and then they come one after another. True: 690 cm round at breast height; a child of eight reaches about 1.25 m from fingertip to fingertip, so it's six (the last one only just).

const Playground := preload("res://scripts/playground.gd")
const MANY := 6
const ANSWERS := [3, 4, 5, 6]
var phase := "ask"                            # ask, come, told
var guess := -1
var kids: Array[Node3D] = []
var clock := 0.0
var _t := 0.0
var _o := Vector3.ZERO
var here_ := 0


func home() -> Node3D:
	return town.reserve


func begin() -> void:
	_o = lido.w(lido.OAK)
	leave = lido.w(lido.OAK + Vector2(-1.2, -6.2))
	leave_way = PI
	cam.fov = 60.0
	cam.near = 0.1
	_look()
	Sfx.read(Words.two("How many children, hand in hand, does it take to hug this oak?", "Ilu dzieci, trzymając się za ręce, obejmie ten dąb?"))


func answer(i: int) -> void:
	if phase != "ask" or clock < 0.5 or i < 0 or i >= ANSWERS.size():
		return
	guess = ANSWERS[i]
	phase = "come"
	clock = 0.0
	Sfx.near("tick")


func _child(i: int) -> void:
	var f := Folk.new()
	f.setup("today" if i % 2 == 0 else "today_w", [1, 2, 12, 3, 6, 7][i])
	f.hold("")
	Playground.small(f)
	Playground.dress(f, i, i % 2 == 1, int(town.life.Year.at(town.life.day)[0]) in [5, 6, 7, 8, 9])
	put(f)
	var a := -PI * 0.5 + 0.35 + TAU * i / MANY                                  # round the trunk, their faces to the bark
	var p := Vector2(_o.x, _o.z) + Vector2(cos(a), sin(a)) * 1.42
	f.global_position = Vector3(p.x, town.height(p.x, p.y) + 0.02, p.y)
	f.rotation.y = atan2(p.x - _o.x, p.y - _o.z)
	Summer.still(f)
	for s in 2:                                                                # arms out to both sides, a little forward
		var e := 1.0 if s == 0 else -1.0
		f._arm[s].rotation = Vector3(0.25, 0, e * 1.42)
		f._elbow[s].rotation = Vector3(0.35, 0, 0)
	Summer.bent(f)
	kids.append(f)
	Sfx.near("coin", -6.0)


func _look() -> void:
	var a := -PI * 0.5 + 0.55 * sin(_t * 0.16) + (0.0 if phase == "ask" else 0.5)
	var far := 8.6 if phase == "ask" else 6.4
	var p := _o + Vector3(cos(a) * far, 2.4 if phase == "ask" else 2.9, sin(a) * far)
	var want := Transform3D(Basis(), p).looking_at(_o + Vector3(0, 4.6 if phase == "ask" else 1.2, 0))
	cam.global_transform = want if _t < 0.05 else cam.global_transform.interpolate_with(want, 0.05)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	clock += dt
	if over:
		return
	_look()
	if phase == "come":
		if kids.size() < MANY and clock > 0.6 + kids.size() * 0.85:
			_child(kids.size())
		if kids.size() == MANY and clock > 0.6 + MANY * 0.85 + 1.1:
			phase = "told"
			var yes := guess == MANY
			var life: Node = town.life
			var got := 0
			if not life.told.has("oak") or not life.today.has("oak"):
				got = 4 if yes else 1
			life.today["oak"] = 1
			life.told["oak"] = int(life.told.get("oak", 0)) + 1
			life.money += got
			life.save()
			finish(["Six! Just right!", "Sześcioro! Zgadza się!"] if yes else ["Six of them!", "Aż sześcioro!"], ["Round its middle it's 690 centimetres, down at the ground 850. It's over 400 years old and as tall as a house of eleven floors. People say it was planted in honour of King Jan Sobieski, who passed this way to Vienna in 1683. Nobody knows for certain.",
				"Na wysokości piersi ma 690 centymetrów w obwodzie, a przy ziemi 850. Liczy ponad 400 lat i sięga tak wysoko jak dom o jedenastu piętrach. Podobno posadzono go na cześć króla Jana Sobieskiego, który w 1683 roku szedł tędy pod Wiedeń. Czy to prawda, nikt nie wie na pewno."], yes, "", 0)
	queue_redraw()


func _input(e: InputEvent) -> void:
	if over:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)
	elif e is InputEventMouseButton and e.pressed:
		for i in 4:
			if _spot(i).has_point(e.position):
				answer(i)
	elif pressed(e, [KEY_SPACE, KEY_F, KEY_ENTER]):
		get_viewport().set_input_as_handled()


func _spot(i: int) -> Rect2:
	return Rect2(size.x * 0.5 - 330 + i * 168, size.y - 150, 152, 92)


func _draw() -> void:
	if over:
		return
	if phase == "ask":
		big(Words.two("How many children, hand in hand, does it take to hug this oak?", "Ilu dzieci, trzymając się za ręce, obejmie ten dąb?"), 74, 36)
		for i in 4:
			var r := _spot(i)
			draw_style_box(UI.style(UI.SKY, 18, 0.0, Color.WHITE, 4), r)
			var f := get_theme_default_font()
			draw_string(f, r.position + Vector2(0, 64), str(ANSWERS[i]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 50, Color.WHITE)
			draw_string(f, r.position + Vector2(12, 24), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 0.8))
	else:
		big("%d" % kids.size(), 96, 80, UI.GOLD)
