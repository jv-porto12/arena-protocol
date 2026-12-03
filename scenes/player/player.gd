extends CharacterBody2D

@export var move_speed: float = 250.0

signal health_changed(current_health: int, max_health: int)
signal player_died

@export var fire_cooldown: float = 0.2
var time_until_fire: float = 0.0
const BULLET_SCENE = preload("res://scenes/bullet.tscn")
@onready var bullet_spawn: Marker2D = $BulletSpawn

@export var max_health: int = 100
var current_health: int = 100
var is_dead: bool = false

func _ready() -> void:
	current_health = max_health
	is_dead = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	time_until_fire = max(time_until_fire - delta,0.0)
	
	var direction: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	
	velocity = direction * move_speed
	move_and_slide()
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		shoot()


func take_damage(amount: int) -> void:
	if is_dead or amount <= 0:
		return

	current_health = max(current_health - amount, 0)
	health_changed.emit(current_health, max_health)

	if current_health <= 0:
		die()


func heal(amount: int) -> void:
	if is_dead or amount <= 0:
		return

	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


func die() -> void:
	if is_dead:
		return

	is_dead = true
	player_died.emit()
	
func shoot() -> void:
	if is_dead or time_until_fire > 0.0:
		return

	var bullet = BULLET_SCENE.instantiate()

	get_tree().current_scene.add_child(bullet)

	bullet.setup(
		bullet_spawn.global_position,
		get_global_mouse_position()
	)

	time_until_fire = fire_cooldown
