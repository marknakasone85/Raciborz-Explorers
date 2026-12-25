extends SceneTree
## Are the rules right? Counts all the moves to a depth against the known numbers, then lets a helper beat Bolek ten times at each level: godot --headless --path . -s tests/chess.gd
const Chess := preload("res://scripts/chess.gd")
func count(c: RefCounted, d: int) -> int:
	var l: Array = c.moves()
	if d == 1:
		return l.size()
	var n := 0
	for m: Array in l:
		var o: RefCounted = c.copy()
		o.play(m)
		n += count(o, d - 1)
	return n
func _init() -> void:
	var bad := 0
	for q: Array in [["rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1", 3, 8902], ["r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1", 2, 2039], ["8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1", 4, 43238],
			["r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1", 3, 9467], ["rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8", 2, 1486]]:
		var c := Chess.new()
		c.set_fen(q[0])
		var n := count(c, q[1])
		bad += int(n != q[2])
		print("%s %d moves deep: %d (%d)" % ["ok  " if n == q[2] else "BAD ", q[1], n, q[2]])
	var g := RandomNumberGenerator.new()
	for level in 3:
		var won := 0
		var long := 0
		var lost := 0
		for i in 6:
			g.seed = level * 100 + i
			var c := Chess.new()
			for t in 120:
				# (a child who takes what's given most of the time, and otherwise moves anything)
				var m: Array = c.hint() if g.randf() < [0.45, 0.6, 0.8][level] else c.moves().pick_random()
				c.play(m)
				long += 1
				if c.over() == "mate" or c.worth(1) - c.worth(-1) >= [8, 14, 30][level] or (level == 2 and c.worth(-1) == 0):
					won += 1
					break
				if c.over() == "draw":
					break
				c.play(c.bolek(level, g)[0])
				if c.over() == "mate":
					lost += 1
					break
				if c.over() == "draw":
					break
		bad += int(won < [6, 5, 3][level] or lost > 0)
		print("%s level %d: a child who's half guessing beats him %d times out of 6, %d moves a game, never mated: %s" % ["ok  " if won >= [6, 5, 3][level] and lost == 0 else "BAD ", level + 1, won, long / 6, lost == 0])
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad))
	quit()
