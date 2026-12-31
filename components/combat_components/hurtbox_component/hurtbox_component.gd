extends Area3D
class_name HurtBoxComponent

@export var chances_timer := 0.1
@export var invunerability_time := 0.2
@onready var collision: CollisionShape3D = $CollisionShape3D
var hitbox_entered : Array[HitBoxComponent]
var timer: Timer
var is_invulnerable := false
signal hurt

func _ready() -> void:
	timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(_on_timer_timeout)
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _process(delta: float) -> void:
	for hitbox in hitbox_entered:
		if !is_invulnerable:
			hurt.emit()

func _on_timer_timeout():
	is_invulnerable = false

func _on_area_entered(area: Area3D) -> void:
	print(area)
	if area is HitBoxComponent and !is_invulnerable:
		hurt.emit()
		##hitbox_entered.append(area)
		is_invulnerable = true
		timer.start(invunerability_time)

func _on_area_exited(area: Area3D) -> void:
	print(area)
	if area is HitBoxComponent:
		hitbox_entered.erase(area)
