extends AnimatedSprite2D

var tile_position := Vector2i(0, 0)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	position.x = 32 + tile_position.x * 64
	position.y = 32 + tile_position.y * 64
