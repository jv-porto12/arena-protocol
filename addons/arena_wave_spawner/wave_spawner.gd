extends Node

@export var enemy_factory_path: NodePath
@export var enemy_container_path: NodePath
@export var enemy_pool_path: NodePath

@export var starting_interval: float = 3.0
@export var minimum_interval: float = 0.7
@export var difficulty_step: float = 0.2
@export var difficulty_every: int = 5

@export var spawn_area: Rect2 = Rect2(40, 40, 1070, 560)

@export var spawn_around_player: bool = true
@export var player_path: NodePath
@export var minimum_spawn_distance: float = 450.0
@export var maximum_spawn_distance: float = 650.0


@export var benchmark_mode: bool = false
@export var benchmark_seed: int = 12345
@export var benchmark_spawn_limit: int = 600

var benchmark_random = RandomNumberGenerator.new()

# Runtime variables
var spawn_count: int = 0
var timer: Timer

var enemy_factory: Node
var enemy_container: Node2D
var enemy_pool: Node

var player: Node2D

func _ready() -> void:
	enemy_factory = get_node_or_null(enemy_factory_path)

	enemy_container = get_node_or_null(
		enemy_container_path
	) as Node2D

	enemy_pool = get_node_or_null(enemy_pool_path)
	player = get_node_or_null(player_path) as Node2D

	if enemy_factory == null:
		push_error("WaveSpawner: EnemyFactory not found.")
		return

	if enemy_container == null:
		push_error("WaveSpawner: Enemy container not found.")
		return

	if enemy_pool == null:
		push_error("WaveSpawner: EnemyPool not found.")
		return
		
	if spawn_around_player and player == null:
		push_error("WaveSpawner: Player node not found.")
		return

	if benchmark_mode:
		benchmark_random.seed = benchmark_seed

	timer = Timer.new()
	timer.wait_time = starting_interval

	add_child(timer)

	timer.timeout.connect(_spawn_enemy)
	timer.start()

func _spawn_enemy() -> void:
	if benchmark_mode and spawn_count >= benchmark_spawn_limit:
		timer.stop()
		return

	var enemy_type: int
	var spawn_position: Vector2

	if benchmark_mode:
		enemy_type = benchmark_random.randi_range(0, 2)
	else:
		enemy_type = randi_range(0, 2)

	spawn_position = get_spawn_position()

	if enemy_pool.use_pooling:
		enemy_pool.get_enemy(
			enemy_type,
			spawn_position
		)
	else:
		var enemy = enemy_factory.create_enemy(
			enemy_type,
			spawn_position
		)

		enemy_container.add_child(enemy)

	spawn_count += 1

	if spawn_count % max(difficulty_every, 1) == 0:
		timer.wait_time = max(
			minimum_interval,
			timer.wait_time - difficulty_step
		)

func get_spawn_position() -> Vector2:
	if spawn_around_player and is_instance_valid(player):
		var angle: float
		var distance: float

		if benchmark_mode:
			angle = benchmark_random.randf_range(0.0, TAU)
			distance = benchmark_random.randf_range(
				minimum_spawn_distance,
				maximum_spawn_distance
			)
		else:
			angle = randf_range(0.0, TAU)
			distance = randf_range(
				minimum_spawn_distance,
				maximum_spawn_distance
			)

		var offset = Vector2.RIGHT.rotated(angle) * distance

		return player.global_position + offset

	# Original fixed-area spawning
	if benchmark_mode:
		return Vector2(
			benchmark_random.randf_range(
				spawn_area.position.x,
				spawn_area.end.x
			),
			benchmark_random.randf_range(
				spawn_area.position.y,
				spawn_area.end.y
			)
		)

	return Vector2(
		randf_range(
			spawn_area.position.x,
			spawn_area.end.x
		),
		randf_range(
			spawn_area.position.y,
			spawn_area.end.y
		)
	)
