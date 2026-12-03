extends EnemyState

const ATTACK_RANGE: float = 130.0
var time_until_attack: float = 0.0

func enter() -> void:
	time_until_attack = 0.0

func update(delta: float) -> void:
	if not is_instance_valid(enemy.player):
		return

	if enemy.player.is_dead:
		return

	var distance: float = enemy.global_position.distance_to(
		enemy.player.global_position
	)

	if distance > ATTACK_RANGE:
		enemy.change_state("chase")
		return

	time_until_attack -= delta

	if time_until_attack <= 0.0:
		enemy.player.take_damage(enemy.attack_damage)
		time_until_attack = enemy.attack_cooldown
