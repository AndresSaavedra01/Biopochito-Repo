
## Componente encargado de gestionar el movimiento, salto, gravedad, rotación y dash de un CharacterBody3D.
##
## Este componente permite controlar el desplazamiento horizontal del personaje mediante
## aceleración y desaceleración progresivas. También gestiona el salto, la aplicación de
## gravedad, la orientación del modelo visual y una habilidad de dash con tiempo de recarga.
class_name MovementComponent
extends Node


@export_category("Dependencias")

## Referencia al CharacterBody3D cuyo movimiento será controlado por este componente.
@export var character: CharacterBody3D

## Referencia al nodo visual del personaje.
## Se utiliza para controlar la rotación y determinar la dirección del dash.
@export var visual_node: Node3D


@export_category("Valores")

## Velocidad horizontal máxima que puede alcanzar el personaje.
@export var max_velocity := 10.0

## Intensidad de la aceleración utilizada para alcanzar la velocidad máxima.
## Un valor mayor permite alcanzar la velocidad máxima en menos tiempo.
@export var acceleration := 28.0

## Intensidad de la desaceleración utilizada para detener progresivamente al personaje
## cuando no recibe una dirección de movimiento.
@export var deceleration := 28.0

## Fuerza de gravedad aplicada al personaje mientras se encuentra en el aire.
@export var gravity := 9.8

## Fuerza vertical aplicada al personaje al ejecutar un salto.
@export var jump_force := 5.0

## Velocidad horizontal aplicada al personaje durante el dash.
@export var dash_velocity := 20.0

## Duración del dash en segundos.
## Al finalizar este tiempo, se permite volver a ejecutar la habilidad.
@export var dash_time := 0.5

## Velocidad de interpolación utilizada para rotar el modelo visual
## hacia la dirección del movimiento.
@export var rotation_speed := 12.0


## Temporizador encargado de controlar la duración del dash.
var timer: Timer = Timer.new()

## Indica si el personaje está recibiendo una dirección de movimiento.
var is_moving := false

var is_jumping := false
## Indica si el personaje tiene permitido ejecutar un dash.
var can_dash := true

var can_move := true
## Almacena la velocidad horizontal actual del personaje.
## Se utiliza para calcular progresivamente la aceleración y desaceleración.
var horizontal_velocity := Vector3.ZERO


## Inicializa el componente y configura sus dependencias.
##
## Comprueba que las referencias necesarias hayan sido asignadas.
## También agrega y configura el temporizador encargado de finalizar el dash.
func _ready() -> void:
	assert(character, "missing dependency character")
	assert(visual_node, "missing dependency visual_node")
	
	add_child(timer)
	timer.one_shot = true
	timer.timeout.connect(_end_dash)


## Gestiona el movimiento horizontal del personaje en una dirección determinada.
##
## Convierte el vector de entrada 2D en una dirección 3D, calcula la velocidad
## objetivo y aplica aceleración o desaceleración progresiva.
## También actualiza la orientación del modelo visual cuando existe movimiento.
##
## @param vector: Dirección de movimiento recibida mediante un Vector2.
## @param delta: Tiempo transcurrido desde el último frame.
func move_in_direction(vector: Vector2, delta: float) -> void:
	var direction := Vector3(vector.x, 0.0, vector.y)
	is_moving = direction != Vector3.ZERO
	var target_velocity := Vector3.ZERO
	horizontal_velocity = Vector3(character.velocity.x, 0.0, character.velocity.z)
	
	if is_moving:
		direction = direction.normalized()
		target_velocity = direction * max_velocity
		rotate_visual_node(vector, delta)
		horizontal_velocity = horizontal_velocity.move_toward(target_velocity, acceleration * delta)
	else:
		horizontal_velocity = horizontal_velocity.move_toward(target_velocity, deceleration * delta)
	
	character.velocity.x = horizontal_velocity.x
	character.velocity.z = horizontal_velocity.z



## Aplica gravedad al personaje cuando se encuentra en el aire.
##
## Si el personaje no está en el suelo, reduce su velocidad vertical
## en función de la gravedad y del tiempo transcurrido.
## Si está en el suelo y su velocidad vertical es negativa, la establece en cero.
##
## @param delta: Tiempo transcurrido desde el último frame.
func apply_gravity(delta: float) -> void:
	if character and not character.is_on_floor():
		character.velocity.y -= gravity * delta
	elif character and character.velocity.y < 0:
		character.velocity.y = 0.0


## Ejecuta el salto del personaje.
##
## Comprueba que el personaje se encuentre en el suelo antes de aplicar
## la fuerza vertical definida en jump_force.
func jump() -> void:
	if character and character.is_on_floor():
		character.velocity.y = jump_force


## Ejecuta un dash en la dirección hacia la que está orientado el modelo visual.
##
## Comprueba que el dash esté disponible antes de ejecutarlo.
## Calcula la dirección utilizando el eje frontal del nodo visual,
## aplica la velocidad del dash y activa el temporizador.
## Mientras el temporizador está activo, no se permite ejecutar otro dash.
func dash() -> void:
	if !can_dash:
		return
	
	var direction = -visual_node.basis.z
	direction = direction.normalized()
	timer.start(dash_time)
	
	character.velocity.x = direction.x * dash_velocity
	character.velocity.z = direction.z * dash_velocity
	can_dash = false


## Finaliza el estado de espera del dash y permite volver a ejecutarlo.
##
## Este método se invoca automáticamente cuando el temporizador termina.
func _end_dash():
	can_dash = true


## Rota progresivamente el modelo visual hacia la dirección de movimiento.
##
## Calcula el ángulo objetivo a partir del vector de entrada y utiliza
## lerp_angle para interpolar la rotación actual hacia dicho ángulo.
## Esto permite realizar giros suaves y evitar saltos bruscos de rotación.
##
## @param diretion: Dirección de movimiento recibida mediante un Vector2.
## @param delta: Tiempo transcurrido desde el último frame.
func rotate_visual_node(diretion: Vector2, delta: float) -> void:
	var target_angle := atan2(-diretion.x, -diretion.y)
	visual_node.rotation.y = lerp_angle(visual_node.rotation.y, target_angle, rotation_speed * delta)
