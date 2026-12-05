extends Area2D
class_name Still_Enemy_Gunner

@export var reload_time: float = 0.75
@export var damage: int = 5

var max_health: int = 100
var bullet = preload("res://Assets/Scenes/enemy_bullet.tscn")
var can_shoot: bool = true
var health: int

func _ready() -> void:
	health = max_health

func _process(_delta: float) -> void:
	$GunPivot.look_at(get_tree().get_first_node_in_group("gunner").global_position)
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
		if health != 0:
			$UI/Health.value = (float(health) / max_health) * 100.0
		area.queue_free()
		if health <= 0:
			queue_free()
