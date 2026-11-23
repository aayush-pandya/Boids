extends CharacterBody2D

@export var BOID_SPEED := 2
@export var MIN_BOID_DISTANCE := 60

var boids_seen := []
var num_boids_seen := 0
var direction := Vector2(1, 0)

var avg_heading := Vector2(1, 0)
var avg_pos := Vector2.ZERO
var separation_vec: Vector2

func _physics_process(delta: float) -> void:
	rotation = Vector2.UP.angle_to(direction)
	var collision: KinematicCollision2D = move_and_collide(direction * BOID_SPEED)
	
	if !collision:
		direction = boid_alg()
		return
	
	# bounces boids off of walls just temporarily
	if collision.get_collider() is TileMapLayer:
		direction = (collision.get_position() - collision.get_normal()).direction_to(position)
		direction = direction.normalized()
	
	#print("rënuíß")
	pass

func boid_alg():
	avg_heading = direction
	avg_pos = Vector2.ZERO
	separation_vec = Vector2.ZERO
	
	num_boids_seen = len(boids_seen)
	for boid in boids_seen:
		# heading + cohesion
		avg_heading += boid.direction
		avg_pos += boid.position
		
		# separation
		var sep_distance = self.position.distance_to(boid.position)
		if sep_distance < MIN_BOID_DISTANCE:
			separation_vec -= (boid.position - self.position).normalized() * (MIN_BOID_DISTANCE / sep_distance)
	
	if num_boids_seen < 1:
		return direction
	
	# finds the average
	avg_heading /= num_boids_seen
	avg_pos /= num_boids_seen
	
	# finds vector form current pos to avg_pos (center of nearest boids)
	var center_pos_vec = position.direction_to(avg_pos)
	
	var boid_force = (
		separation_vec * 0.5 +
		avg_heading * 5
	)
	return (direction + boid_force).normalized()

# adds and removes boids to only keep track of those in view
func _on_vision_body_entered(body: Node2D) -> void:
	if body != self and body.is_in_group("boids"):
		boids_seen.append(body)

func _on_vision_body_exited(body: Node2D) -> void:
	if body.is_in_group("boids"):
		boids_seen.erase(body)

#avg_heading = 0
	#avg_pos = Vector2.ZERO
	#
	#num_boids_seen = len(boids_seen)
	#for boid in boids_seen:
		#if boid == self:
			#continue
	#
		#avg_heading += boid.rotation_degrees
		#avg_pos += boid.global_position
		#print(avg_heading, "    ", num_boids_seen)
	#
	## alignment
	#avg_heading = (avg_heading / num_boids_seen) if num_boids_seen > 0 else rotation_degrees
	#rotation_degrees = lerp(rotation_degrees, avg_heading, rotation_speed * delta)
#
	## cohesion
	#avg_pos = (avg_pos / num_boids_seen) if num_boids_seen > 0 else position
	##global_position += lerp(global_position, avg_pos, 0.0001)
