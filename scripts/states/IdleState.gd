
extends EnemyState

const DETECTION_RANGE: float = 250.0

func update(_delta: float) -> void:
	if not is_instance_valid(enemy.player):
		return

	var distance = enemy.global_position.distance_to(
		enemy.player.global_position
	)

	if distance <= DETECTION_RANGE:
		enemy.change_state("chase")
