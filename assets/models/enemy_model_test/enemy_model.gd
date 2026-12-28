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
