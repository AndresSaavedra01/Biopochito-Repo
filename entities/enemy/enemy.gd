extends CharacterBody3D
class_name Enemy

@onready var movement_component: MovementComponent = $MovementComponent
@onready var enemy_model: EnemyModel = $Body/enemy_model
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@export var nav_links: Array[NavigationLink3D] = []
@export var link_trigger_distance := 0.3

var player: Player
var is_attacking := false
var direction: Vector3

var is_jumping := false
var has_left_ground := false
var jump_direction := Vector3.ZERO


func _physics_process(delta: float) -> void:
	if is_jumping:
		_process_jump(delta)
		move_and_slide()
		return

	if player:
		nav_agent.target_position = player.global_position
		var next_pos = nav_agent.get_next_path_position()

		var link = _get_link_at_position(next_pos)
		if link:
			var target = link.global_transform * link.end_position
			_start_jump(target)
			return

		direction = (next_pos - global_position).normalized()
		nav_agent.velocity = direction
	else:
		direction = Vector3.ZERO

	if is_attacking:
		direction = Vector3.ZERO
		enemy_model.play_attack()

	movement_component.apply_gravity(delta)
	if movement_component.is_moving:
		enemy_model.play_run()
	else:
		enemy_model.play_idle()
	move_and_slide()


func _get_link_at_position(pos: Vector3) -> NavigationLink3D:
	for link in nav_links:
		var link_start = link.global_transform * link.start_position
		if link_start.distance_to(pos) < link_trigger_distance:
			return link
	return null


func _start_jump(target_position: Vector3) -> void:
	jump_direction = target_position - global_position
	jump_direction.y = 0.0
	jump_direction = jump_direction.normalized()

	is_jumping = true
	has_left_ground = false
	nav_agent.avoidance_enabled = false

	movement_component.jump()


func _process_jump(delta: float) -> void:
	movement_component.apply_gravity(delta)
	movement_component.move_in_direction(Vector2(jump_direction.x, jump_direction.z), delta)

	if not has_left_ground:
		if not is_on_floor():
			has_left_ground = true
	elif is_on_floor():
		is_jumping = false
		has_left_ground = false
		nav_agent.avoidance_enabled = true


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body


func _on_attack_area_body_entered(body: Node3D) -> void:
	is_attacking = true


func _on_attack_area_body_exited(body: Node3D) -> void:
	is_attacking = false


func _on_navigation_agent_3d_velocity_computed(safe_velocity: Vector3) -> void:
	if is_jumping:
		return
	movement_component.move_in_direction(Vector2(safe_velocity.x, safe_velocity.z), get_physics_process_delta_time())
