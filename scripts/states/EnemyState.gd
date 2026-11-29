
class_name EnemyState
extends RefCounted

var enemy: Area2D

func _init(owner: Area2D) -> void:
	enemy = owner

func enter() -> void:
	pass

func update(_delta: float) -> void:
	pass

func exit() -> void:
	pass
