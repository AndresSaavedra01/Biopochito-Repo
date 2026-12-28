## Componente encargado de gestionar la entrada del jugador.
##
## Captura las acciones de salto y dash mediante eventos de entrada y emite
## señales para notificar a otros componentes.
## También proporciona métodos para obtener el vector de movimiento del jugador,
## tanto en coordenadas locales como relativo a la orientación de una cámara.
extends Node
class_name InputHandlerComponent

@export var is_enable := true

@export var input_buffer_durations: Dictionary = {
	"jump": 0.2,
	"dash": 0.2,
	"attack": 0.2,
	"aim" : 0.2,
}

signal jump_pressed

signal dash_pressed

signal attack_pressed

signal aim_pressed

signal aim_released

signal shoot_pressed

signal shoot_released

var input_buffers: Dictionary = {}

var in_aim := false

func _ready() -> void:
	for action in input_buffer_durations:
		input_buffers[action] = 0.0


func buffer_input(action: String) -> void:
	if input_buffers.has(action):
		input_buffers[action] = input_buffer_durations[action]

func has_buffered_input(action: String) -> bool:
	return input_buffers.get(action, 0.0) > 0.0

func consume_buffer(action: String) -> void:
	if input_buffers.has(action):
		input_buffers[action] = 0.0

func _physics_process(delta: float) -> void:
	for action in input_buffers:
		if input_buffers[action] > 0.0:
			input_buffers[action] = maxf(
			input_buffers[action] - delta,
			0.0)


func _unhandled_input(event: InputEvent) -> void:
	if !is_enable:
		return
	
	if event.is_action_pressed("jump"):
		jump_pressed.emit()
	
	elif event.is_action_pressed("dash"):
		dash_pressed.emit()

	elif event.is_action_pressed("attack"):
		if in_aim:
			shoot_pressed.emit()
		else: 
			attack_pressed.emit()
	
	elif event.is_action_released("attack") and in_aim:
		shoot_released.emit()
	
	elif event.is_action_pressed("aim"):
		aim_pressed.emit()
		in_aim = true
	elif event.is_action_released("aim"):
		aim_released.emit()
		in_aim = false

func get_movement_vector() -> Vector2:
	if !is_enable:
		return Vector2.ZERO
	
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return input

func set_coyote_time():
	pass


func get_movement_vector_with_camera(camera_basis: Basis) -> Vector2:
	if !is_enable:
		return Vector2.ZERO
	
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -camera_basis.z.normalized()
	var right := camera_basis.x.normalized()
	var direction: Vector3 = forward * -input.y + right * input.x
	direction = direction.normalized()
	return Vector2(direction.x, direction.z)
