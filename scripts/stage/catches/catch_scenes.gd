class_name CatchScenes
extends RefCounted
## Who catches the hero in which way.


## [param model] is what the hero touched last, or null for thorns that are part of the level.
static func create(model: PieceModel) -> CatchScene:
	if model == null:
		return FlingScene.new()
	match model.spec.type:
		PieceTypes.DOOM:
			return CrushScene.new(true)
		PieceTypes.HUNTER:
			return ShakeScene.new()
		PieceTypes.EEL:
			return DragScene.new()
		PieceTypes.CLAM:
			return ShutScene.new()
		PieceTypes.JELLY, PieceTypes.BOLT, PieceTypes.CLOUD:
			return ShockScene.new()
		PieceTypes.HOPPER:
			return TongueScene.new(Vector2(16.0, -4.0), 9.0, 0.3)
		PieceTypes.BOSS:
			return TongueScene.new(Vector2(52.0, -6.0), 24.0, 0.6)
		PieceTypes.SPITTER:
			# Its seeds only hit. Whoever comes close is eaten.
			return FlingScene.new() if (model as SpitterModel).has_seed() else SwallowScene.new(Vector2(0.0, -12.0), 0.72)
		PieceTypes.MIMIC:
			return SwallowScene.new(Vector2(0.0, -8.0), 0.44)
		PieceTypes.ROLLER, PieceTypes.WHEEL:
			return CrushScene.new(true)
		PieceTypes.CRUSHER, PieceTypes.TIMBER, PieceTypes.PIANO:
			return CrushScene.new(false)
		PieceTypes.TIDE:
			return BurnScene.new()
		PieceTypes.WATCHER:
			return StoneScene.new()
		PieceTypes.GHOST:
			return HauntScene.new(Color(0.78, 0.88, 1.0))
		PieceTypes.ECHO:
			return HauntScene.new(Color(0.16, 0.08, 0.3))
		PieceTypes.OWL:
			return CarryScene.new()
		PieceTypes.CAKE, PieceTypes.KETTLE, PieceTypes.JESTER, PieceTypes.GIFT:
			return FlingScene.new(true)
	return FlingScene.new()
