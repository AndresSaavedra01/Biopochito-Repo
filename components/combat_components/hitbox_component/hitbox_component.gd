extends Area3D
class_name HitBoxComponent

@export var damage := 10.0
@export var active_time := 0.5
@onready var collision: CollisionShape3D = $CollisionShape3D
var timer: Timer
var is_active := false

func _ready() -> void:
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_on_timer_timeout)
	timer.one_shot = true
	collision.debug_color = Color.YELLOW
	collision.disabled = true

func active():
	if is_active:
		return
	is_active = true
	timer.start(active_time)
	collision.disabled = false

func _on_timer_timeout() -> void:
	is_active = false
	collision.disabled = true
