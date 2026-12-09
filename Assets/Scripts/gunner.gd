extends Area2D
class_name Gunner

@export var reload_time: float = 0.1
@export var default_speed: int = 250
@export var max_health: int = 50
@export var damage: int = 10
@export var default_sheilded: bool = false

var current_powerups_time_left: Dictionary
var current_powerups_effects: Dictionary
var health: int = max_health
var bullet = preload("res://Assets/Scenes/gunner_bullet.tscn")
var can_shoot: bool = true

@onready var sheilded: bool = default_sheilded
@onready var speed: int = default_speed

func _process(delta: float) -> void:
	$GunPivot.look_at(get_global_mouse_position())
	
	if Input.is_action_pressed("shoot") and can_shoot:
		var new_bullet = bullet.instantiate()
		new_bullet.global_rotation = $GunPivot/ShootPoint.global_rotation
		new_bullet.global_position = $GunPivot/ShootPoint.global_position
		new_bullet.damage = damage
		get_tree().current_scene.add_child(new_bullet)
		can_shoot = false
		$ReloadTimer.start(reload_time)
		await $ReloadTimer.timeout
		can_shoot = true
		
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		var motion = direction * speed * delta
		$ShapeCast2D.target_position = Vector2(motion.x, 0.0) * 5
		$ShapeCast2D.force_shapecast_update()
		if not $ShapeCast2D.is_colliding():
			global_position.x += motion.x
		$ShapeCast2D.target_position = Vector2(0, motion.y) * 5
		$ShapeCast2D.force_shapecast_update()
		if not $ShapeCast2D.is_colliding():
			global_position.y += motion.y
			
	for p in current_powerups_time_left:
		current_powerups_time_left[p] -= delta
		if current_powerups_time_left[p] <= 0.0:
			for e in current_powerups_effects[p]:
				set(e, get("default_" + str(e)))
			current_powerups_time_left.erase(p)
			current_powerups_effects.erase(p)
		else:
			for e in current_powerups_effects[p]:
				if current_powerups_effects[p][e] is int or current_powerups_effects[p][e] is float:
					set(e, get("default_" + str(e)) + current_powerups_effects[p][e])
				else:
					set(e, current_powerups_effects[p][e])
	
func _on_area_entered(area: Area2D) -> void:
	if area is EnemyBullet:
		if not sheilded:
			health -= area.damage
			update_health_bar()
		area.queue_free()
	if area is Powerup:
		for e in area.effect:
			if area.has_duration:
				current_powerups_time_left[e] = area.duration
				current_powerups_effects[e] = area.effect
			else:
				set(e, get(e) + area.effect[e])
				update_health_bar()
		area.queue_free()

func update_health_bar():
	$UI/Health.value = (float(health) / max_health) * 100.0
