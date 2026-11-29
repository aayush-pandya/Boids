extends CharacterBody2D

@export_group("Boid Movement")
@export var BOID_SPEED := 2
@export var MIN_BOID_DISTANCE := 75
@export var MIN_OBSTACLE_DISTANCE := 90
@export var SMOOTHNESS := 0.1

@export_group("Tuning")
@export var SEPARATION_WEIGHT := 2.5
@export var HEADING_WEIGHT := 4.5
@export var COHESION_WEIGHT := 1.75
@export var OBSTACLE_AVOIDANCE_WEIGHT := 3.0

@onready var ray_cast: RayCast2D = $RayCast2D

var boids_seen := []
var num_boids_seen := 0

var direction := Vector2(1, 0)
var avg_heading := Vector2(1, 0)
var avg_pos := Vector2.ZERO
var separation_vec: Vector2
var obstacle_vec: Vector2

func _ready() -> void:
	MIN_BOID_DISTANCE *= MIN_BOID_DISTANCE

func _physics_process(_delta: float) -> void:
	rotation = Vector2.UP.angle_to(direction)
	var collision: KinematicCollision2D = move_and_collide(direction * BOID_SPEED)
	
	if !collision:
		direction = lerp(direction, boid_alg(), SMOOTHNESS)
		return
	
	# bounces boids off of obstacles just in case
	if collision.get_collider() is TileMapLayer:
		direction = (collision.get_position() - BOID_SPEED * collision.get_normal()).direction_to(position)
		direction = direction.normalized()

func boid_alg() -> Vector2:
	avg_heading = direction
	avg_pos = Vector2.ZERO
	separation_vec = Vector2.ZERO
	obstacle_vec = Vector2.ZERO
	var center_pos_vec = Vector2.ZERO
	
	# obstacle avoidance
	for i in range(0, 360, 3):
		obstacle_vec -= get_raycast(i) * SMOOTHNESS
	
	# main boid algorithm
	num_boids_seen = len(boids_seen)
	for boid in boids_seen:
		# heading + cohesion
		avg_heading += boid.direction
		avg_pos += boid.position
		
		# separation
		var sep_distance = position.distance_squared_to(boid.position)
		if sep_distance < (MIN_BOID_DISTANCE):
			separation_vec -= (boid.position - position).normalized() * (MIN_BOID_DISTANCE / sqrt(sep_distance))

	if num_boids_seen > 0:
		# finds the average
		avg_heading /= (num_boids_seen + 1)
		avg_pos /= num_boids_seen
		
		# finds vector form current pos to avg_pos (center of nearest boids)
		center_pos_vec = position.direction_to(avg_pos) * (1 - (position.distance_to(avg_pos) / $Vision/CollisionShape2D.shape.radius))
	
	return (
		direction + separation_vec.normalized() * SEPARATION_WEIGHT + avg_heading * HEADING_WEIGHT + center_pos_vec * COHESION_WEIGHT + obstacle_vec * OBSTACLE_AVOIDANCE_WEIGHT
	).normalized()

func get_raycast(deg: int) -> Vector2:
	ray_cast.target_position.x *= -1
	ray_cast.rotation_degrees = deg
	
	# basically a copy of the separation code
	ray_cast.force_raycast_update()
	if ray_cast.is_colliding():
		var obs_distance = position.distance_to(ray_cast.get_collision_point())
		return (ray_cast.get_collision_point() - position).normalized() * (MIN_OBSTACLE_DISTANCE / obs_distance)
	
	return Vector2.ZERO

# adds and removes boids to only keep track of those in view
func _on_vision_body_entered(body: Node2D) -> void:
	if body != self and body.is_in_group("boids"):
		boids_seen.append(body)

func _on_vision_body_exited(body: Node2D) -> void:
	if body.is_in_group("boids"):
		boids_seen.erase(body)
