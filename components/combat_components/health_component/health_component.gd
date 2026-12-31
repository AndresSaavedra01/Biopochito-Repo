extends Node
class_name  HealthComponent

@export var max_life := 100
@export var hurt_box : HurtBoxComponent
var current_life := max_life 
signal dead


func _process(delta: float) -> void:
	if current_life <= 0:
		dead.emit()


func take_damage(amount: int) -> void:
	current_life -= amount
