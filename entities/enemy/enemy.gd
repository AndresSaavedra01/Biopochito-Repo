extends CharacterBody3D
class_name Enemy

@onready var movement_component: MovementComponent = $MovementComponent
@onready var enemy_model: EnemyModel = $Body/enemy_model


func _physics_process(delta: float) -> void:
	var player : Player = get_tree().get_first_node_in_group("Player")
	var direction := (player.global_position - global_position).normalized()
	movement_component.move_in_direction(Vector2(direction.x, direction.z), delta)
	movement_component.apply_gravity(delta)
	if movement_component.is_moving:
		enemy_model.play_run()
	else:
		enemy_model.play_idle()
	move_and_slide()
