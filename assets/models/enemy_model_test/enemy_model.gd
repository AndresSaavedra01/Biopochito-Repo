extends Node3D
class_name  EnemyModel

@onready var animation_tree: AnimationTree = $AnimationTree
var state_machine : AnimationNodeStateMachinePlayback

func _ready() -> void:
	state_machine = animation_tree.get("parameters/StateMachine/playback")

func play_idle() -> void:
	state_machine.travel("idle")

func play_run() -> void:
	state_machine.travel("run")

func play_attack() -> void:
	if !animation_tree.get("parameters/OneShot/active"):
		animation_tree.set("parameters/OneShot/request", 1)
