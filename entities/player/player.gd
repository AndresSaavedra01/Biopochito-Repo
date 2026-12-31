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

@export var move_component: MovementComponent

@export var input_component: InputHandlerComponent

@export var health_component: HealthComponent

@export var camera_manager: CameraManager

@onready var body: ModelTest = $model_test

func _ready() -> void:
	assert(input_component, "missing dependency input_component")
	assert(move_component, "missing dependency move_component")
	assert(camera_manager, "missing dependency camera_manager")
	
	if !input_component.dash_pressed.is_connected(_on_input_handler_component_dash_pressed):
		input_component.dash_pressed.connect(_on_input_handler_component_dash_pressed)
	
	if !input_component.jump_pressed.is_connected(_on_input_handler_component_jump_pressed):
		input_component.jump_pressed.connect(_on_input_handler_component_jump_pressed)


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
	if input_component.has_buffered_input("jump") and is_on_floor() and !body.is_current_animation("roll"):
		move_component.jump()
		input_component.consume_buffer("jump")
	
	if input_component.has_buffered_input("dash") and is_on_floor() and !body.in_animation:
		move_component.dash()
		body.play_roll()
		input_component.consume_buffer("dash")
	
	if input_component.has_buffered_input("attack") and !body.in_animation:
		body.play_meele_attack()
		input_component.consume_buffer("attack")
	
	

func _on_input_handler_component_jump_pressed() -> void:
	input_component.buffer_input("jump")

func _on_input_handler_component_dash_pressed() -> void:
	input_component.buffer_input("dash")

func _on_input_handler_component_attack_pressed() -> void:
	input_component.buffer_input("attack")

func _on_input_handler_component_aim_pressed() -> void:
	if !body.in_animation:
		body.play_aim(true)

func _on_input_handler_component_aim_released() -> void:
	body.play_aim(false)
	body.play_range_attack(false)


func _on_input_handler_component_shoot_pressed() -> void:
	if !body.in_animation:
		body.play_range_attack(true)


func _on_input_handler_component_shoot_released() -> void:
	body.play_range_attack(false)


func _on_hurt_box_component_hurt() -> void:
	health_component.take_damage(10)


func _on_health_component_dead() -> void:
	queue_free()
