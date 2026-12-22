
## Entidad encargada de orquestar los diferentes componentes y subentidades
## necesarios para representar y controlar al jugador.
##
## Esta clase representa al jugador dentro del mundo 3D y centraliza la comunicación
## entre los componentes de entrada, movimiento y cámara.
##
## Se encarga de obtener las entradas del jugador, convertirlas en direcciones
## de movimiento relativas a la cámara cuando esta se encuentra disponible,
## aplicar las operaciones de movimiento correspondientes y gestionar las acciones
## de salto y dash mediante la conexión de señales.
##
## Al extender CharacterBody3D, utiliza su propiedad velocity y el método
## move_and_slide() para gestionar el desplazamiento físico del personaje.
class_name Player
extends CharacterBody3D


@export_category("Dependencias")

## Referencia al componente encargado de gestionar el movimiento del personaje.
## Permite controlar la aceleración, desaceleración, gravedad, salto y dash.
@export var move_component: MovementComponent

## Referencia al componente encargado de interpretar las entradas del jugador.
## Proporciona los vectores de movimiento y emite señales para las acciones de salto y dash.
@export var input_component: InputHandlerComponent

## Referencia al administrador de cámara.
## Permite obtener la orientación global de la cámara para calcular
## direcciones de movimiento relativas a su perspectiva.
@export var camera_manager: CameraManager


## Referencia al nodo que representa visualmente el cuerpo del personaje.
@onready var body: ModelTest = $model_test


## Inicializa la entidad Player y establece las conexiones entre sus componentes.
##
## Comprueba que las dependencias necesarias hayan sido asignadas correctamente.
## Posteriormente, conecta las señales de salto y dash del componente de entrada
## con los métodos encargados de ejecutar dichas acciones en el componente de movimiento.
##
## Antes de realizar cada conexión, comprueba que la señal no esté conectada
## previamente para evitar conexiones duplicadas.
func _ready() -> void:
	assert(input_component, "missing dependency input_component")
	assert(move_component, "missing dependency move_component")
	assert(camera_manager, "missing dependency camera_manager")
	
	if !input_component.dash_pressed.is_connected(_on_input_handler_component_dash_pressed):
		input_component.dash_pressed.connect(_on_input_handler_component_dash_pressed)
	
	if !input_component.jump_pressed.is_connected(_on_input_handler_component_jump_pressed):
		input_component.jump_pressed.connect(_on_input_handler_component_jump_pressed)


## Procesa la lógica de movimiento del jugador durante cada frame de física.
##
## Obtiene el vector de movimiento proporcionado por InputHandlerComponent.
## Si existe un administrador de cámara, utiliza su orientación global para
## calcular una dirección de movimiento relativa a la perspectiva de la cámara.
## De lo contrario, obtiene el vector de movimiento convencional.
##
## Posteriormente, delega la aplicación de gravedad y el cálculo del movimiento
## horizontal a MovementComponent.
## Finalmente, utiliza move_and_slide() para aplicar el desplazamiento
## del CharacterBody3D utilizando su propiedad velocity.
##
## @param delta: Tiempo transcurrido desde el último frame de física.
func _physics_process(delta: float) -> void:
	var input_direction: Vector2
	
	if camera_manager:
		input_direction = input_component.get_movement_vector_with_camera(camera_manager.get_camera_global_basis())
	else:
		input_direction = input_component.get_movement_vector()
	
	move_component.apply_gravity(delta)
	move_component.move_in_direction(input_direction, delta)
	control_animations()
	bufferers_handler()
	move_and_slide()


func control_animations() -> void:
	if move_component.is_moving:
		body.play_run()
	else :
		body.play_idle()
	
	if velocity.y > 0:
		body.play_jump()
	elif !is_on_floor() :
		body.play_fall()

func bufferers_handler():
	if input_component.has_buffered_input("jump") and is_on_floor() and !body.in_animation:
		move_component.jump()
		input_component.consume_buffer("jump")
	
	if input_component.has_buffered_input("dash") and is_on_floor() and !body.in_animation:
		move_component.dash()
		body.play_roll()
		input_component.consume_buffer("dash")
	
	if input_component.has_buffered_input("attack") and !body.in_animation:
		body.play_meele_attack()
		input_component.consume_buffer("attack")
	

## Gestiona la acción de salto del jugador.
##
## Este método está conectado a la señal jump_pressed de InputHandlerComponent.
## Cuando se emite dicha señal, delega la ejecución del salto a MovementComponent.
func _on_input_handler_component_jump_pressed() -> void:
	input_component.buffer_input("jump")




## Gestiona la acción de dash del jugador.
##
## Este método está conectado a la señal dash_pressed de InputHandlerComponent.
## Cuando se emite dicha señal, delega la ejecución del dash a MovementComponent.
func _on_input_handler_component_dash_pressed() -> void:
	input_component.buffer_input("dash")

func _on_input_handler_component_attack_pressed() -> void:
	input_component.buffer_input("attack")
