extends Node2D

var boid = preload("res://scenes/boid.tscn")

func _unhandled_input(event: InputEvent) -> void:
	var mouse_pos = get_global_mouse_position()
	
	if event.is_action_pressed("ui_accept"):
		var instance = boid.instantiate()
		add_child(instance)
		instance.global_position = mouse_pos
		instance.direction = Vector2(
			randf_range(-1, 1),
			randf_range(-1, 1)
		).normalized()
		#instance.scale = Vector2(0.25, 0.25)
		instance.add_to_group("boids")
