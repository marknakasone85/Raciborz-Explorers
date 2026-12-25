extends Control
## The small map in the corner: the real streets, houses, water and woods round you, the way you're facing at the top. The gold star is where you're being shown the way to, green dots are shops,
## the red house is yours, blue dots are people to talk to, small red ones bicycles.

const NEAR := 85.0               # metres from the middle to the edge
var town: Node3D
var _face := ColorRect.new()
var _mat := ShaderMaterial.new()
var _font: Font

const PAINT := "shader_type canvas_item;
uniform sampler2D p0 : filter_linear; uniform sampler2D p1 : filter_linear; uniform sampler2D p2 : filter_linear;
uniform sampler2D solid : filter_linear; uniform sampler2D water : filter_linear;
uniform bool old = false; uniform bool woods = false; uniform vec2 at; uniform float turn; uniform float reach; uniform float half_size; uniform float snow = 0.0; uniform bool flat_ = false;
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float r = length(q);
	vec2 d = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * q * reach;
	vec2 uv = (at + d) / (half_size * 2.0) + 0.5;
	vec3 a = texture(p0, uv).rgb; vec4 aa = texture(p0, uv);
	vec3 c = mix(vec3(0.33, 0.42, 0.25), vec3(0.72, 0.75, 0.80), snow);
	if (old) {
		c = mix(c, vec3(0.62, 0.56, 0.34), aa.b * (1.0 - snow)); c = mix(c, vec3(0.17, 0.27, 0.15), woods ? aa.a : 0.0);
		c = mix(c, vec3(0.74, 0.66, 0.50), smoothstep(0.25, 0.6, aa.r));
	} else {
		vec3 b = texture(p1, uv).rgb, e = texture(p2, uv).rgb;
		c = mix(c, vec3(0.62, 0.56, 0.34), b.g * (1.0 - snow)); c = mix(c, vec3(0.17, 0.27, 0.15), b.b); c = mix(c, vec3(0.52, 0.50, 0.45), e.g * 0.7);
		c = mix(c, vec3(0.80, 0.78, 0.72), max(b.r * 0.8, max(smoothstep(0.2, 0.6, a.r), smoothstep(0.2, 0.6, a.g)))); c = mix(c, vec3(0.72, 0.62, 0.46), a.b); c = mix(c, vec3(0.30, 0.22, 0.20), e.b);
	}
	c = mix(c, vec3(0.24, 0.42, 0.62), smoothstep(0.3, 0.6, texture(water, uv).r));
	c = mix(c, vec3(0.36, 0.20, 0.16), smoothstep(0.3, 0.6, texture(solid, uv).r) * (1.0 - smoothstep(0.3, 0.6, texture(water, uv).r)));          // (the sea on the made-up maps is \"solid\" too: nobody walks there)
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) c = vec3(0.12);
	float ring = smoothstep(0.955, 0.965, r);
	COLOR = flat_ ? vec4(c, 1.0) : vec4(mix(c, vec3(0.93, 0.90, 0.82), ring), (1.0 - smoothstep(0.985, 1.0, r)) * 0.93);          // (flat: the whole map, square, for atlas.gd)
}"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = get_theme_default_font()
	var sh := Shader.new()
	sh.code = PAINT
	_mat.shader = sh
	_face.material = _mat
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.show_behind_parent = true
	add_child(_face)
	_mat.set_shader_parameter("half_size", town.half)
	var tex: Array = town.map_pictures()
	for i in tex.size():
		_mat.set_shader_parameter(["p0", "p1", "p2", "solid", "water"][i], tex[i])
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_right = -28.0
	offset_left = -28.0 - 210.0
	offset_top = 78.0
	offset_bottom = 78.0 + 210.0
	_face.size = Vector2(210, 210)


func _process(_dt: float) -> void:
	var w: Node3D = town.walker
	_mat.set_shader_parameter("at", Vector2(w.global_position.x, w.global_position.z))
	_mat.set_shader_parameter("turn", _turn())
	_mat.set_shader_parameter("reach", NEAR)
	_mat.set_shader_parameter("snow", 1.0 if town.season == "winter" else 0.0)
	queue_redraw()


func _turn() -> float:
	return -town.walker.cam.global_rotation.y


func _to(p: Vector3) -> Vector2:
	var d := Vector2(p.x - town.walker.global_position.x, p.z - town.walker.global_position.z).rotated(-_turn())
	return size * 0.5 + d / NEAR * size.x * 0.5


func _in(q: Vector2) -> bool:
	return q.distance_to(size * 0.5) < size.x * 0.5 - 7.0


