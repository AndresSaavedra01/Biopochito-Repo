extends Node3D
class_name EnemiesContainer

@export var navi_links_container : NavigationLinksContainer
var enemies : Array[Enemy]


func _ready() -> void:
	for enemy in get_children():
		if enemy is Enemy:
			##enemy.nav_links_container = navi_links_container
			enemies.append(enemy)
