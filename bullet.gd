extends Area2D
class_name Bullet

@export var speed: float = 600.0
@export var max_bounces: int = 5
var since: float = 0
var direction: Vector2 = Vector2.ZERO
var bounces_left: int

func _ready():
	bounces_left = max_bounces

func _physics_process(delta):
	since += delta
	var motion = direction * speed * delta
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + motion)
	var result = space_state.intersect_ray(query)

	if result:
		var normal: Vector2 = result.normal
		direction = direction.bounce(normal).normalized()
		global_position = result.position + direction * 2.0
		bounces_left -= 1
		if bounces_left < 0:
			queue_free()
	else:
		global_position += motion
	rotation = direction.angle()

func _on_body_entered(body):
	if body is Enemy:
		body.take_damage(1)
		queue_free()
	if body is Player and since > 0.2:
		body.take_damage(1)
		queue_free()
