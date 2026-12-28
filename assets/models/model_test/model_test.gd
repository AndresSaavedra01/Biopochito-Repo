extends Node3D
class_name ModelTest
@onready var animation_tree: AnimationTree = $AnimationTree
@export var blend_speed := 5.0
var target_blend := 0.0
var current_blend := 0.0
var state_machine : AnimationNodeStateMachinePlayback
var current_animation := "none"
var in_animation := false
var aim_speed := 0.2
var shoot_flag

func _ready() -> void:
	state_machine = animation_tree.get("parameters/StateMachine/playback")


func _process(delta: float) -> void:
	current_blend = move_toward(current_blend, target_blend, blend_speed * delta)
	animation_tree.set("parameters/aim/blend_amount", current_blend)
	
	if !animation_tree.get("parameters/shoot/active") and animation_tree.get("parameters/aim/blend_amount"):
		if shoot_flag:
			animation_tree.set("parameters/shoot/request", 1)
		else: 
			if !animation_tree.get("parameters/shoot/active"):
				animation_tree.set("parameters/shoot/request", 2)


func play_idle() -> void:
	state_machine.travel("idle")

func play_run() -> void:
	state_machine.travel("run")

func play_jump() -> void:
	state_machine.travel("jump")

func play_fall() -> void:
	state_machine.travel("fall")

func play_aim(flag : bool) -> void:
	target_blend = flag


func play_meele_attack() -> void:
	animation_tree.set("parameters/meele_attack/request", 1)

func play_range_attack(flag: bool) -> void:
	shoot_flag = flag


func play_roll() -> void:
	animation_tree.set("parameters/roll/request", 1)
	var tween = get_tree().create_tween()
	tween.tween_property(self, "rotation_degrees:x", rotation_degrees.x - 360, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func is_current_animation(name_animation: String) -> bool:
	return name_animation == current_animation  


func _on_animation_tree_animation_started(anim_name: StringName) -> void:
	print("comenzo: " + anim_name)
	if anim_name != "aim":
		current_animation = anim_name
		in_animation =  true
	

func _on_animation_tree_animation_finished(anim_name: StringName) -> void:
	print("termino: " + anim_name)
	if anim_name != "aim":
		current_animation = "none"
		in_animation =  false
