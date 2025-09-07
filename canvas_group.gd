class_name HUD
extends CanvasLayer

@export var max_health: int = 15
@onready var heart_box: HBoxContainer = $HBoxContainer
@onready var score_label: Label = $Label
@onready var rect: ColorRect = $ColorRect
static var instance: HUD
var score: int = 0
var lerp_score: int = 0
var hearts: Array[TextureRect] = []

func add_score(i_score: int):
	score += i_score

func _ready():
	instance = self
	get_tree().paused = false
	var tween = create_tween()
	tween.tween_property(HUD.instance.rect, "self_modulate", Color(0, 0, 0, 0), 1.0)
	for i in max_health:
		var heart = TextureRect.new()
		heart.texture = preload("res://images/noheart.png")
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.custom_minimum_size = Vector2(32, 32)
		heart_box.add_child(heart)
		hearts.append(heart)
	update_health(max_health)

func update_health(current_health: int):
	for i in hearts.size():
		if i < current_health:
			hearts[i].texture = preload("res://images/heart.png")
		else:
			hearts[i].texture = preload("res://images/noheart.png")

func _physics_process(delta: float):
	lerp_score = lerp(lerp_score, score + 1, 0.5)
	score_label.text = "Score: " + str(lerp_score)
