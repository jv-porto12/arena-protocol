extends Node

@export var use_pooling: bool = true
@export_range(0, 100) var max_inactive_per_type: int = 12
@export_range(0, 500) var initial_pool_size: int = 0

@export var enemy_factory_path: NodePath
@export var enemy_container_path: NodePath

var enemy_factory: Node
var enemy_container: Node2D

var available_enemies: Dictionary = {
	0: [],
	1: [],
	2: []
}

var total_created: int = 0
var total_reused: int = 0
var total_discarded: int = 0

func _ready() -> void:
	enemy_factory = get_node(enemy_factory_path)
	enemy_container = get_node(enemy_container_path)

	if use_pooling:
		initialize_pool()

func initialize_pool() -> void:
	for enemy_type in range(3):
		for i in range(initial_pool_size):
			var enemy = create_new_enemy(enemy_type)
			deactivate_enemy(enemy)
			available_enemies[enemy_type].append(enemy)

func create_new_enemy(enemy_type: int) -> Area2D:
	var enemy = enemy_factory.create_enemy(
		enemy_type,
		Vector2.ZERO
	)

	enemy_container.add_child(enemy)

	enemy.pool = self
	enemy.enemy_type = enemy_type

	total_created += 1

	return enemy

func get_enemy(enemy_type: int, spawn_position: Vector2) -> Area2D:
	var enemy: Area2D

	if available_enemies[enemy_type].is_empty():
		enemy = create_new_enemy(enemy_type)
	else:
		enemy = available_enemies[enemy_type].pop_back()
		total_reused += 1

	enemy.activate_enemy(spawn_position)

	return enemy

func deactivate_enemy(enemy: Area2D) -> void:
	enemy.deactivate_for_pool()

func release_enemy(enemy: Area2D) -> void:
	if not is_instance_valid(enemy):
		return

	if available_enemies[enemy.enemy_type].has(enemy):
		return

	deactivate_enemy(enemy)
	
	if available_enemies[enemy.enemy_type].size() >= max_inactive_per_type:
		total_discarded += 1
		enemy.queue_free()
		return

	available_enemies[enemy.enemy_type].append(enemy)
