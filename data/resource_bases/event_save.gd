extends Resource
class_name EventSave

@export var joe_stage : EventFlags.JoeStages
@export var nestor_stage : EventFlags.NestorStages
@export var event_occurred_dict : String

func _init():
	joe_stage = EventFlags.joe_stage
	nestor_stage = EventFlags.joe_stage
	event_occurred_dict = var_to_str(EventFlags.event_occurred_dict)

static func save_game_path(save_subdir):
	return "user://%s/event_save.tres" % save_subdir

func save_to_file(save_subdir : String):
	# save event_ocurred_dict to file
	ResourceSaver.save(self, save_game_path(save_subdir))

static func load_from_file(save_subdir : String):
	return ResourceLoader.load(save_game_path(save_subdir))
