class_name GameManager
extends Node2D

@export var enemy_scene: PackedScene
@export var map_rect: Rect2
@export var spawn_margin: int = 100
@export var spawn_interval: float = 2.0
@export var initial_max_enemies: int = 10

var spawn_timer: float = 0.0
var max_enemies: int
var alive_enemies: Array = []
var enemy_pool: Array = []
var time_elapsed: float = 0.0

@onready var camera: Camera2D = get_tree().get_first_node_in_group("camera")

func _ready():
	max_enemies = initial_max_enemies

func _process(delta):
	time_elapsed += delta
	if time_elapsed >= 60.0:
		time_elapsed = 0.0
		max_enemies += 5
	
	spawn_timer -= delta
	if spawn_timer <= 0:
		spawn_timer = spawn_interval
		if alive_enemies.size() < max_enemies:
			spawn_enemy()

func spawn_enemy():
	if camera == null: return
	var screen_size = get_viewport().get_visible_rect().size
	var cam_pos = camera.global_position
	var view_rect = Rect2(cam_pos - screen_size / 2, screen_size)

	var pos: Vector2
	while true:
		pos = Vector2(
			randf_range(map_rect.position.x, map_rect.position.x + map_rect.size.x),
			randf_range(map_rect.position.y, map_rect.position.y + map_rect.size.y)
		)
		if not view_rect.grow(spawn_margin).has_point(pos):
			break

	var enemy: Enemy
	if enemy_pool.size() > 0:
		enemy = enemy_pool.pop_back()
	else:
		enemy = enemy_scene.instantiate()
		enemy.connect("died", Callable(self, "_on_enemy_died"))
		get_parent().add_child(enemy)

	enemy.revive(pos)
	alive_enemies.append(enemy)

func _on_enemy_died(enemy: Enemy):
	if enemy in alive_enemies:
		alive_enemies.erase(enemy)
	enemy_pool.append(enemy)
