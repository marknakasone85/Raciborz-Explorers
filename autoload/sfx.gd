extends Node
## Every sound: most are made in code on background threads the first time they're asked for, some are recordings (data/sounds: sounds_town.gd RECORDED).
##   Sfx.at("clang", place)    a sound somewhere in the town        Sfx.near("coin")    a sound with no place
##   Sfx.loop("wind", true)    starts or stops a loop with no place  Sfx.burn(node)      a crackling fire on a node

const Sounds := preload("res://scripts/audio/sounds_town.gd")
const Synth := preload("res://scripts/audio/synth.gd")

var on := true
var _have := {}                    # "clang0" -> AudioStreamWAV
var _asked := false
var _many := {}                    # how many there are of each
var _spoken: AudioStreamPlayer     # somebody from Racibórz, saying it
var _next_said: Array[String] = []
var _voices: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _loops := {}
var _mutex := Mutex.new()
var _jobs: Array[int] = []
var tunes: Node                    # the music: scripts/audio/tunes.gd
var _hums := {}                    # loop -> [player, how loud it should be, 0..1]
var _room: AudioEffectReverb


func _ready() -> void:
	on = (DisplayServer.get_name() != "headless" and not Settings.has_arg("shots") and not Settings.has_arg("test")) or Settings.has_arg("sound")          # (--sound: tests/sound.gd)
	for nm: String in ["World", "Music"]:                 # the town, with whatever room you're in round it; and the music
		var i := AudioServer.bus_count
		AudioServer.add_bus(i)
		AudioServer.set_bus_name(i, nm)
		AudioServer.set_bus_send(i, "Master")
		var r := AudioEffectReverb.new()
		r.room_size = 0.85 if nm == "World" else 0.6
		r.damping = 0.45
		r.spread = 1.0
		r.wet = 0.0 if nm == "World" else 0.16
		r.dry = 1.0
		AudioServer.add_bus_effect(i, r)
		if nm == "World":
			_room = r
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), -7.0)
	if on:
		Synth.init_noise()
		tunes = preload("res://scripts/audio/tunes.gd").new()
		add_child(tunes)


## Under a high roof (a church, 1), or a low one (a shop, 0.35), or neither (0)
func room(k: float) -> void:
	if _room and absf(_room.wet - k * 0.42) > 0.01:
		create_tween().tween_property(_room, "wet", k * 0.42, 0.5)


## A loop that's always there, louder or softer: water, crickets, people talking. k: 0 to 1
func hum(nm: String, k: float) -> void:
	if not _asked or _get_one(nm) == null or (k <= 0.01 and not _hums.has(nm)):
		return
	if not _hums.has(nm):
		var p := AudioStreamPlayer.new()
		p.bus = "World"
		p.stream = _get_one(nm)
		p.volume_db = -60.0
		add_child(p)
		_hums[nm] = [p, 0.0]
	_hums[nm][1] = k


func _process(dt: float) -> void:
	for nm: String in _hums:
		var p: AudioStreamPlayer = _hums[nm][0]
		var k: float = _hums[nm][1]
		p.volume_db = move_toward(p.volume_db, float(Sounds.LIST[nm][1]) + linear_to_db(k) if k > 0.01 else -60.0, 22.0 * dt)
		if p.playing != (p.volume_db > -55.0):
			p.playing = p.volume_db > -55.0


func prepare() -> void:
	if _asked or not on:
		return
	_asked = true
	Synth.init_noise()
	for i in 28:
		var p := AudioStreamPlayer3D.new()
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p.attenuation_filter_cutoff_hz = 4500.0
		p.bus = "World"
		add_child(p)
		_voices.append(p)
	for i in 8:
		var q := AudioStreamPlayer.new()
		add_child(q)
		_flat.append(q)
	for nm: String in Sounds.LIST:
		var n := 0
		for v in 12:                                                  # (as many recordings as there are; else it's made in code)
			var p := "res://data/sounds/%s_%d." % [nm, v]
			p += "mp3" if ResourceLoader.exists(p + "mp3") else "wav"
			if not ResourceLoader.exists(p):
				break
			var w: AudioStream = load(p)
			if nm in Sounds.LOOPS and w is AudioStreamMP3:
				w.loop = true
			_mutex.lock()
			_have["%s%d" % [nm, v]] = w
			_mutex.unlock()
			n += 1
		_many[nm] = n if n > 0 or nm in Sounds.OPTIONAL else int(Sounds.LIST[nm][0])
		if n > 0 or nm in Sounds.OPTIONAL:
			continue
		for v in Sounds.LIST[nm][0]:
			_jobs.append(WorkerThreadPool.add_task(_make.bind(nm, v), false, "sound"))


func _make(nm: String, v: int) -> void:
	var w := Sounds.make(nm, v)
	_mutex.lock()
	_have["%s%d" % [nm, v]] = w
	_mutex.unlock()


func _exit_tree() -> void:
	preload("res://scripts/audio/music.gd").stop = true
	for j in _jobs:
		WorkerThreadPool.wait_for_task_completion(j)


## Is there a recording of it? (for those that are never made in code: sounds_town.gd OPTIONAL)
func has(nm: String) -> bool:
	return int(_many.get(nm, 0)) > 0


func _get_one(nm: String) -> AudioStream:
	if int(_many.get(nm, 0)) == 0:
		return null
	_mutex.lock()
	var w: AudioStream = _have.get("%s%d" % [nm, randi() % int(_many[nm])])
	_mutex.unlock()
	return w


