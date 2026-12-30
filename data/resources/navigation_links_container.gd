extends Node3D
class_name NavigationLinksContainer
@export var nav_links: Array[NavigationLink3D] = []

func _ready() -> void:
	for nav_link in get_children():
		if nav_link is NavigationLink3D:
			nav_links.append(nav_link)
