extends Node

var still_enemy_gunner = preload("res://Assets/Scenes/still_enemy_gunner.tscn")
var moving_enemy_gunner = preload("res://Assets/Scenes/moving_enemy_gunner.tscn")
var powerup = preload("res://Assets/Scenes/powerup.tscn")
var total_waves: int = 4
var powerups: Dictionary = {
	"speed": 
		{"sprite2d_region_rect": Rect2(0, 0, 16, 25),
		"collision_shape_size": Vector2(16, 25),
		"effect": {"speed": 200}
		},
	"health":
		{"sprite2d_region_rect": Rect2(17, 0, 13, 13),
		"collision_shape_size": Vector2(13, 13),
		"has_duration": false,
		"sprite2d_scale": Vector2(2.0, 2.0),
		"effect": {"health": 40}
		},
	"sheild": {
		"sprite2d_region_rect": Rect2(31, 0, 12, 12),
		"collision_shape_size": Vector2(12, 12),
		"sprite2d_scale": Vector2(2.0, 2.0),
		"effect": {"sheilded": true}
	}
}
var waves_data: Dictionary = {
	1: [
		[
			still_enemy_gunner, 
			{"reload_time": 1.25, "max_health": 50, "damage": 5}
		]
	],
	2: [
		[
			moving_enemy_gunner,
			{"reaload_time": 1.5, "max_health": 50, "speed": 125}
		]
	],
	3: [
		[
			still_enemy_gunner,
			{"reload_time": 1.25, "max_health": 50, "damage": 5}
		],
		[
			moving_enemy_gunner,
			{"reaload_time": 1.5, "max_health": 50, "speed": 125}
		]
	],
	4: [
		[
			still_enemy_gunner,
			{"reload_time": 1.25, "max_health": 100, "damage": 5}
		],
		[
			moving_enemy_gunner,
			{"reaload_time": 1.5, "max_health": 75, "speed": 175, "player_min_distance": 350}
		],
		[
			powerup,
			powerups["sheild"].merged({"duration": 7.5})
		]
	]
}

var current_wave: int = 1
var enemy_count: int = 0

func _ready() -> void:
	load_wave(waves_data[current_wave])

func _process(_delta: float) -> void:
	if get_node("Enemies").get_children().is_empty():
		if current_wave + 1 <= total_waves:
			current_wave += 1
			load_wave(waves_data[current_wave])
		get_tree().call_group("bullets", "queue_free")
		$Gunner.health = $Gunner.max_health
		$Gunner.update_health_bar()
	update_top_bar()
	
func load_wave(wave_data: Array):
	get_tree().paused = true
	if current_wave != 1:
		await $UI/BeforeWaveScreen.load_wave_screen_in(current_wave)
	var e_index: int = 1
	var p_index: int = 1
	for e in wave_data:
		var new_e = (e[0] as PackedScene).instantiate()
		for p in e[1]:
			new_e.set(p, e[1][p])
		if e[0] == powerup:
			new_e.global_position = get_node("PowerupSpawningPositions").get_node(str(p_index)).global_position
			p_index += 1
		else:
			new_e.global_position = get_node("EnemySpawningPositions").get_node(str(e_index)).global_position
		get_node("Enemies").add_child(new_e)
		e_index += 1
	await $UI/BeforeWaveScreen.load_wave_screen_out(current_wave)
	enemy_count = e_index
	get_tree().paused = false
	
func update_top_bar():
	$UI/TopBar/HBoxContainer/WaveLabel.text = "WAVE " + str(current_wave)
	$UI/TopBar/HBoxContainer/WaveProgressBarOffsetContainer/WaveProgressBar.value = 100 - (float(get_node("Enemies").get_child_count()) / (enemy_count - 1)) * 100.0
