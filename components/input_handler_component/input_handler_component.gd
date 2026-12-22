
## Componente encargado de gestionar la entrada del jugador.
##
## Captura las acciones de salto y dash mediante eventos de entrada y emite
## señales para notificar a otros componentes.
## También proporciona métodos para obtener el vector de movimiento del jugador,
## tanto en coordenadas locales como relativo a la orientación de una cámara.
extends Node
class_name InputHandlerComponent


## Indica si el componente de entrada está habilitado.
@export var is_enable := true

@export var input_buffer_durations: Dictionary = {
	"jump": 0.2,
	"dash": 0.2,
	"attack": 0.2
}
var flag := true

## Señal emitida cuando el jugador presiona la acción de salto.
signal jump_pressed

## Señal emitida cuando el jugador presiona la acción de dash.
signal dash_pressed

signal attack_pressed

var input_buffers: Dictionary = {}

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


## Procesa los eventos de entrada que no han sido manejados por otros nodos.
##
## Comprueba si el jugador ha presionado las acciones de salto o dash
## y emite la señal correspondiente para notificar a los componentes suscritos.
##
## @param event: Evento de entrada recibido por el sistema de Godot.
func _unhandled_input(event: InputEvent) -> void:
	if !is_enable:
		return
	
	if event.is_action_pressed("jump"):
		jump_pressed.emit()
	
	elif event.is_action_pressed("dash"):
		dash_pressed.emit()

	elif event.is_action_pressed("attack"):
		attack_pressed.emit()

## Obtiene el vector de movimiento a partir de las acciones de entrada del jugador.
##
## Utiliza Input.get_vector() para combinar las acciones de movimiento
## horizontal y vertical en un Vector2 normalizado.
##
## Las acciones utilizadas son:
## - move_left: Movimiento hacia la izquierda.
## - move_right: Movimiento hacia la derecha.
## - move_forward: Movimiento hacia adelante.
## - move_back: Movimiento hacia atrás.
##
## @return Vector2: Vector de dirección de movimiento del jugador.
func get_movement_vector() -> Vector2:
	if !is_enable:
		return Vector2.ZERO
	
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return input

func set_coyote_time():
	pass

## Obtiene el vector de movimiento relativo a la orientación de una cámara.
##
## Convierte las entradas del jugador en una dirección 3D tomando como referencia
## los vectores forward y right de la cámara.
## Posteriormente normaliza la dirección y devuelve sus componentes horizontales
## en un Vector2.
##
## Esto permite que el personaje se mueva en función de la orientación de la cámara,
## independientemente de la rotación del mundo.
##
## @param camera_basis: Basis que representa la orientación de la cámara.
##
## @return Vector2: Dirección horizontal de movimiento relativa a la cámara.
func get_movement_vector_with_camera(camera_basis: Basis) -> Vector2:
	if !is_enable:
		return Vector2.ZERO
	
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -camera_basis.z.normalized()
	var right := camera_basis.x.normalized()
	var direction: Vector3 = forward * -input.y + right * input.x
	direction = direction.normalized()
	return Vector2(direction.x, direction.z)
