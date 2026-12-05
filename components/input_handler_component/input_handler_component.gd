extends Node
class_name InputHandlerComponent

@export var is_enable := true
signal jump_pressed
signal dash_pressed

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		jump_pressed.emit()
	elif  event.is_action_pressed("dash"):
		dash_pressed.emit()



func get_movement_vector() -> Vector2:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return input

func get_movement_vector_with_camera(camera_basis: Basis) -> Vector2:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -camera_basis.z.normalized() 
	var right := camera_basis.x.normalized()
	var direction: Vector3 = forward * -input.y + right * input.x
	direction = direction.normalized()
	return Vector2(direction.x, direction.z)
