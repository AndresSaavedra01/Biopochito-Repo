extends Node
class_name  MovementComponent
@export var character : CharacterBody3D
@export var visual_node: Node3D
@export var max_velocity := 10.0
@export var acceleration := 28.0
@export var deceleration := 28.0
@export var gravity := 9.8
@export var jump_force := 5.0
@export var rotation_speed := 12.0
var is_moving := false


func move_in_direction(vector: Vector2, delta: float) -> void:
	if !character:
		return
	
	var direction := Vector3(vector.x, 0.0, vector.y)
	is_moving = direction !=  Vector3.ZERO
	var target_velocity := Vector3.ZERO
	var horizontal_velocity := Vector3(character.velocity.x, 0.0, character.velocity.z)
	
	if is_moving:
		direction = direction.normalized()
		target_velocity = direction * max_velocity
		rotate_visual_node(vector, delta)
		horizontal_velocity = horizontal_velocity.move_toward(target_velocity, acceleration * delta)
	else:
		horizontal_velocity = horizontal_velocity.move_toward(target_velocity, deceleration * delta)
	
	character.velocity.x = horizontal_velocity.x
	character.velocity.z = horizontal_velocity.z

func apply_gravity(delta: float) -> void:
	if character and not character.is_on_floor():
		character.velocity.y -= gravity * delta
	elif character and character.velocity.y < 0:
		character.velocity.y = 0.0

func jump() -> void:
	if character and character.is_on_floor():
		character.velocity.y = jump_force

func rotate_visual_node(diretion: Vector2, delta: float) -> void:
	var target_angle := atan2(-diretion.x, -diretion.y)
	visual_node.rotation.y = lerp_angle(visual_node.rotation.y, target_angle, rotation_speed * delta)
