extends Node
## Every sound there is, is there; and the recordings really are recordings (--test=sounds --sound, --audio-driver Dummy before the --, no window)
var town: Node3D
func _ready() -> void:
	Sfx.prepare()
	var S := Sfx.Sounds
	var bad := 0
	for i in 200:
		await get_tree().create_timer(0.2).timeout
		if S.LIST.keys().all(func(k: String) -> bool: return range(int(Sfx._many.get(k, 0))).all(func(v: int) -> bool: return Sfx._have.has("%s%d" % [k, v]))):
			break
	for k: String in S.LIST:
		if k in S.OPTIONAL:
			continue
		for v in Sfx._many[k]:
			var w: AudioStream = Sfx._have.get("%s%d" % [k, v])
			if w == null or w.get_length() < 0.05:
				bad += 1
				print("BAD  %s%d isn't there" % [k, v])
			elif k in S.RECORDED and not ResourceLoader.exists("res://data/sounds/%s_%d.%s" % [k, v, "mp3" if k in S.MP3 else "wav"]):
				bad += 1
				print("BAD  %s%d should be a recording" % [k, v])
			elif k in S.LOOPS and w is AudioStreamMP3 and not w.loop:
				bad += 1
				print("BAD  %s doesn't go round" % k)
	town.life.minute = 719.7
	for i in 30:                                                    # noon by the church, birds in the park
		await get_tree().create_timer(0.1).timeout
	for k: String in ["birds", "cafe", "steam", "wind", "water"]:
		Sfx.hum(k, 0.8)
	Sfx.at("peal", town.walker.global_position)
	Sfx.near("peal", -9.0)
	Sfx.loop("steam", true, -6.0)
	await get_tree().create_timer(1.0).timeout
	Sfx.loop("steam", false)
	print("ok   %d sounds, %d kinds of them recorded" % [S.LIST.size(), S.RECORDED.size()])
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad))
	get_tree().quit()
