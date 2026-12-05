extends Node3D
class_name CameraManager
@export var target : CharacterBody3D
@export var mouse_sensitivity := 0.06
@export var height_margen := 0.1
@export var smooth_speed := 10.0
@onready var spring_arm := $SpringArm3D
@onready var camera_3d := $SpringArm3D/Camera3D
var h_rotation := 0.0
var v_rotation := 0.0
var min_vertical_rotation := -60.0
var max_vertical_rotation := 55.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED :
		_camera_rotation(event.relative.normalized())
	

func _physics_process(delta: float) -> void:
	if target:
		var weight := 1.0 - exp(-smooth_speed * delta)
		global_position.x = lerp(global_position.x, target.global_position.x, weight) 
		global_position.z = lerp(global_position.z, target.global_position.z, weight)
		if target.is_on_floor():
			global_position.y = lerp(global_position.y + height_margen, target.global_position.y, weight)

func _camera_rotation(mouse_vector: Vector2) -> void:
	h_rotation -= mouse_vector.x * mouse_sensitivity
	rotation.y = h_rotation
	v_rotation -= mouse_vector.y * mouse_sensitivity
	spring_arm.rotation.x = clamp(v_rotation, deg_to_rad(min_vertical_rotation), deg_to_rad(max_vertical_rotation))

func get_camera_global_basis() -> Basis:
	return camera_3d.global_basis
