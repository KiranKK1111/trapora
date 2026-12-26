class_name DoomView
extends PieceView
## What hunts the player behind the rift: a mouth as tall as the sky, a wheel to match, the lord of the deep, or a tree
## that has had enough.

const TEETH: int = 9
const DARK := Color("0b0518")
const WHEEL_RADIUS: float = 560.0
const ANGLER: Texture2D = preload("res://assets/art/angler.png")
const OGRE: Texture2D = preload("res://assets/art/ogre.png")
## From the middle of the picture, before it is enlarged.
const HINGE := Vector2(-110.0, 40.0)
const LAMP := Vector2(359.0, -350.0)
const ANGLER_SCALE: float = 1.3
const ANGLER_TEETH: float = 345.0
const OAK_SCALE: float = 1.25
const OAK_ROOTS: float = 300.0
const OAK_EYES: Array[Vector2] = [Vector2(18.0, -412.0), Vector2(86.0, -412.0)]
const STEP_PACE: float = 5.2

var _lamp: Sprite2D
var _eyes: Array[Sprite2D] = []


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	match model.spec.variant:
		DoomModel.ANGLER:
			_lamp = _create_glow(Vector2.ZERO, 620.0, theme.accent.lerp(Color.WHITE, 0.35), 0.95)
			add_child(_lamp)
		DoomModel.OAK:
			for eye: Vector2 in OAK_EYES:
				_eyes.append(_create_glow(eye, 170.0, Color("ff9a2a"), 0.8))
				add_child(_eyes.back() as Sprite2D)
		_:
			add_child(_create_glow(Vector2(DoomModel.DEPTH - 40.0, 520.0), 1300.0, theme.thorn_tip, 0.55))


## In a mission full of laps it waits unseen, or it could be met before it wakes up.
func sync(delta: float) -> void:
	super(delta)
	modulate.a = 1.0 if (model as DoomModel).is_awake or model.spec.cells.position.x == 0 else 0.0


func _draw() -> void:
	var doom: DoomModel = model
	if doom.spec.variant == DoomModel.ANGLER:
		_draw_angler()
		return
	if doom.spec.variant == DoomModel.OAK:
		_draw_oak()
		return
	var batch := PolygonBatch.new()
	if doom.spec.variant == DoomModel.WHEEL:
		_add_dark(batch, DoomModel.DEPTH - WHEEL_RADIUS * 1.5)
		var center := Vector2(DoomModel.DEPTH - WHEEL_RADIUS * 0.97, 840.0 - WHEEL_RADIUS + sin(_time * 13.0) * 4.0)
		WheelView.draw_wheel(batch, center, WHEEL_RADIUS, doom.edge / WHEEL_RADIUS, _theme.thorn_tip, 1.0, 1.0, _time)
	else:
		_add_maw(batch)
	batch.draw_on(self)


func _draw_angler() -> void:
	_draw_night(DoomModel.DEPTH - 1050.0, DoomModel.DEPTH - 330.0)
	var center := Vector2(DoomModel.DEPTH - ANGLER_TEETH * ANGLER_SCALE, 540.0 + sin(_time * 1.7) * 26.0)
	var bite: float = 0.5 + 0.5 * sin(_time * 6.5)
	var nod: float = sin(_time * 1.7 + 1.0) * 0.03 - bite * 0.05
	var body := Transform2D(nod, Vector2.ONE * ANGLER_SCALE, 0.0, center)
	draw_set_transform_matrix(body * Transform2D(0.04 + bite * 0.42, HINGE))
	_draw_half(ANGLER, 1, -HINGE)
	draw_set_transform_matrix(body)
	_draw_half(ANGLER, 0, Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_lamp.position = body * LAMP
	_lamp.modulate.a = 0.85 + 0.15 * sin(_time * 9.0)


## It walks: with every step it leans over and comes down hard. Two more follow in the dark.
func _draw_oak() -> void:
	_draw_night(DoomModel.DEPTH - 1150.0, DoomModel.DEPTH - 380.0)
	for index: int in [2, 1, 0]:
		var beat: float = _time * STEP_PACE + index * 1.9
		var tall: float = OAK_SCALE * (1.0 - index * 0.1)
		var foot := Vector2(DoomModel.DEPTH - OAK_ROOTS * OAK_SCALE - index * 330.0, 846.0 - absf(sin(beat)) * 26.0)
		var body := Transform2D(sin(beat) * 0.055 + 0.03, Vector2.ONE * tall, 0.0, foot)
		draw_set_transform_matrix(body)
		_draw_half(OGRE, 1 if fposmod(_time * 0.8 + index * 0.4, 1.0) < 0.55 else 0, Vector2(0.0, -OGRE.get_height() * 0.5), Color.WHITE.lerp(DARK, index * 0.36))
		if index == 0:
			for eye: int in _eyes.size():
				_eyes[eye].position = body * OAK_EYES[eye]
	draw_set_transform_matrix(Transform2D.IDENTITY)


## Draws one half of a picture with its middle at [param center].
func _draw_half(picture: Texture2D, cell: int, center: Vector2, tint: Color = Color.WHITE) -> void:
	var size: Vector2 = picture.get_size() * Vector2(0.5, 1.0)
	draw_texture_rect_region(picture, Rect2(center - size * 0.5, size), Rect2(Vector2(size.x * cell, 0.0), size), tint)


## The light goes out between the two places.
func _draw_night(from: float, to: float) -> void:
	var clear := Color(DARK, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0.0, -400.0), Vector2(from, -400.0), Vector2(from, 1500.0), Vector2(0.0, 1500.0)]), PackedColorArray([DARK, DARK, DARK, DARK]))
	draw_polygon(PackedVector2Array([Vector2(from, -400.0), Vector2(to, -400.0), Vector2(to, 1500.0), Vector2(from, 1500.0)]), PackedColorArray([DARK, clear, clear, DARK]))


