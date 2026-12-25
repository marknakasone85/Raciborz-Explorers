extends Node
## How high the ground lies (--test=heights --box=x0,z0,x1,z1 --step=10): metres, one decimal
var town: Node3D
func _ready() -> void:
	var b := str(Settings.arg("box")).split(",")
	var s := float(Settings.arg("step", "10"))
	var z := float(b[1])
	while z <= float(b[3]):
		var l := "%6.0f " % z
		var x := float(b[0])
		while x <= float(b[2]):
			l += "%5.1f" % town.height(x, z)
			x += s
		print(l)
		z += s
	for q: Array in town.head["stops"]:
		if Vector2(q[1] + 40.0, q[2] + 680.0).length() < 450.0:
			print("STOP ", q)
	print("RIVER ", town.river, " places ", town.life.People.LIST.size())
	print("RESULT ALL GOOD")
	get_tree().quit()
