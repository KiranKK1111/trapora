class_name PieceTypes
extends RefCounted
## The rules class of every piece type. A new type needs one line here and one in the view catalogue.

const MOVER := &"mover"
const CRUMBLER := &"crumbler"
const BOUNCER := &"bouncer"
const CRAWLER := &"crawler"
const HOPPER := &"hopper"
const FLYER := &"flyer"
const SPITTER := &"spitter"
const MIMIC := &"mimic"
const AMBUSHER := &"ambusher"
const DROPPER := &"dropper"
const SHIFTER := &"shifter"
const SNEAKY_THORNS := &"sneaky_thorns"
const CRUSHER := &"crusher"
const HIDDEN_BLOCK := &"hidden_block"
const JACK := &"jack"
const GIFT := &"gift"
const FOOD := &"food"
const FAKE_DOOR := &"fake_door"
const RUNAWAY_DOOR := &"runaway_door"

static var _models: Dictionary[StringName, GDScript] = {
	MOVER: MoverModel,
	CRUMBLER: CrumblerModel,
	BOUNCER: BouncerModel,
	CRAWLER: CrawlerModel,
	HOPPER: HopperModel,
	FLYER: FlyerModel,
	SPITTER: SpitterModel,
	MIMIC: MimicModel,
	AMBUSHER: AmbusherModel,
	DROPPER: DropperModel,
	SHIFTER: ShifterModel,
	SNEAKY_THORNS: SneakyThornsModel,
	CRUSHER: CrusherModel,
	HIDDEN_BLOCK: HiddenBlockModel,
	JACK: JackModel,
	GIFT: GiftModel,
	FOOD: FoodModel,
	FAKE_DOOR: FakeDoorModel,
	RUNAWAY_DOOR: RunawayDoorModel,
}


static func create_model(spec: PieceSpec) -> PieceModel:
	return _models[spec.type].new(spec)


static func get_all() -> Array[StringName]:
	return _models.keys()
