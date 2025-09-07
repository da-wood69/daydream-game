class_name Player
extends CharacterBody2D

@export var hud: HUD
@export var max_speed: float = 200.0
@export var acceleration: float = 1200.0
@export var drag: float = 800.0
var health: int = 15

@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 0.5
var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector2 = Vector2.ZERO

@export var bullet_scene: PackedScene
@export var shoot_cooldown: float = 0.2
@export var recoil_strength: float = 100.0

var shoot_timer: float = 0.0
@onready var gun: Node2D = $Gun
@onready var gun_sprite: Sprite2D = $Gun/Sprite2D
@onready var barrel: Marker2D = $Gun/Barrel
@onready var body_sprite: Sprite2D = $Sprite2D

func _physics_process(delta):
	var input_vector = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	).normalized()

	if Input.is_action_just_pressed("dash") and not is_dashing and dash_cooldown_timer <= 0:
		if input_vector != Vector2.ZERO:
			is_dashing = true
			dash_timer = dash_duration
			dash_cooldown_timer = dash_cooldown
			dash_direction = input_vector

	if is_dashing:
		velocity = dash_direction * dash_speed
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
	else:
		if input_vector != Vector2.ZERO:
			velocity = velocity.move_toward(input_vector * max_speed, acceleration * delta)
		else:
			if velocity.length() > 0:
				var decel = drag * delta
				if decel > velocity.length():
					velocity = Vector2.ZERO
				else:
					velocity = velocity.move_toward(Vector2.ZERO, decel)

	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta

	var mouse_pos = get_global_mouse_position()
	var to_mouse = (mouse_pos - global_position).normalized()
	gun.look_at(mouse_pos)
	if mouse_pos.x > global_position.x:
		body_sprite.flip_h = true
		gun_sprite.flip_v = true
	else:
		body_sprite.flip_h = false
		gun_sprite.flip_v = false

	# Shooting
	if shoot_timer > 0:
		shoot_timer -= delta
	if Input.is_action_pressed("shoot") and shoot_timer <= 0:
		shoot_timer = shoot_cooldown
		shoot(to_mouse)

	move_and_slide()

func shoot(direction: Vector2):
	var bullet = bullet_scene.instantiate()
	get_parent().add_child(bullet)
	bullet.global_position = barrel.global_position
	bullet.direction = direction
	bullet.rotation = direction.angle()
	velocity -= direction * recoil_strength
	
func take_damage(damage: int):
	health -= 1
	if(health == 0):
		game_over()
	hud.update_health(health)
	flash(damage)
	pass
	
func flash(n: int):
	for i in range(n):
		body_sprite.self_modulate = Color(1,0,0)
		await get_tree().create_timer(0.1).timeout
		body_sprite.self_modulate = Color(1,1,1)
		await get_tree().create_timer(0.1).timeout
		pass
		
func game_over():
	get_tree().paused = true
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(body_sprite, "scale", Vector2(0, 0), 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(body_sprite, "rotation_degrees", 360, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(HUD.instance.rect, "self_modulate", Color(0, 0, 0, 1), 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(5.0).timeout
	var current_scene = get_tree().current_scene
	get_tree().reload_current_scene()
