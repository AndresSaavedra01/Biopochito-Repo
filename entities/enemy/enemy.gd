extends CharacterBody3D
class_name Enemy

@onready var movement_component: MovementComponent = $MovementComponent
@onready var enemy_model: EnemyModel = $Body/enemy_model
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@export var enemy_ia : EnemyIaComponent
@export var link_trigger_distance := 0.2
@export var nav_links_container: NavigationLinksContainer

var player: Player
var direction: Vector3
var jump_direction := Vector3.ZERO
var is_attacking := false
var is_jumping := false


func _physics_process(delta: float) -> void:
	
	movement_component.apply_gravity(delta)
	
	if is_jumping:
		print("saltando")
		movement_component.move_in_direction(Vector2(jump_direction.x, jump_direction.z), delta)
		move_and_slide()
		
		if is_on_floor() and velocity.y <= 0.0:
			is_jumping = false
		return
	
	direction = enemy_ia.get_diretion_to_move()
	movement_component.move_in_direction(Vector2(direction.x, direction.z), delta)

	if is_attacking:
		direction = Vector3.ZERO
		enemy_model.play_attack()

	if movement_component.is_moving:
		enemy_model.play_run()
	else:
		enemy_model.play_idle()
	move_and_slide()


func start_jump(target_position: Vector3) -> void:
	jump_direction = target_position - global_position
	jump_direction.y = 0.0
	jump_direction = jump_direction.normalized()
	is_jumping = true
	movement_component.jump()

func get_nav_links():
	return nav_links_container.nav_links


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body
		enemy_ia.player = body


func _on_navigation_agent_3d_target_reached() -> void:
	pass


func _on_attack_area_body_entered(body: Node3D) -> void:
	is_attacking = true


func _on_attack_area_body_exited(body: Node3D) -> void:
	is_attacking = false
