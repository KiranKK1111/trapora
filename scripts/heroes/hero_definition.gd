class_name HeroDefinition
extends Resource
## The looks of one playable character. All of them move the same, so the choice is only a matter of taste.

enum Hair { NONE, SHORT, SPIKY, BOB, PONYTAIL, LONG, BUNS, CURLY, WAVY, BRAIDS }
enum Hat { NONE, SPROUT, WIZARD, CROWN, KNIGHT, HEADBAND, PIRATE, STRAW, FLOWERS, SPACE, VIKING, HOOD, BOW, GOGGLES, ROBOT, TIARA, TURBAN, HORNS, COMB }
enum Ears { NONE, CAT, FOX, BUNNY, BEAR, ELF }
enum Tail { NONE, CAT, FOX, BUNNY, DRAGON }
enum Outfit { TUNIC, DRESS, ARMOR, COAT, SUIT, KIMONO }
enum Cloth { NONE, SCARF, CAPE, WINGS, DRAGON_WINGS }

@export var id: StringName
@export var title: String
## The mission that has to be finished first, or 0.
@export var unlock_mission: int
@export var skin := Color("ffd9b8")
@export var hair: Hair
@export var hair_color := Color("6b3f2a")
@export var eyes := Color("3f8f6a")
## Long lashes and rosy lips.
@export var has_lashes: bool
@export var hat: Hat
@export var hat_color := Color("5a48c8")
@export var ears: Ears
@export var tail: Tail
@export var outfit: Outfit
@export var top := Color("3fa56c")
@export var bottom := Color("5b4636")
@export var shoes := Color("8a4a34")
@export var trim := Color("ffd36b")
@export var cloth: Cloth
@export var cloth_color := Color("ff6a5a")


func wears_skirt() -> bool:
	return outfit != Outfit.SUIT


func wears_long_skirt() -> bool:
	return outfit == Outfit.DRESS or outfit == Outfit.KIMONO
