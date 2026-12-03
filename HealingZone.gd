extends Node2D

@export var healing_radius: float = 90.0
@export var heal_amount: int = 2
@export var heal_interval: float = 0.5

var player: CharacterBody2D
var heal_timer: float = 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group(
        "player"
	) as CharacterBody2D

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return

	if player.is_dead:
		return

	var distance: float = global_position.distance_to(
		player.global_position
	)

	if distance > healing_radius:
		heal_timer = 0.0
		return

	if player.current_health >= player.max_health:
		heal_timer = 0.0
		return

	heal_timer += delta

	if heal_timer >= heal_interval:
		player.heal(heal_amount)
		heal_timer = 0.0
		

func _draw() -> void:
	# Translucent green healing area
	draw_circle(
		Vector2.ZERO,
		healing_radius,
		Color(0.2, 0.9, 0.3, 0.15)
	)

	# Green outline showing the radius
	draw_arc(
		Vector2.ZERO,
		healing_radius,
		0.0,
		TAU,
		64,
		Color(0.2, 1.0, 0.3, 0.8),
		2.0,
		true
	)
