extends Resource
class_name PartyData

@export var heroes: Array[HeroData]
@export var gold: int = 0
@export var fame: int = 0
@export var inventory: Array[ItemData]

func _init(_gold : int = 0):
	gold = _gold

func to_string_array() -> Array[String]:
	var id_arr : Array[String] = []
	
	for hero in heroes:
		id_arr.append(hero.id)
	
	return id_arr

func from_string_array(id_arr : Array[String]):
	heroes.clear()
	
	for id in id_arr:
		heroes.append(AlParty.character_dictionary[id])

# check if an ID is present in the party
func includes(id : String) -> bool:
	# if any hero's ID matches the one provided, return true
	for hero in heroes:
		if hero.id == id:
			return true
	
	# otherwise, return false
	return false

func party_size() -> int:
	return heroes.size()

func unicorn_blocked() -> float:
	for hero in heroes:
		if hero.blocks_unicorn:
			return true
	return false
