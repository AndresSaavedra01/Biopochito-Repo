extends Node
class_name EnemyIaComponent

var player : Player
@export var enemy : Enemy
@export var nav_agent : NavigationAgent3D
@export var link_trigger_distance := 0.2
var is_attacking := false
var direction : Vector3
var safe_diretion : Vector3

func _ready() -> void:
	if nav_agent:
		nav_agent.velocity_computed.connect(_on_navigation_agent_velocity_computed)


func _physics_process(delta: float) -> void:
	if player:
		nav_agent.target_position = player.global_position
		var next_pos = nav_agent.get_next_path_position()
		var link = _get_link_at_position(next_pos)
		if link:
			var target = link.global_transform * link.end_position
			enemy.start_jump(target)
			return
		
		direction = (next_pos - enemy.global_position).normalized()
		nav_agent.velocity = direction
	else:
		direction = Vector3.ZERO
	

func get_diretion_to_move():
	return safe_diretion

func _get_link_at_position(pos: Vector3) -> NavigationLink3D:
	for link in enemy.get_nav_links():
		var link_start = link.global_transform * link.start_position
		if link_start.distance_to(pos) < link_trigger_distance:
			return link
	return null

func _on_navigation_agent_velocity_computed(safe_velocity: Vector3) -> void:
	safe_diretion = safe_velocity.normalized()
