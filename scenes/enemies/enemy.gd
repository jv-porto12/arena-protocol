extends Area2D

@export var move_speed: float = 100.0
@export var score_value: int = 10

var player: CharacterBody2D

# Object Pooling
var pool: Node = null
var enemy_type: int = 0
var active: bool = true
var being_removed: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	
func _physics_process(delta: float) -> void:
	if not active:
		return
	
	if not is_instance_valid(player):
		return
		
	var direction: Vector2 = global_position.direction_to(
		player.global_position
	)
	
	global_position += direction * move_speed * delta
	
func _on_body_entered(body: Node2D) -> void:
	if not active or being_removed:
		return
	
	if body.is_in_group("player"):
		being_removed = true
		
		GameManager.enemy_collected(score_value)
		
		if is_instance_valid(pool) and pool.use_pooling:
			pool.call_deferred("release_enemy", self)
		else:
			queue_free()
			
func activate_enemy(spawn_position: Vector2) -> void:
	global_position = spawn_position

	being_removed = false
	active = true
	visible = true

	set_physics_process(true)
	set_deferred("monitoring", true)

func deactivate_for_pool() -> void:
	active = false
	visible = false

	set_physics_process(false)
	set_deferred("monitoring", false)
