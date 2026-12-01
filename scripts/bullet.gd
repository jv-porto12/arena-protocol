
extends Area2D

@export var speed: float = 700.0
@export var damage: int = 10
@export var lifetime: float = 1.5

var direction: Vector2 = Vector2.RIGHT
var time_alive: float = 0.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	time_alive += delta

	if time_alive >= lifetime:
		queue_free()

func setup(
	spawn_position: Vector2,
	target_position: Vector2
) -> void:
	global_position = spawn_position
	direction = spawn_position.direction_to(
		target_position
	)

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		if not area.active or area.being_removed:
			return
			
		area.take_damage(damage)
		queue_free()
