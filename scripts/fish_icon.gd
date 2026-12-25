extends Control
## One fish for the fish book (fish_game.gd draws it); dark: only its shape, not caught yet
const Game := preload("res://scripts/fish_game.gd")
var kind := "roach"
var dark := false


func _draw() -> void:
	Game.draw_fish(self, kind, size * 0.5, 150.0, 1.0, 0.0, 0.12 if dark else 1.0)
