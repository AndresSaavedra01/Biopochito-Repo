
## Entidad encargado de controlar el seguimiento y la orientación de la cámara del jugador.
##
## Este componente gestiona una cámara en tercera persona utilizando un SpringArm3D.
## Permite controlar la rotación horizontal y vertical mediante el mouse o un gamepad,
## además de realizar un seguimiento suave de la posición del personaje objetivo.
##
## También proporciona acceso a la orientación global de la cámara para permitir
## que otros componentes calculen direcciones de movimiento relativas a ella.
extends Node3D
class_name CameraManager


## Referencia al CharacterBody3D que la cámara debe seguir.
@export var target: CharacterBody3D

## Sensibilidad de rotación de la cámara al utilizar el mouse.
@export var mouse_sensitivity := 0.06

## Sensibilidad de rotación de la cámara al utilizar un gamepad.
@export var stick_sensitivity := 0.006

## Margen vertical utilizado para ajustar la posición de seguimiento de la cámara.
@export var height_margen := 0.1

## Velocidad de interpolación utilizada para suavizar el seguimiento del objetivo.
## Un valor mayor permite que la cámara alcance su posición objetivo más rápidamente.
@export var smooth_speed := 10.0


## Referencia al SpringArm3D encargado de controlar la distancia y la rotación
## de la cámara respecto al punto de origen del administrador.
@onready var spring_arm := $SpringArm3D

## Referencia a la cámara que representa la vista del jugador.
@onready var camera_3d := $SpringArm3D/Camera3D


## Almacena la rotación horizontal actual de la cámara en radianes.
var h_rotation := 0.0

## Almacena la rotación vertical actual de la cámara en radianes.
var v_rotation := 0.0

## Ángulo mínimo permitido para la rotación vertical de la cámara, expresado en grados.
var min_vertical_rotation := -60.0

## Ángulo máximo permitido para la rotación vertical de la cámara, expresado en grados.
var max_vertical_rotation := 55.0


## Inicializa el administrador de cámara.
##
## Captura el mouse para permitir controlar la orientación de la cámara
## mediante el movimiento del cursor.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Procesa las entradas utilizadas para controlar la orientación de la cámara.
##
## Detecta el movimiento del mouse cuando este se encuentra capturado
## y obtiene las entradas del gamepad para controlar la rotación.
## Ambos dispositivos utilizan sus respectivas sensibilidades.
##
## @param event: Evento de entrada recibido por el sistema de Godot.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_camera_rotation(event.relative, mouse_sensitivity)
	
	var stick := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	if stick.length() > 0.05:
		_camera_rotation(stick, stick_sensitivity)


## Actualiza la posición del administrador de cámara siguiendo al personaje objetivo.
##
## Utiliza interpolación exponencial para suavizar el desplazamiento horizontal
## de la cámara en los ejes X y Z.
## El seguimiento vertical se realiza únicamente cuando el personaje está en el suelo.
##
## @param delta: Tiempo transcurrido desde el último frame de física.
func _physics_process(delta: float) -> void:
	if target:
		var weight := 1.0 - exp(-smooth_speed * delta)
		global_position.x = lerp(global_position.x, target.global_position.x, weight)
		global_position.z = lerp(global_position.z, target.global_position.z, weight)
		
		if target.is_on_floor():
			global_position.y = lerp(global_position.y + height_margen, target.global_position.y, weight)


## Actualiza la rotación horizontal y vertical de la cámara.
##
## Normaliza el vector de entrada y aplica la sensibilidad correspondiente
## para modificar los ángulos de rotación.
## La rotación horizontal se aplica al administrador de cámara,
## mientras que la rotación vertical se aplica al SpringArm3D.
## El ángulo vertical se limita mediante los valores mínimo y máximo establecidos.
##
## @param direction: Vector2 que representa el desplazamiento de entrada.
## @param sensitivity: Sensibilidad aplicada al movimiento de entrada.
func _camera_rotation(direction: Vector2, sensitivity) -> void:
	direction = direction.normalized()
	h_rotation -= direction.x * sensitivity
	rotation.y = h_rotation
	v_rotation -= direction.y * sensitivity
	spring_arm.rotation.x = clamp(
		v_rotation,
		deg_to_rad(min_vertical_rotation),
		deg_to_rad(max_vertical_rotation)
	)


## Obtiene la orientación global actual de la cámara.
##
## Devuelve el Basis global de Camera3D, permitiendo que otros componentes
## utilicen sus vectores de orientación para calcular direcciones de movimiento
## relativas a la perspectiva de la cámara.
##
## @return Basis: Orientación global de la cámara.
func get_camera_global_basis() -> Basis:
	return camera_3d.global_basis
