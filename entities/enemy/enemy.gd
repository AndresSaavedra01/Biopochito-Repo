extends CharacterBody3D
class_name Enemy

@onready var movement_component: MovementComponent = $MovementComponent
@onready var enemy_model: EnemyModel = $Body/enemy_model
@export var enemy_ia: EnemyIaComponent
@export var hit_box: HitBoxComponent

var player: Player
var is_attacking := false


func _physics_process(delta: float) -> void:
	movement_component.apply_gravity(delta)
	var direction: Vector3 = enemy_ia.get_diretion_to_move()
	
	if is_attacking and not is_on_floor():
		direction = Vector3.ZERO
	
	movement_component.move_in_direction(Vector2(direction.x, direction.z), delta)
	move_and_slide()
	_update_animation()


func _update_animation() -> void:
	if is_attacking:
		enemy_model.play_attack()
		is_attacking = false
	elif movement_component.is_moving:
		enemy_model.play_run()
	else:
		enemy_model.play_idle()


func start_jump() -> void:
	movement_component.jump()

func attack() -> void:
	is_attacking = true
	hit_box.active()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body
		enemy_ia.player = body
