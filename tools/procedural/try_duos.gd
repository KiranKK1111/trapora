extends SceneTree
## Proves every mixture of two tricks, also those that DuoPassage.REFUSED lists, and prints the ones that fail.
## Takes long, so it can be split: -s res://tools/procedural/try_duos.gd -- <part> <parts> [grown]


func _initialize() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var part: int = arguments[0].to_int() if arguments.size() > 1 else 0
	var parts: int = arguments[1].to_int() if arguments.size() > 1 else 1
	var duos: Array[Passage] = []
	var number: int = 0
	for passage: Passage in PassageCatalog.create_all():
		if passage.kind != Passage.TRICK:
			continue
		for air: int in DuoPassage.TOTAL:
			number += 1
			if number % parts == part:
				duos.append(DuoPassage.new(GrownPassage.new(passage) if arguments.has("grown") else passage, air as DuoPassage.Air))
	var config: PlayerMotionConfig = load("res://resources/player/default_motion.tres")
	for line: String in PassageProver.new(config).prove(duos, 1):
		print(line)
	print("%d mixtures tried" % duos.size())
	quit()
