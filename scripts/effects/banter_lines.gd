class_name BanterLines
extends RefCounted
## What the pieces of a level call out, and what is said after a failure.

## How often a piece says something, in percent. Everything not listed always does.
const CHANCES: Dictionary[StringName, int] = {
	&"shift": 45, &"slam": 55, &"tease": 75, &"reveal": 60, &"rustle": 35, &"ambush": 25, &"stomp": 18, &"spring": 40, &"run_away": 85,
	&"giant_step": 0, &"swirl": 45, &"puff_up": 55, &"boss_land": 45, &"boss_snort": 60, &"boss_leap": 45, &"load": 25,
	&"portal": 60, &"belt_turn": 50, &"echo": 80, &"poof": 25, &"lift": 30, &"pop": 45, &"sink": 25, &"fuse": 45, &"boom": 70, &"party": 90,
	&"whistle": 25, &"piano": 60, &"gaze": 45, &"ghost": 50, &"strike": 12, &"twinkle": 40, &"swoosh": 50, &"clank": 60, &"spit": 30, &"hoot": 60,
	&"splash": 12, &"bite": 45, &"snap": 60, &"puffer": 50, &"hunt": 70, &"creak": 60, &"timber": 50,
}
const LINES: Dictionary[StringName, Array] = {
	&"punch": ["POW!", "No visitors!", "Special delivery!", "Knock, knock!"],
	&"inhale": ["Ah... aaah...", "Aaah... AAAH...", "Oh no. Aaah..."],
	&"sneeze": ["ACHOOO!", "TCHOOO!", "Sorry!"],
	&"slip": ["Wheee!", "Who eats here?!", "Classic."],
	&"wake": ["*yaaawn*", "Who tickles me?", "All aboard!", "Five more minutes..."],
	&"snore": ["Too tired... zzz", "Break time. Zzz", "Zzzzz..."],
	&"grumble": ["Grrr!", "Hey, YOU!", "My sky!"],
	&"crackle": ["Say cheese!", "Hold still...", "3... 2..."],
	&"zap": ["ZAP!", "Bzzzt!"],
	&"rainbow": ["Rainbow! For you!", "I like you.", "Surprise! I'm nice."],
	&"boo": ["BOO!", "Gotcha!", "Ha! Your face!"],
	&"slam": ["BONK!", "So close!", "Missed. Again?"],
	&"tease": ["Made you look!", "Nope!", "Wrong door!", "Hihihi!"],
	&"run_away": ["Catch me!", "Too slow!", "Nope!", "Not today!", "Over here!"],
	&"shift": ["Oops.", "Bye!", "Wasn't me.", "Mind the gap!"],
	&"reveal": ["Peekaboo!", "Ding!", "Hello, head!"],
	&"rustle": ["We moved.", "Hi there!", "Tag!"],
	&"ambush": ["Hello!", "Surprise!"],
	&"spring": ["Boing!", "Up you go!"],
	&"swirl": ["Dizzy yet?", "Whoosh!"],
	&"stomp": ["Ouch!", "Rude!", "My hat!"],
	&"roll_in": ["Beep beep!", "I'm tiny. Promise.", "Coming through!"],
	&"puff_up": ["I had breakfast!", "Bigger!", "Run. Please run.", "Still growing!"],
	&"load": ["Hold on...", "Ready?"],
	&"launch": ["BOING!", "Mind the ceiling!", "Good luck up there!"],
	&"bounty_show": ["You found me!", "Psst. In here!", "Not so loud!"],
	&"chant": ["Abra... cada...", "Watch closely!", "Hocus..."],
	&"swap": ["...POCUS!", "Ta-daa!", "Now you are me!", "Trade you!"],
	&"alarm": ["RRRING!", "Time's up!", "You are late!"],
	&"rewind": ["Once more, please!", "Yesterday called.", "Tick tock, backwards!"],
	&"rift": ["Wrong wooorld!", "Not agaaain!", "A hole? Heeere?"],
	&"doom": ["RUN!", "Dinner is served!", "It has seen you!"],
	&"boil": ["It is getting warm...", "Climb!"],
	&"boss_land": ["WHO DARES?", "MY throne!", "GRUMP!"],
	&"boss_leap": ["Watch this!", "From above!"],
	&"boss_snort": ["CHARGE!", "Hrrrmpf!", "Stand still!"],
	&"boss_dizzy": ["Who moved the wall?", "So many birds...", "Give me a moment."],
	&"boss_hurt": ["My CROWN!", "That was my good ear!", "Not the hat!"],
	&"hunt": ["Lunch!", "Daa-dum... daa-dum...", "Fresh hero today?"],
	&"puffer": ["Personal space!", "I am BIG now!", "Back off!"],
	&"bite": ["Rent is due!", "Private cave!", "Chomp!"],
	&"snap": ["Mine! MINE!", "Not for sale!", "Clack!"],
	&"creak": ["Crrreak...", "I feel dizzy...", "Is it windy here?"],
	&"timber": ["TIMBERRR!", "Lying down now!", "Catch meee!"],
	&"splash": ["Is it deep?", "Cannonball!", "Brrr!"],
	&"boss_down": ["I'm telling Mother!", "Fine. You win. Once."],
	&"portal": ["Special delivery!", "Ding! Next floor.", "Shortcut! Or not."],
	&"belt_turn": ["Other way!", "Reverse!", "Plans changed."],
	&"echo": ["Hello, me!", "I do what you do.", "Copycat!"],
	&"poof": ["Poof!", "Bye now!"],
	&"lift": ["Up, up!", "Hold tight!"],
	&"pop": ["POP!", "Too heavy!", "Who has a needle?"],
	&"sink": ["Gulp.", "Stay a while!", "Slowly, slowly..."],
	&"fuse": ["Make a wish!", "Tick, tick...", "Do not blow!"],
	&"boom": ["BOOM!", "Happy birthday!", "Extra crispy!"],
	&"party": ["Surprise! Real cake!", "Hooray!", "No boom. Cake!"],
	&"whistle": ["Look up!", "Heads up!"],
	&"piano": ["PLONK!", "Wrong note!", "A bit flat, no?"],
	&"gaze": ["Who moves?", "I see everything!", "Freeze!"],
	&"caught": ["YOU MOVED!", "Seen you!", "Got you!"],
	&"ghost": ["Don't look!", "Boo?", "Turn around..."],
	&"strike": ["ZAP!", "Bzzzt!", "Shocking!"],
	&"twinkle": ["Just walk.", "Trust me."],
	&"hoot": ["Hoo dares?", "HOOO!", "Hoo are you?"],
	&"swoosh": ["Incoming!", "Head down!"],
	&"clank": ["CLANK!", "Tea time!", "Boiling mad!"],
	&"spit": ["One lump!", "Two lumps!", "Fresh pot!"],
}
const AFTER_FALL: Array[String] = ["That was a floor. Was.", "Gravity 1, you 0.", "The pit says hello.", "Shortcut? No.",
	"Down is not the way.", "Did you check for ground?", "It was deeper than it looked."]
