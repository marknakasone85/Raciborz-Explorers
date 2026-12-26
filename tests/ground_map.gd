extends Node
## What the ground's painted with (--test=ground_map --box=x0,z0,x1,z1): # paved, o lawn or wood, H house, a street, . nothing; one letter a metre
var town: Node3D
func _ready() -> void:
	var b := str(Settings.arg("box")).split(",")
	for z in range(int(b[1]), int(b[3]) + 1):
		var l := "%6d " % z
		for x in range(int(b[0]), int(b[2]) + 1):
			var a: Color = town.pixel(0, x, z)
			var c: Color = town.pixel(1, x, z)
			l += "H" if town.pixel(3, x, z).r > 0.05 else ("a" if a.r > 0.4 else ("#" if a.g > 0.4 or a.b > 0.4 else ("o" if c.g > 0.3 else ".")))
		print(l)
	print("RESULT ALL GOOD")
	get_tree().quit()
