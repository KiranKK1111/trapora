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
	PieceTypes.ROLLER: RollerView,
	PieceTypes.DRAFT: DraftView,
	PieceTypes.PUNCHER: PuncherView,
	PieceTypes.SNEEZER: SneezerView,
	PieceTypes.PEEL: PeelView,
	PieceTypes.SLEEPER: SleeperView,
	PieceTypes.CLOUD: CloudView,
	PieceTypes.SIGN: SignView,
	PieceTypes.PRANK: PrankView,
	PieceTypes.WHEEL: WheelView,
	PieceTypes.LAUNCHER: LauncherView,
	PieceTypes.BOUNTY: BountyView,
	PieceTypes.SWAPPER: SwapperView,
	PieceTypes.REWINDER: RewinderView,
	PieceTypes.VORTEX: VortexView,
	PieceTypes.DOOM: DoomView,
	PieceTypes.TIDE: TideView,
	PieceTypes.BOSS: BossView,
	PieceTypes.JELLY: JellyView,
	PieceTypes.PUFFER: PufferView,
	PieceTypes.HUNTER: HunterView,
	PieceTypes.EEL: EelView,
	PieceTypes.CLAM: ClamView,
	PieceTypes.TIMBER: TimberView,
	PieceTypes.PENDULUM: PendulumView,
	PieceTypes.PORTAL: PortalView,
	PieceTypes.BELT: BeltView,
	PieceTypes.ECHO: EchoView,
	PieceTypes.BUOY: BuoyView,
	PieceTypes.CAKE: CakeView,
	PieceTypes.PIANO: PianoView,
	PieceTypes.WATCHER: WatcherView,
	PieceTypes.GHOST: GhostView,
	PieceTypes.BOLT: BoltView,
	PieceTypes.FAITH: FaithView,
	PieceTypes.OWL: OwlView,
	PieceTypes.KETTLE: KettleView,
	PieceTypes.JESTER: JesterView,
}


static func create(model: PieceModel, theme: WorldTheme) -> PieceView:
	return _views[model.spec.type].new(model, theme)


## Whether the ground covers the lower part of the piece.
static func is_behind_ground(type: StringName) -> bool:
	return type == PieceTypes.AMBUSHER or type == PieceTypes.SNEAKY_THORNS or type == PieceTypes.SHIFTER or type == PieceTypes.SLEEPER or type == PieceTypes.EEL \
			or type == PieceTypes.WATCHER