## Everything behind the front is gone.
func _add_dark(batch: PolygonBatch, end: float) -> void:
	batch.add(PackedVector2Array([Vector2(0.0, -400.0), Vector2(end, -400.0), Vector2(end, 1500.0), Vector2(0.0, 1500.0)]), DARK)


func _add_maw(batch: PolygonBatch) -> void:
	var front: float = DoomModel.DEPTH
	var bite: float = 0.5 + 0.5 * sin(_time * 7.0)
	_add_dark(batch, front - 330.0)
	# Smoke curls over the edge, darkest at the back.
	for layer: int in 3:
		var tint: Color = DARK.lerp(_theme.thorn_base, 0.2 + 0.22 * layer)
		for index: int in 13:
			var y: float = -120.0 + index * 105.0
			var swell: float = sin(_time * (2.2 + layer * 0.5) + index * 1.7 + layer) * 26.0
			batch.add(OrganicShape.ellipse(Vector2(front - 330.0 + (2 - layer) * 62.0 + swell, y), Vector2(130.0, 96.0), 0.0, 18), Color(tint, 0.96))
	# Upper and lower jaw.
	var gum: Color = _theme.thorn_base
	var jaw: float = 120.0 + bite * 120.0
	for side: float in [-1.0, 1.0]:
		var hinge := Vector2(front - 300.0, 520.0 + side * 40.0)
		var lip := Vector2(front + 6.0, 520.0 + side * (jaw + 210.0))
		var edge := Vector2(front - 40.0, 520.0 + side * 760.0)
		batch.add(PackedVector2Array([hinge, lip, edge, Vector2(front - 420.0, 520.0 + side * 760.0)]), DARK)
		batch.add(PackedVector2Array([hinge + Vector2(10.0, side * 26.0), lip + Vector2(-16.0, side * 24.0), lip + Vector2(-60.0, side * 90.0), hinge + Vector2(0.0, side * 90.0)]), gum)
		for index: int in TEETH:
			var share: float = (index + 0.6) / TEETH
			var root: Vector2 = hinge.lerp(lip, share)
			var length: float = lerpf(46.0, 128.0, share) * (0.75 if index % 2 == 0 else 1.0)
			var width: float = lerpf(13.0, 21.0, share)
			batch.add(PackedVector2Array([root + Vector2(-width - 4.0, side * 14.0), root + Vector2(8.0, -side * (length + 8.0)), root + Vector2(width + 4.0, side * 14.0)]), DARK)
			batch.add(PackedVector2Array([root + Vector2(-width, side * 10.0), root + Vector2(8.0, -side * length), root + Vector2(width, side * 10.0)]), Color("fff2d8"))
			batch.add(PackedVector2Array([root + Vector2(-width, side * 10.0), root + Vector2(8.0, -side * length), root + Vector2(-width * 0.2, side * 10.0)]), Color("d8b8a8"))
	# Many eyes, all on the player.
	for eye: Vector3 in [Vector3(-190.0, 96.0, 46.0), Vector3(-292.0, 190.0, 30.0), Vector3(-90.0, 30.0, 26.0), Vector3(-318.0, 62.0, 24.0)]:
		var at := Vector2(front + eye.x, eye.y + sin(_time * 2.0 + eye.x) * 8.0)
		var open: float = 0.12 if fposmod(_time * 0.6 + eye.y * 0.01, 2.4) < 0.1 else 1.0
		batch.add(OrganicShape.ellipse(at, Vector2(eye.z + 7.0, (eye.z + 7.0) * 0.74 * open), 0.2, 22), DARK)
		batch.add(OrganicShape.ellipse(at, Vector2(eye.z, eye.z * 0.66 * open), 0.2, 22), _theme.thorn_tip)
		batch.add(OrganicShape.ellipse(at, Vector2(eye.z * 0.62, eye.z * 0.46 * open), 0.2, 18), Color("fff3a8"))
		batch.add(OrganicShape.ellipse(at + Vector2(eye.z * 0.28, eye.z * 0.1), Vector2(eye.z * 0.13, eye.z * 0.42 * open), 0.0, 12), DARK)
