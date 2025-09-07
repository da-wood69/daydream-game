extends CharacterBody2D
class_name Enemy

signal died(enemy: Enemy)

@export var speed: float = 100.0
@export var dash_speed: float = 400.0
@export var dash_chance: float = 0.001
@export var dash_duration: float = 0.3
@export var max_health: int = 3
var initial_scale: Vector2 = Vector2(0.25, 0.25)

var dash_timer: float = 0.0
var health: int
var target: Node2D
var die_of_hit: bool = false
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready():
	health = max_health
	target = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if not target or not visible:
		return
	
	var direction = (target.global_position - global_position).normalized()
	if dash_timer > 0:
		velocity = direction * dash_speed
		dash_timer -= delta
	else:
		if randf() < dash_chance:
			dash_timer = dash_duration
		velocity = direction * speed
	
	move_and_slide()

	for i in get_slide_collision_count():
		var collision_info = get_slide_collision(i)
		if collision_info.get_collider().is_in_group("player"):
			var player = collision_info.get_collider()
			if player.has_method("take_damage"):
				die_of_hit = true
				player.take_damage(3)
			die()

func take_damage(amount: int = 1):
	health -= amount
	flash_white()
	if health <= 0:
		die()

func flash_white():
	sprite.modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color(1, 1, 1, 1)

func die():
	if not is_inside_tree(): return
	emit_signal("died", self)
	collision.set_deferred("disabled", true)
	if not die_of_hit:
		HUD.instance.add_score(100)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(0, 0), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(sprite, "rotation_degrees", 360, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	await tween.finished

	visible = false
	sprite.scale = initial_scale
	sprite.rotation_degrees = 0
	set_physics_process(false)

func revive(pos: Vector2):
	die_of_hit = false
	health = max_health
	global_position = pos
	visible = true
	collision.disabled = false
	sprite.scale = initial_scale
	sprite.rotation_degrees = 0
	set_physics_process(true)
