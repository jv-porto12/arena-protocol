extends Area2D

const IdleState = preload(
    "res://scripts/states/IdleState.gd"
)
const ChaseState = preload(
    "res://scripts/states/ChaseState.gd"
)
const AttackState = preload(
    "res://scripts/states/AttackState.gd"
)

@export var move_speed: float = 100.0
@export var score_value: int = 10
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.5
@export var max_health: int = 30

var current_health: int = 30
var player: CharacterBody2D

# Object Pooling
var pool: Node = null
var enemy_type: int = 0
var active: bool = true
var being_removed: bool = false

# State Pattern
var states: Dictionary = {}
var current_state: EnemyState
var current_state_name: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	current_health = max_health

	player = get_tree().get_first_node_in_group(
        "player"
	) as CharacterBody2D

	states = {
		"idle": IdleState.new(self),
		"chase": ChaseState.new(self),
		"attack": AttackState.new(self)
	}

	change_state("idle")

func _physics_process(delta: float) -> void:
	if not active:
		return

	if current_state != null:
		current_state.update(delta)

func change_state(new_state: String) -> void:
	if current_state_name == new_state:
		return

	if current_state != null:
		current_state.exit()

	current_state = states[new_state]
	current_state_name = new_state

	current_state.enter()


func _on_body_entered(body: Node2D) -> void:
	if not active:
		return

	if body.is_in_group("player"):
		pass

func activate_enemy(spawn_position: Vector2) -> void:
	global_position = spawn_position

	being_removed = false
	current_health = max_health
	active = true
	visible = true

	set_physics_process(true)
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)

	change_state("idle")

func deactivate_for_pool() -> void:
	active = false
	visible = false

	set_physics_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
func take_damage(amount: int) -> void:
	if not active or being_removed or amount <= 0:
		return

	current_health = max(current_health - amount, 0)

	if current_health <= 0:
		die()

func die() -> void:
	if being_removed:
		return

	being_removed = true

	GameManager.enemy_collected(score_value)

	if is_instance_valid(pool) and pool.use_pooling:
		pool.call_deferred("release_enemy", self)
	else:
		queue_free()
		
