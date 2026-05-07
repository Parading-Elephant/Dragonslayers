extends Resource
class_name EventFlags

enum JoeStages { INITIAL, EVENT_WAITING, NEW_SHARE_ACCEPTED, NEW_SHARE_REJECTED }
enum NestorStages { INITIAL, NO_AXE_PROF, NO_HEAVY_PROF, CONFIDED, POST_FRUIT_EVENT }

# current stage of joe's arc
@export var joe_stage = JoeStages.INITIAL
@export var nestor_stage = NestorStages.INITIAL

# matches event ids to corresponding resources
@export var event_dictionary : Dictionary = {} #id : String = event : EventData

# matches event ids to bools
@export var event_occurred_dict : Dictionary = {} #id : String = has_occurred : bool
@export var next_event : EventData

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


func initialize():
	# wipe dictionaries
	event_dictionary = {}
	event_occurred_dict = {}
	
	# reset event flags
	joe_stage = JoeStages.INITIAL
	nestor_stage = NestorStages.INITIAL
	
	# open filedir
	var event_dir = DirAccess.open("res://data/events/")
	
	event_dir.list_dir_begin()
	var file_name = event_dir.get_next()
	while file_name != "":
		# Print file name
		print("Found file: %s" % file_name)
		
		# Load file
		var current_event = load("res://data/events/%s" % file_name)
		
		# Add event to dictionary
		current_event.id = file_name.replace(".tres", "")
		
		# Flag event as uncompleted
		event_dictionary.merge({current_event.id : current_event})
		event_occurred_dict.merge({current_event.id : false})
		
		# Get next file
		file_name = event_dir.get_next()
	# build event dict
	# build event_occurred_dict

func _get_event() -> EventData:
	# build pool
	var selected_event : EventData
	var event_pool : Array[EventData] = []
	var event_weights : Array[float] = []
	
	# get common events
	for event in event_dictionary.values():
		
		if event is EventData:
			# if the event isn't randomly triggered, skip it
			if event.type != EventData.EventTypes.RANDOM:
				continue
			
			# if the event has been seen and is one-time, skip it
			if !event.repeatable && event_occurred_dict[event.id]:
				continue
			
			# if the player's level is below the event's minimum, skip it
			if AlParty.character_dictionary["player"].level < event.minimum_player_level:
				continue
			
			# ditto for fame
			if AlParty.fame < event.minimum_fame:
				continue
			
			# and gold
			if AlParty.party_data.gold < event.minimum_gold:
				continue
			
			# otherwise, if the event is in the general pool, add it
			if event.general_pool:
				event_pool.append(event)
				continue
			
			# add Joe's event if his chain is at the appropriate stage and he's in the party
			if joe_stage == JoeStages.EVENT_WAITING && event.id == "joe_demand" && AlParty.party_data.includes("joe"):
				event_pool.append(event)
				continue
			
			# NESTOR
			if AlParty.party_data.includes("nestor"):
				if nestor_stage == NestorStages.INITIAL && event.id == "nestor_axe" && AlParty.character_dictionary["nestor"].battle_count >= 2:
					event_pool.append(event)
					continue
				
				if nestor_stage == NestorStages.NO_AXE_PROF && event.id == "nestor_heavy" && AlParty.party_data.includes("nestor") && AlParty.character_dictionary["nestor"].battle_count >= 4:
					event_pool.append(event)
					continue
				
				if nestor_stage == NestorStages.NO_HEAVY_PROF && event.id == "nestor_confession" && AlParty.party_data.includes("nestor") && AlParty.character_dictionary["nestor"].battle_count >= 6:
					event_pool.append(event)
					continue
				
				# if nestor's in his penultimate stage AND you have the fruit, trigger that event
				pass
			
		# if the event somehow isn't an event, print an error
		else:
			printerr("_get_event(): non-event item in event_dictionary")	
	
	if event_pool.is_empty():
		return null
	
	# sort events by priority
	event_pool.sort_custom(_priority_sort)
	
	# discard any events with priority below the front event's priority
	if event_pool[0].priority > 0:
		var events_to_remove : Array[EventData] = []
		
		for event in event_pool:
			if event.priority < event_pool[0].priority:
				events_to_remove.append(event)
		
		if !events_to_remove.is_empty():
			for event in events_to_remove:
				event_pool.erase(event)
	
	# build weight array
	for event in event_pool:
		event_weights.append(event.weight)
	
	# select event
	selected_event = Rng.pick_random_weighted(event_pool, event_weights)
	
	return selected_event

func save_game(save_subdir):
	var save = EventSave.new(joe_stage, nestor_stage, event_occurred_dict)
	save.save_to_file(save_subdir)

func load_game(save_subdir : String):
	# load data
	var save = EventSave.load_from_file(save_subdir)
	event_occurred_dict = str_to_var(save.event_occurred_dict)
	
	joe_stage = save.joe_stage
	nestor_stage = save.nestor_stage
	
	# if any events are missing from event_occurred_dict, add them
	
	# for each event ID in the main dictionary, which is NOT saved between sessions:
	for key in event_dictionary:
		# if the just-loaded event_occurred_dict does *NOT* have that key:
		if !event_occurred_dict.has(key):
			# add it as an event that hasn't occurred (because it clearly hasn't)
			event_occurred_dict.merge({key : false})
	
	return

func _priority_sort(a : EventData, b : EventData) -> bool:
	return a.priority >= b.priority