func at(nm: String, place: Vector3, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var s: Array = Sounds.LIST[nm]
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(place) > float(s[3]):
		return
	var w: AudioStream = _get_one(nm)
	if w == null:
		return
	var best := _voices[0]
	for p in _voices:
		if not p.playing:
			best = p
			break
		if p.get_playback_position() > best.get_playback_position():
			best = p
	best.stream = w
	best.global_position = place
	best.unit_size = s[2]
	best.max_distance = s[3]
	best.volume_db = float(s[1]) + db
	best.pitch_scale = randf_range(0.94, 1.06)
	best.play()


func near(nm: String, db := 0.0) -> void:
	if not _asked or not Sounds.LIST.has(nm):
		return
	var w: AudioStream = _get_one(nm)
	for p in _flat:
		if w and not p.playing:
			p.stream = w
			p.volume_db = float(Sounds.LIST[nm][1]) + db
			p.play()
			return


func loop(nm: String, playing: bool, db := 0.0) -> void:
	if not _asked:
		return
	if not _loops.has(nm):
		if not playing:
			return
		var p := AudioStreamPlayer.new()
		p.volume_db = -60.0
		add_child(p)
		_loops[nm] = p
	var q: AudioStreamPlayer = _loops[nm]
	var t := create_tween()
	if playing:
		while _get_one(nm) == null:
			await get_tree().create_timer(0.3).timeout
		if not q.playing:
			q.stream = _get_one(nm)
			q.play()
		t.kill()
		t = create_tween()
		t.tween_property(q, "volume_db", float(Sounds.LIST[nm][1]) + db, 2.0)
	else:
		t.tween_property(q, "volume_db", -60.0, 1.6)
		t.tween_callback(q.stop)


## A sound that goes on where something is: a fire, an engine, a drone
func burn(n: Node3D, nm := "fire", far := 26.0, db := -11.0) -> void:
	if not _asked:
		return
	while _get_one(nm) == null:
		await get_tree().create_timer(0.5).timeout
	if not is_instance_valid(n):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = _get_one(nm)
	p.unit_size = 2.5 * far / 26.0
	p.max_distance = far
	p.volume_db = db
	p.bus = "World"
	n.add_child(p)
	p.play(randf() * 3.0)


## Somebody's playing (accordion_game.gd): the music in the background stops for them
func quiet_tunes(on_: bool) -> void:
	if tunes:
		tunes.hush(on_)


func quiet() -> void:
	hush()
	for nm: String in _hums:
		_hums[nm][1] = 0.0
	room(0.0)
	for nm: String in _loops:
		loop(nm, false)


# ------------------------------------------------------------------ reading out loud (asked: for children who can't read yet), with the computer's own voice for the language
var _voice := {}
## 1 złoty, 3 złote, 5 złotych
func _money(text: String, l: String) -> String:
	var out := text
	var all := RegEx.create_from_string("(\\d+) zł(?![a-ząćęłńóśźż])").search_all(text)
	all.reverse()                                                        # (from the end, so that the places stay right)
	for m in all:
		var n := int(m.get_string(1))
		var w := "zloty" if l != "pl" else ("złoty" if n == 1 else ("złote" if n % 10 in [2, 3, 4] and not n % 100 in [12, 13, 14] else "złotych"))
		out = out.substr(0, m.get_start()) + "%d %s" % [n, w] + out.substr(m.get_end())
	return out


## The same words, said by a person? data/voices has a recording for some lines, called by their Polish text (tools/voices.py). They're heard whether or not the computer reads out loud
static func voice_of(text: String) -> String:
	return "res://data/voices/%s.mp3" % text.strip_edges().md5_text().left(12)


func _said(lines: Array) -> bool:
	if not on or str(Profile.data["lang"]) != "pl" or float(Profile.data["voices"]) <= 0.01 or not lines.all(func(t: String) -> bool: return ResourceLoader.exists(voice_of(t))):
		return false
	if _spoken == null:
		_spoken = AudioStreamPlayer.new()
		add_child(_spoken)
		_spoken.finished.connect(_say_next)
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
	_next_said.assign(lines)
	_say_next()
	return true


func _say_next() -> void:
	if _next_said.is_empty():
		return
	_spoken.stream = load(voice_of(_next_said.pop_front()))
	_spoken.volume_db = linear_to_db(float(Profile.data["voices"])) + 2.0
	_spoken.play()


## words: what's been recorded, if that isn't the text itself
func read(text: String, words: Array = []) -> void:
	if _said([text] if words.is_empty() else words):
		return
	if _spoken:
		_next_said.clear()
		_spoken.stop()
	if not on or not bool(Profile.data["read"]) or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var l := str(Profile.data["lang"])
	if not _voice.has(l):
		var v := DisplayServer.tts_get_voices_for_language(l)
		_voice[l] = v[0] if v.size() > 0 else ""
	if _voice[l] == "":                                   # (no voice for that language on this computer: better silent than Polish read by an English voice)
		return
	DisplayServer.tts_speak(_money(text, l).replace("×", ""), _voice[l], int(90.0 * float(Profile.data["voices"])), 1.0, 0.92, 0, true)


## A word in both languages (asked: "both languages out loud"): Polish first, then English, or the other way round when you play in English. [English, Polish]
func both(w: Array) -> void:
	if not on or not bool(Profile.data["read"]) or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	var first := true
	for l: String in ["pl", "en"]:                       # (the Polish word always first: that's the one to learn, or to know)
		if not _voice.has(l):
			var v := DisplayServer.tts_get_voices_for_language(l)
			_voice[l] = v[0] if v.size() > 0 else ""
		if _voice[l] != "":
			DisplayServer.tts_speak(w[1] if l == "pl" else w[0], _voice[l], int(90.0 * float(Profile.data["voices"])), 1.0, 0.88, 0, first)
			first = false


func hush() -> void:
	if _spoken:
		_next_said.clear()
		_spoken.stop()
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		DisplayServer.tts_stop()
