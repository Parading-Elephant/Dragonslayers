extends Resource
class_name EventData

enum EventCallables { MAP, LAIR, BATTLE, TOWN }
enum EventTypes { RANDOM, TRIGGERED}

# ideas: bandit ambush, wandering trader
@export var c_name : String
@export var id : String

# default screen to activate after event; can be modified in the event function
@export var next_screen : AlParty.Scenes = AlParty.Scenes.MAP

# An event of higher priority is guaranteed to fire if possible. Used only for special one-time
# events like Joe's demand, and sparingly at that
@export var priority : int = 0
@export var type := EventTypes.RANDOM

# An event with Weight X is X times as likely to appear as an event with Weight 1
@export var weight : float = 1.0

# is
@export var general_pool : bool = false
@export var tags : Array[String] = []

# can the event occur more than once per save file?
@export var repeatable : bool = false

# minimum player level for event to trigger
@export var minimum_player_level : int = 1
@export var minimum_fame : int = 0
@export var minimum_gold : int = 0

# can the event be skipped? set to TRUE unless the event requires player input or
# modifies the gamestate outside its cleanup function (which isn't skipped)
@export var skippable : bool = false

@export var bgm_id : String = "none"
@export var background : Texture2D
@export var function_name : String

@export var encounter_at_end : bool = false

@export var encounter : FormationData
@export var shop : ShopData
