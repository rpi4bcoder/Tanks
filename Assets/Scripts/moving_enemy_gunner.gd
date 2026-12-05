extends Area2D
class_name Moving_Enemy_Gunner

@export var reload_time: float = 0.75
@export var damage: int = 5
@export var player_min_distance: int = 500
@export var speed: int = 200

var max_health: int = 100
var bullet = preload("res://Assets/Scenes/enemy_bullet.tscn")
var can_shoot: bool = true
var health: int

func _ready() -> void:
	health = max_health

func _process(delta: float) -> void:
	var player_position = get_tree().get_first_node_in_group("gunner").global_position
	var direction = Vector2.from_angle(global_position.angle_to_point(closest_point_on_perimeter(player_position, player_min_distance, global_position)))
	var movement = direction * speed * delta
	if (global_position + movement).distance_to(player_position) > player_min_distance:
		global_position += movement
	
	$GunPivot.look_at(player_position)
	if can_shoot:
		var new_bullet = bullet.instantiate()
		new_bullet.global_rotation = $GunPivot/ShootPoint.global_rotation
		new_bullet.global_position = $GunPivot/ShootPoint.global_position
		new_bullet.damage = damage
		get_tree().current_scene.add_child(new_bullet)
		can_shoot = false
		$ReloadTimer.start(reload_time)
		await $ReloadTimer.timeout
		can_shoot = true

func _on_area_entered(area: Area2D) -> void:
	if area is GunnerBullet:
		health -= area.damage
		$UI/Health.value = (float(health) / max_health) * 100.0
		area.queue_free()
		if health <= 0:
			queue_free()
			
func closest_point_on_perimeter(center: Vector2, radius: float, target_pos: Vector2) -> Vector2:
	var offset = target_pos - center
	if offset.is_zero_approx():
		return center + Vector2.RIGHT * radius
	return center + offset.normalized() * radius
