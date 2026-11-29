extends Node2D

const PlaceBeaconCommand = preload("res://scripts/commands/PlaceBeaconCommand.gd")

@onready var player = $Player
@onready var beacons = $Beacons
@onready var command_manager = $CommandManager
@onready var score_label = $HUD/ScoreLabel
@onready var enemies_label: Label = $HUD/EnemiesLabel
@onready var milestone_label: Label = $HUD/MilestoneLabel


func _ready() -> void:
	GameManager.reset_score()
	
	GameManager.score_changed.connect(_on_score_changed)
	
	GameManager.enemies_collected_changed.connect(_on_enemies_collected_changed)

	GameManager.milestone_reached.connect(_on_milestone_reached)
	
	_on_score_changed(GameManager.score)
	_on_enemies_collected_changed(GameManager.enemies_collected)
	milestone_label.hide()


	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("place_beacon"):
		place_beacon()
	
	if Input.is_action_just_pressed("undo_action"):
		command_manager.undo_command()
		
	if Input.is_action_just_pressed("redo_action"):
		command_manager.redo_command()
	
func place_beacon() -> void:
	var command = PlaceBeaconCommand.new(
		beacons,
		player.global_position
	)
	
	command_manager.execute_command(command)

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: " + str(new_score)


func _on_enemies_collected_changed(
	new_count: int
) -> void:
	enemies_label.text = (
		"Enemies Collected: " + str(new_count)
	)


func _on_milestone_reached(
	milestone: int
) -> void:
	milestone_label.text = (
		"Milestone Reached! " + str(milestone)
		+ " enemies collected"
	)

	milestone_label.show()

	get_tree().create_timer(2.0).timeout.connect(
		milestone_label.hide
	)
