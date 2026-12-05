extends Node

var still_enemy_gunner = preload("res://Assets/Scenes/still_enemy_gunner.tscn")
var moving_enemy_gunner = preload("res://Assets/Scenes/moving_enemy_gunner.tscn")
var total_waves: int = 4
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
		]
	]
}

var current_wave: int = 1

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
	
func load_wave(wave_data: Array):
	get_tree().paused = true
	if current_wave != 1:
		await $UI/BeforeWaveScreen.load_wave_screen_in(current_wave)
	var e_index: int = 1
	for e in wave_data:
		var new_e = (e[0] as PackedScene).instantiate()
		for p in e[1]:
			new_e.set(p, e[1][p])
		new_e.global_position = get_node("EnemySpawningPositions").get_node(str(e_index)).global_position
		get_node("Enemies").add_child(new_e)
		e_index += 1
	await $UI/BeforeWaveScreen.load_wave_screen_out(current_wave)
	get_tree().paused = false
	
