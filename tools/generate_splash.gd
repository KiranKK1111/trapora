extends SceneTree
## Takes the picture shown while the game starts: the world of the title, without logo and buttons. The title then
## appears as if it had been there all along. Needs a display.
##
## Usage: --script res://tools/generate_splash.gd

const TARGET: String = "res://assets/icons/splash.png"
const SIZE := Vector2i(1920, 1080)
const RUN_SEED: int = 7
const FRAMES: int = 330


func _initialize() -> void:
	var store := SaveStore.new("user://generate_splash.json")
	var save := SaveData.new()
	save.run_seed = RUN_SEED
	store.write(save)
	var main: Main = (load("res://scenes/bootstrap/main.tscn") as PackedScene).instantiate()
	main.save_store = store
	root.add_child(main)
	await process_frame
	root.size = SIZE
	(main.get_node("TitleScreen") as TitleScreen).hide()
	for index: int in FRAMES:
		await process_frame
	var image: Image = root.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(TARGET)
	store.delete()
	quit()
