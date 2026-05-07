extends Resource
class_name MapStatus

# Persistent map stuff

var lair_clear_statuses: Dictionary = {}
var location_known_statuses: Dictionary = {}
var player_position: Vector2
var currently_traveling: bool = false
var queued_event: EventData
var selected_location: String
var last_location: String
