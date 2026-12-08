extends Area2D
class_name Powerup

@export var effect: Dictionary = {"speed": 50}
@export var has_duration: bool = true
@export var duration: float = 10.0

var sprite2d_region_rect: Rect2
var collision_shape_size: Vector2
var sprite2d_scale = Vector2(1.0, 1.0)
var collision_shape = RectangleShape2D.new()

func _ready() -> void:
	$Sprite2D.region_rect = sprite2d_region_rect
	$Sprite2D.scale = sprite2d_scale
	collision_shape.size = collision_shape_size
	$CollisionShape2D.shape = collision_shape
