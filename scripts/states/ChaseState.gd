extends EnemyState

const DETECTION_RANGE: float = 500.0
const ATTACK_RANGE: float = 130.0

func update(delta: float) -> void:
	if not is_instance_valid(enemy.player):
		return

	var distance = enemy.global_position.distance_to(
		enemy.player.global_position
	)

	if distance > DETECTION_RANGE:
		enemy.change_state("idle")
		return

	if distance <= ATTACK_RANGE:
		enemy.change_state("attack")
		return

	var direction = enemy.global_position.direction_to(
		enemy.player.global_position
	)

	enemy.global_position += (
		direction * enemy.move_speed * delta
	)