const AFTER_THORNS: Array[String] = ["Pointy. Noted.", "Those were not flowers.", "Ouch. Who puts thorns there?", "Free acupuncture!",
	"Next time: over, not in."]
const AFTER_PIECE: Array[String] = ["It only wanted a hug.", "Nobody saw that. Almost.", "You looked great doing it.", "Friendly place, this.",
	"It did look harmless.", "Trust nobody."]
const AFTER_MANY: Array[String] = ["Again? I love this part.", "Practice makes... well.", "The lantern missed you.", "I believe in you. Mostly.",
	"New plan: do not do that.", "It gets easier. That was a lie."]


## At the exit of a mission that is not over yet.
const BEFORE_FINALE: Array[String] = ["That was too easy...", "Why is it so quiet?", "Who turned off the music?"]
const AFTER_RISING: Array[String] = ["Hot, hot, hot!", "Not today, pit!", "Phoenix delivery!"]


static func has(event: StringName) -> bool:
	return LINES.has(event)


static func get_lines(event: StringName) -> Array[String]:
	var lines: Array[String] = []
	lines.assign(LINES[event])
	return lines


static func get_farewell(cause: StringName, deaths_here: int) -> Array[String]:
	if deaths_here >= 3 and deaths_here % 2 == 1:
		return AFTER_MANY
	match cause:
		&"fall":
			return AFTER_FALL
		&"thorns":
			return AFTER_THORNS
	return AFTER_PIECE
