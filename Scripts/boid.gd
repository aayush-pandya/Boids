extends CharacterBody2D

@export var rotation_speed = 0.01

var boids_seen = []
var num_boids_seen = 0

var avg_heading: float = 0
var avg_pos: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	avg_heading = 0
	avg_pos = Vector2.ZERO
	
	num_boids_seen = len(boids_seen)
	for boid in boids_seen:
		if boid == self:
			continue
	
		avg_heading += boid.rotation_degrees
		avg_pos += boid.global_position
		print(avg_heading, "    ", num_boids_seen)
	
	# alignment
	avg_heading = (avg_heading / num_boids_seen) if num_boids_seen > 0 else rotation_degrees
	rotation_degrees = lerp(rotation_degrees, avg_heading, rotation_speed * delta)

	# cohesion
	avg_pos = (avg_pos / num_boids_seen) if num_boids_seen > 0 else position
	#global_position += lerp(global_position, avg_pos, 0.0001)

# adds and removes boids to only keep track of those in view
func _on_vision_area_entered(area: Area2D) -> void:
	boids_seen.append(area.get_parent())

func _on_vision_area_exited(area: Area2D) -> void:
	boids_seen.erase(area.get_parent())
