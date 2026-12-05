extends Area2D
class_name GunnerBullet

@export var speed: int = 300
@onready var screen_size = get_viewport().size

var damage: int = 10

func _physics_process(delta: float) -> void:
	global_position += speed * Vector2.from_angle(global_rotation) * delta
	
func _process(_delta: float) -> void:
	if not(global_position.x >= 0 and global_position.x <= screen_size.x and global_position.y >= 0 and global_position.y <= screen_size.y):
		queue_free()
