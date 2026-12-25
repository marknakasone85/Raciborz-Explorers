extends Control
## The painted walls of the tomb in the museum: rows of signs (signs_game.gd's), the eye of Horus, a falcon, a cat, the key of life. Drawn once into a picture.
const Signs := preload("res://scripts/signs_game.gd")
var seed_ := 1


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("dcb878"))
	for i in 260:
		draw_circle(Vector2(fposmod(i * 197.3 + seed_ * 31, size.x), fposmod(i * 83.7, size.y)), 3.0 + i % 5, Color(0.70, 0.52, 0.28, 0.20))
	for y: float in [0.0, size.y - 34.0]:
		for i in int(size.x / 22.0) + 1:
			draw_rect(Rect2(i * 22.0, y, 20.0, 34.0), [Color("2f5f8f"), Color("e8e0c4"), Color("a8462c"), Color("e8e0c4")][i % 4])
	var ink := Color("3a2412")
	var x := 40.0
	var k := seed_
	while x < size.x - 60.0:
		k += 1
		if k % 3 == 0:                                       # a big figure
			var c := Vector2(x + 105.0, size.y * 0.54)
			match (k / 3) % 4:
				0: _eye(c, ink)
				1: _cat(c, ink)
				2: _ankh(c, ink)
				3: Signs.draw_sign(self, "M", c, 95.0)
			x += 220.0
		else:                                                  # a column of signs
			draw_line(Vector2(x, 60), Vector2(x, size.y - 60), ink, 3.0)
			for i in 6:
				Signs.draw_sign(self, Signs.LETTERS[absi(hash([k, i, seed_])) % Signs.LETTERS.length()], Vector2(x + 34.0, 92.0 + i * (size.y - 160.0) / 5.4), 24.0)
			draw_line(Vector2(x + 68.0, 60), Vector2(x + 68.0, size.y - 60), ink, 3.0)
			x += 76.0


func _eye(c: Vector2, ink: Color) -> void:
	var p := PackedVector2Array()
	for i in 21:
		p.append(c + Vector2(-90 + i * 9.0, -38.0 * sin(PI * i / 20.0)))
	for i in 21:
		p.append(c + Vector2(90 - i * 9.0, 26.0 * sin(PI * i / 20.0) + 0.01))
	draw_colored_polygon(p, Color("f3ecd8"))
	p.append(p[0])
	draw_polyline(p, ink, 8.0, true)
	draw_circle(c + Vector2(0, -6), 27, Color("2f5f8f"))
	draw_circle(c + Vector2(0, -6), 13, ink)
	draw_polyline(PackedVector2Array([c + Vector2(-96, -52), c + Vector2(-30, -84), c + Vector2(50, -74), c + Vector2(104, -34)]), ink, 12.0, true)
	draw_polyline(PackedVector2Array([c + Vector2(-20, 26), c + Vector2(-26, 96)]), ink, 11.0, true)
	draw_polyline(PackedVector2Array([c + Vector2(24, 24), c + Vector2(66, 88), c + Vector2(100, 84), c + Vector2(100, 58), c + Vector2(80, 60)]), ink, 10.0, true)


func _cat(c: Vector2, ink: Color) -> void:
	var p := PackedVector2Array([c + Vector2(-46, 100), c + Vector2(-58, 40), c + Vector2(-28, -20), c + Vector2(2, -46), c + Vector2(34, -20), c + Vector2(40, 30), c + Vector2(46, 100)])
	draw_colored_polygon(p, ink)
	draw_circle(c + Vector2(16, -66), 30, ink)
	for e: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(16 + e * 28, -74), c + Vector2(16 + e * 24, -118), c + Vector2(16 + e * 5, -90)]), ink)
	draw_circle(c + Vector2(26, -68), 5, Color("e8c25a"))
	draw_arc(c + Vector2(10, -30), 26, 0.3, PI - 0.3, 16, Color("e8c25a"), 8.0, true)
	draw_polyline(PackedVector2Array([c + Vector2(-44, 96), c + Vector2(-84, 92), c + Vector2(-96, 60)]), ink, 10.0, true)


func _ankh(c: Vector2, _ink: Color) -> void:
	var g := Color("b8862a")
	draw_arc(c + Vector2(0, -56), 34, 0, TAU, 40, g, 17.0, true)
	draw_line(c + Vector2(0, -20), c + Vector2(0, 104), g, 19.0)
	draw_line(c + Vector2(-56, 0), c + Vector2(56, 0), g, 19.0)