func _dot(p: Vector3, r: float, c: Color) -> void:
	var q := _to(p)
	if _in(q):
		draw_circle(q, r + 1.6, Color(0.08, 0.09, 0.16))
		draw_circle(q, r, c)


func _draw() -> void:
	var mid := size * 0.5
	if town.arboretum and town.arboretum.known:          # the maze, once you've been up on the platform
		for h: Array in town.arboretum.plan()["walls"]:
			var a := _to(Vector3(h[0].x, 0, h[0].y))
			var b := _to(Vector3(h[1].x, 0, h[1].y))
			if _in(a) and _in(b):
				draw_line(a, b, Color(0.05, 0.16, 0.04), 1.8, true)
	var way: Array = town.life.trail                       # the golden trail
	for i in way.size() - 1:
		var a := _to(way[i])
		var b := _to(way[i + 1])
		var q := Geometry2D.segment_intersects_circle(a, b, mid, size.x * 0.5 - 7.0)
		if not _in(a) and not _in(b) and q < 0.0:
			continue
		if not _in(a) and q >= 0.0:
			a = a.lerp(b, q)
		if not _in(b):
			var r := Geometry2D.segment_intersects_circle(b, a, mid, size.x * 0.5 - 7.0)
			b = b.lerp(a, maxf(0.0, r))
		draw_line(a, b, Color(0.25, 0.14, 0.0), 6.0, true)
		draw_line(a, b, Color(1.0, 0.78, 0.18), 3.4, true)
	for s: Array in town.head["stops"]:
		var q := _to(Vector3(s[1], 0, s[2]))
		if _in(q):
			draw_rect(Rect2(q - Vector2.ONE * 5.0, Vector2.ONE * 10.0), Color(0.08, 0.09, 0.16))
			draw_rect(Rect2(q - Vector2.ONE * 3.6, Vector2.ONE * 7.2), Color(0.25, 0.45, 0.95))
	for s: Array in town.bikes.stands():
		_dot(s[1], 3.4, Color(0.90, 0.25, 0.22))
	if town.rooms:
		for k: String in town.life.Foods.SHOPS.keys() + ["photo"]:
			_dot(town.life.shop_at(k), 4.5, Color(0.24, 0.72, 0.36))
	for who: String in town.life.folk:
		_dot(town.life.folk[who].global_position, 4.5, Color(0.36, 0.62, 1.0))
	if town.flat:
		var q := _to(town.flat.table())
		if not _in(q):
			q = mid + (q - mid).normalized() * (size.x * 0.5 - 12.0)
		draw_colored_polygon(PackedVector2Array([q + Vector2(-9, 9), q + Vector2(-9, -1), q + Vector2(-12, -1), q + Vector2(0, -12), q + Vector2(12, -1), q + Vector2(9, -1), q + Vector2(9, 9)]), Color(1, 1, 1))
		draw_colored_polygon(PackedVector2Array([q + Vector2(-7, 7), q + Vector2(-7, -2), q + Vector2(0, -9), q + Vector2(7, -2), q + Vector2(7, 7)]), Color(0.86, 0.16, 0.20))
	for id: int in town.together.people:
		_dot(town.together.people[id].global_position, 4.6, Color(1.0, 0.95, 0.25))
	if not town.life.guide.is_empty():
		var q := _to(town.life.guide[1])
		if not _in(q):
			q = mid + (q - mid).normalized() * (size.x * 0.5 - 10.0)
		_star(q, 10.0 + 1.6 * sin(Time.get_ticks_msec() * 0.006))
	draw_colored_polygon(PackedVector2Array([mid + Vector2(0, -11), mid + Vector2(8, 8), mid + Vector2(0, 4), mid + Vector2(-8, 8)]), Color(1, 1, 1))
	draw_polyline(PackedVector2Array([mid + Vector2(0, -11), mid + Vector2(8, 8), mid + Vector2(0, 4), mid + Vector2(-8, 8), mid + Vector2(0, -11)]), Color(0.05, 0.06, 0.12), 2.0, true)
	var n := mid + Vector2(0, -1).rotated(-_turn()) * (size.x * 0.5 - 12.0)
	draw_circle(n, 9.0, Color(0.05, 0.06, 0.12, 0.7))
	draw_string(_font, n + Vector2(-5, 5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1))


func _star(q: Vector2, r: float) -> void:
	for o: Array in [[r + 2.6, Color(0.10, 0.07, 0.0)], [r, Color(1.0, 0.80, 0.22)]]:
		var l := PackedVector2Array()
		for i in 10:
			l.append(q + Vector2.UP.rotated(TAU * i / 10.0) * (o[0] if i % 2 == 0 else o[0] * 0.48))
		draw_colored_polygon(l, o[1])
