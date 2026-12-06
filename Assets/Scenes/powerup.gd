extends Area2D
class_name Powerup

@export var effect: Dictionary = {"speed": 50}
@export var has_duration: bool = true
@export var duration: float = 10.0

var sprite2d_region_rect: Rect2
var collision_shape: RectangleShape2D
var sprite2d_scale: Vector2

func _process(_delta: float) -> void:
	$Sprite2D.region_rect = sprite2d_region_rect
	$Sprite2D.scale = sprite2d_scale
