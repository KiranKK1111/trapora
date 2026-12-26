extends GutTest
## Everything new is drawn in each of its moods. Drawing errors count as failures.

const WORLD: WorldTheme = preload("res://resources/worlds/lanternwood.tres")
const SPECS: Array[StringName] = [PieceTypes.PORTAL, PieceTypes.BELT, PieceTypes.ECHO, PieceTypes.BUOY, PieceTypes.CAKE, PieceTypes.PIANO,
	PieceTypes.WATCHER, PieceTypes.GHOST, PieceTypes.BOLT, PieceTypes.FAITH]


func test_every_ruler_can_be_drawn_during_a_whole_fight() -> void:
	for ruler: StringName in LevelGenerator.RULERS:
		var level: LevelDefinition = RiftBuilder.build_arena(ruler, 80)
		var simulation := LevelSimulation.new(level, LevelFixtures.motion())
		simulation.food_enabled = false
		var fighter := RulerFighter.new(level, simulation, LevelFixtures.motion())
		var view: PieceView = PieceViews.create(fighter.boss, WORLD)
		add_child(view)
		for index: int in 60 * 70:
			simulation.step(fighter.poll())
			if index % 12 == 0:
				view.sync(0.2)
				await get_tree().process_frame
			if fighter.boss.event == &"rift_won":
				break
		assert_eq(fighter.boss.event, &"rift_won", ruler)
		view.free()


func test_everything_can_be_drawn_while_the_player_runs_back_and_forth() -> void:
	for type: StringName in SPECS:
		for variant: StringName in [&"", BeltModel.ICE, BeltModel.TURNS, BuoyModel.SAND, CakeModel.PARTY, PianoModel.ROCK]:
			var model: PieceModel = PieceTypes.create_model(PieceSpec.create(type, Rect2i(5, 8, 12, 6), Vector2i(1, -3), 14, 2, variant, 500))
			var view: PieceView = PieceViews.create(model, WORLD)
			add_child(view)
			var player := PlayerProbe.new()
			player.feet = Vector2(9.0 * Playfield.CELL, 840.0)
			for index: int in 260:
				player.velocity.x = 420.0 if index % 120 < 60 else -420.0
				player.feet.x += player.velocity.x * LevelSimulation.DELTA
				player.feet.y = model.rect.position.y if model.is_solid() else 840.0
				player.on_floor = true
				model.step(player, LevelSimulation.DELTA)
				if index % 5 == 0:
					view.sync(0.08)
					await get_tree().process_frame
			view.free()
	pass_test("all drawn")
