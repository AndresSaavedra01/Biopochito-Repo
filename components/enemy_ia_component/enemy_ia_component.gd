extends Node
class_name EnemyIaComponent

@export var enemy: Enemy
@export var nav_agent: NavigationAgent3D
@export var drop_min_height := 0.5
@export var cadencia_ataque = 1.0

var max_landing_y := INF
var player: Player
var direction: Vector3
var safe_diretion: Vector3
var direction_in_air: Vector3
var is_crossing_link := false
var timer: Timer
var is_attacking := false

func _ready() -> void:
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_on_timer_timeout)
	if nav_agent:
		nav_agent.velocity_computed.connect(_on_velocity_computed)
		nav_agent.link_reached.connect(_on_link_reached)
		nav_agent.target_reached.connect(_on_target_reached)


func _physics_process(_delta: float) -> void:
	if is_crossing_link:
		_check_landing()
		return 

	if not player:
		direction = Vector3.ZERO
		safe_diretion = Vector3.ZERO
		return

	nav_agent.target_position = player.global_position
	var next_pos = nav_agent.get_next_path_position() 

	direction = (next_pos - enemy.global_position).normalized()
	nav_agent.velocity = direction


func get_diretion_to_move() -> Vector3:
	if is_crossing_link:
		return direction_in_air
	return safe_diretion

func _check_landing() -> void:
	if enemy.is_on_floor() and enemy.velocity.y <= 0.0 and enemy.global_position.y <= max_landing_y:
		is_crossing_link = false


func _on_link_reached(details: Dictionary) -> void:
	if is_crossing_link or not enemy.is_on_floor():
		return

	var entry: Vector3 = details["link_entry_position"]
	var exit: Vector3 = details["link_exit_position"]

	direction_in_air = exit - enemy.global_position
	direction_in_air.y = 0.0
	direction_in_air = direction_in_air.normalized()
	is_crossing_link = true

	var desnivel := entry.y - exit.y
	if desnivel > drop_min_height:
		max_landing_y = enemy.global_position.y - desnivel * 0.5
	else:
		max_landing_y = INF
		enemy.start_jump()


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	safe_diretion = safe_velocity.normalized()


func _on_target_reached() -> void:
	if !is_attacking:
		enemy.attack()
		is_attacking = true
		timer.start(cadencia_ataque)

func _on_timer_timeout() -> void:
	is_attacking = false
