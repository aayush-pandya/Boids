extends Node2D

@export var num_boids = 15

var boid = preload("res://scenes/boid.tscn")

func _unhandled_input(event: InputEvent) -> void:
	var mouse_pos = get_global_mouse_position()
	
	if event.is_action_pressed("ui_accept"):
		var instance = boid.instantiate()
		add_child(instance)
		instance.global_position = mouse_pos
		instance.rotation = randi_range(0, 360)
