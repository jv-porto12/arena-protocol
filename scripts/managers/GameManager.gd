extends Node

signal score_changed(new_score: int)
signal enemies_collected_changed(new_count: int)
signal milestone_reached(milestone: int)

var score: int = 0
var enemies_collected: int = 0

const MILESTONE_INTERVAL: int = 10

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)
	
func reset_score() -> void:
	score = 0
	enemies_collected = 0
	
	score_changed.emit(score)
	enemies_collected_changed.emit(enemies_collected)

func enemy_collected(points: int) -> void:
	add_score(points)

	enemies_collected += 1
	enemies_collected_changed.emit(enemies_collected)

	if enemies_collected % MILESTONE_INTERVAL == 0:
		milestone_reached.emit(enemies_collected)
