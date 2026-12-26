class_name PieceViews
extends RefCounted
## The view class of every piece type.

static var _views: Dictionary[StringName, GDScript] = {
	PieceTypes.MOVER: MoverView,
	PieceTypes.CRUMBLER: CrumblerView,
	PieceTypes.BOUNCER: BouncerView,
	PieceTypes.CRAWLER: CrawlerView,
	PieceTypes.AMBUSHER: AmbusherView,
	PieceTypes.DROPPER: DropperView,
	PieceTypes.HOPPER: HopperView,
	PieceTypes.FLYER: FlyerView,
	PieceTypes.SPITTER: SpitterView,
	PieceTypes.MIMIC: MimicView,
	PieceTypes.SHIFTER: ShifterView,
	PieceTypes.SNEAKY_THORNS: SneakyThornsView,
	PieceTypes.CRUSHER: CrusherView,
	PieceTypes.HIDDEN_BLOCK: HiddenBlockView,
	PieceTypes.JACK: JackView,
	PieceTypes.GIFT: GiftView,
	PieceTypes.FOOD: FoodView,
	PieceTypes.FAKE_DOOR: FakeDoorView,
	PieceTypes.RUNAWAY_DOOR: RunawayDoorView,
}


static func create(model: PieceModel, theme: WorldTheme) -> PieceView:
	return _views[model.spec.type].new(model, theme)


## Whether the ground covers the lower part of the piece.
static func is_behind_ground(type: StringName) -> bool:
	return type == PieceTypes.AMBUSHER or type == PieceTypes.SNEAKY_THORNS or type == PieceTypes.SHIFTER
