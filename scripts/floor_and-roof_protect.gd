extends Area2D

@onready var collision_shape_2d = $CollisionShape2D

@onready var killzone = $".."

var has_left = false

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_body_entered(body):
	print("entered")
	await get_tree().create_timer(1).timeout
	print("has left ? ", has_left)
	if !has_left:
		print("call kill")
		killzone._on_body_entered(body)
		_on_body_entered(body)


func _on_body_exited(body):
	print("left")
	has_left = true;
