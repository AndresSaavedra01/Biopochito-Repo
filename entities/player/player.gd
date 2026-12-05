extends CharacterBody3D
class_name Player

@export var move_component : MovementComponent
@export var input_component : InputHandlerComponent
@export var camera_manager : CameraManager

func _physics_process(delta: float) -> void:
	var input_direction : Vector2
	if camera_manager:
		input_direction = input_component.get_movement_vector_with_camera(camera_manager.get_camera_global_basis())
	else :
		input_direction = input_component.get_movement_vector()
	
	move_component.apply_gravity(delta)
	move_component.move_in_direction(input_direction, delta)
	move_and_slide()


func _on_input_handler_component_jump_pressed() -> void:
	move_component.jump()


func _on_input_handler_component_dash_pressed() -> void:
	pass # Replace with function body.
