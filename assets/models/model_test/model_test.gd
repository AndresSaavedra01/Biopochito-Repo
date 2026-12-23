extends Node3D
class_name ModelTest
@onready var animation_tree: AnimationTree = $AnimationTree
var state_machine : AnimationNodeStateMachinePlayback
var current_animation := "none"
var in_animation := false


func _ready() -> void:
	state_machine = animation_tree.get("parameters/StateMachine/playback")


func play_idle() -> void:
	state_machine.travel("idle")

func play_run() -> void:
	state_machine.travel("run")

func play_jump() -> void:
	state_machine.travel("jump")

func play_fall() -> void:
	state_machine.travel("fall")

func play_meele_attack() -> void:
	animation_tree.set("parameters/meele_attack/request", 1)

func play_range_attack() -> void:
	animation_tree.set("parameters/range_ttack/request", 1)

func play_roll() -> void:
	animation_tree.set("parameters/roll/request", 1)
	var tween = get_tree().create_tween()
	tween.tween_property(self, "rotation_degrees:x", rotation_degrees.x - 360, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)



func is_current_animation(name_animation: String) -> bool:
	return name_animation == current_animation  

func _on_animation_tree_animation_finished(anim_name: StringName) -> void:
	current_animation = "none"
	in_animation =  false

func _on_animation_tree_animation_started(anim_name: StringName) -> void:
	current_animation = anim_name
	in_animation =  true
