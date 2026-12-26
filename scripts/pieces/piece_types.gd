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
const ROLLER := &"roller"
const DRAFT := &"draft"
const PUNCHER := &"puncher"
const SNEEZER := &"sneezer"
const PEEL := &"peel"
const SLEEPER := &"sleeper"
const CLOUD := &"cloud"
const SIGN := &"sign"
const PRANK := &"prank"
const WHEEL := &"wheel"
const LAUNCHER := &"launcher"
const BOUNTY := &"bounty"
const SWAPPER := &"swapper"
const REWINDER := &"rewinder"
const VORTEX := &"vortex"
const DOOM := &"doom"
const TIDE := &"tide"
const BOSS := &"boss"
const JELLY := &"jelly"
const PUFFER := &"puffer"
const HUNTER := &"hunter"
const EEL := &"eel"
const CLAM := &"clam"
const TIMBER := &"timber"
const PENDULUM := &"pendulum"
const PORTAL := &"portal"
const BELT := &"belt"
const ECHO := &"echo"
const BUOY := &"buoy"
const CAKE := &"cake"
const PIANO := &"piano"
const WATCHER := &"watcher"
const GHOST := &"ghost"
const BOLT := &"bolt"
const FAITH := &"faith"
const OWL := &"owl"
const KETTLE := &"kettle"
const JESTER := &"jester"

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
	ROLLER: RollerModel,
	DRAFT: DraftModel,
	PUNCHER: PuncherModel,
	SNEEZER: SneezerModel,
	PEEL: PeelModel,
	SLEEPER: SleeperModel,
	CLOUD: CloudModel,
	SIGN: SignModel,
	PRANK: PrankModel,
	WHEEL: WheelModel,
	LAUNCHER: LauncherModel,
	BOUNTY: BountyModel,
	SWAPPER: SwapperModel,
	REWINDER: RewinderModel,
	VORTEX: VortexModel,
	DOOM: DoomModel,
	TIDE: TideModel,
	BOSS: BossModel,
	JELLY: JellyModel,
	PUFFER: PufferModel,
	HUNTER: HunterModel,
	EEL: EelModel,
	CLAM: ClamModel,
	TIMBER: TimberModel,
	PENDULUM: PendulumModel,
	PORTAL: PortalModel,
	BELT: BeltModel,
	ECHO: EchoModel,
	BUOY: BuoyModel,
	CAKE: CakeModel,
	PIANO: PianoModel,
	WATCHER: WatcherModel,
	GHOST: GhostModel,
	BOLT: BoltModel,
	FAITH: FaithModel,
	OWL: OwlModel,
	KETTLE: KettleModel,
	JESTER: JesterModel,
}


static func create_model(spec: PieceSpec) -> PieceModel:
	return _models[spec.type].new(spec)


static func get_all() -> Array[StringName]:
	return _models.keys()
