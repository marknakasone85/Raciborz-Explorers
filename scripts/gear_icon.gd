extends Control
## A small picture of each thing in gear.gd, drawn
const UI := preload("res://scripts/ui.gd")
var id := ""


func _draw() -> void:
	var c := size * 0.5
	var ink := UI.INK
	match id:
		"camera":
			draw_style_box(UI.style(Color("4a4f5c"), 10, 0.0, ink, 3), Rect2(c + Vector2(-42, -20), Vector2(84, 52)))
			draw_style_box(UI.style(Color("4a4f5c"), 6, 0.0, ink, 3), Rect2(c + Vector2(-16, -34), Vector2(32, 18)))
			draw_circle(c + Vector2(0, 6), 21, Color("d9dde4"))
			draw_circle(c + Vector2(0, 6), 15, Color("20324a"))
			draw_circle(c + Vector2(-5, 1), 4, Color.WHITE)
			draw_circle(c + Vector2(30, -10), 4, UI.RED)
		"rod":
			draw_polyline(PackedVector2Array([c + Vector2(-44, 38), c + Vector2(-10, 0), c + Vector2(22, -30), c + Vector2(44, -38)]), Color("8a5a2e"), 6.0, true)
			draw_line(c + Vector2(-44, 38), c + Vector2(-26, 18), Color("d9a25c"), 12.0)
			draw_circle(c + Vector2(-20, 18), 9, Color("7a7f88"))
			draw_line(c + Vector2(44, -38), c + Vector2(44, 14), Color(0.3, 0.3, 0.35), 1.5)
			draw_circle(c + Vector2(44, 18), 6, UI.RED)
			draw_arc(c + Vector2(44, 18), 6, 0, PI, 12, Color.WHITE, 5.0)
		"net":
			draw_line(c + Vector2(-44, 40), c + Vector2(4, 0), Color("8a5a2e"), 7.0)
			var p := PackedVector2Array()
			for i in 25:
				p.append(c + Vector2(20, -12) + Vector2(cos(TAU * i / 24.0) * 24, sin(TAU * i / 24.0) * 16).rotated(-0.7))
			draw_colored_polygon(p, Color(0.55, 0.75, 0.62, 0.45))
			for i in 5:
				draw_line(p[i * 2 + 1], p[23 - i * 2], Color("3c7a58"), 1.5)
				draw_line(p[(i * 2 + 7) % 24], p[(29 - i * 2) % 24], Color("3c7a58"), 1.5)
			draw_polyline(p, Color("7a7f88"), 5.0, true)
		"box":
			draw_style_box(UI.style(Color("3a8a5c"), 8, 0.0, ink, 3), Rect2(c + Vector2(-42, -12), Vector2(84, 42)))
			draw_style_box(UI.style(Color("56a878"), 8, 0.0, ink, 3), Rect2(c + Vector2(-42, -28), Vector2(84, 20)))
			draw_arc(c + Vector2(0, -28), 14, PI, TAU, 16, ink, 4.0)
			draw_polyline(PackedVector2Array([c + Vector2(-28, 14), c + Vector2(-20, 6), c + Vector2(-12, 14), c + Vector2(-4, 8)]), Color("e08a78"), 6.0, true)
			for i in 3:
				draw_circle(c + Vector2(12 + i * 10, 12 - (i % 2) * 6), 6, Color("ffd84a"))
		"spoon":
			var p := PackedVector2Array()
			for i in 25:
				p.append(c + Vector2(cos(TAU * i / 24.0) * 32, sin(TAU * i / 24.0) * 13).rotated(-0.5))
			draw_colored_polygon(p, Color("c9d2dc"))
			draw_polyline(p, ink, 3.0, true)
			draw_line(c + Vector2(-18, 6), c + Vector2(14, -12), Color.WHITE, 4.0)
			draw_arc(c + Vector2(-38, 26), 9, -1.2, 2.6, 14, ink, 4.0)
			draw_circle(c + Vector2(26, -14), 4, UI.RED)
		"twister":
			draw_circle(c + Vector2(30, -12), 9, Color("7a7f88"))
			draw_polyline(PackedVector2Array([c + Vector2(24, -8), c + Vector2(0, 2), c + Vector2(-18, 8)]), Color("9ad13c"), 14.0, true)
			draw_polyline(PackedVector2Array([c + Vector2(-18, 8), c + Vector2(-32, 0), c + Vector2(-42, 10), c + Vector2(-34, 22), c + Vector2(-26, 18)]), Color("9ad13c"), 6.0, true)
			draw_arc(c + Vector2(8, -14), 10, PI, TAU + 0.8, 14, ink, 4.0)
		"rucksack":
			draw_style_box(UI.style(Color("c4632f"), 20, 0.0, ink, 3), Rect2(c + Vector2(-32, -36), Vector2(64, 76)))
			draw_style_box(UI.style(Color("e08a4a"), 10, 0.0, ink, 3), Rect2(c + Vector2(-22, 4), Vector2(44, 28)))
			draw_line(c + Vector2(-22, -8), c + Vector2(22, -8), ink, 3.0)
			draw_arc(c + Vector2(0, -36), 10, PI, TAU, 14, ink, 4.0)
