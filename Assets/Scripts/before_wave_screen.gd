extends Control

@export var fade_time: float = 1.5
@export var pause_time: float = 1.5

func load_wave_screen_in(wave: int):
	$CenterContainer/WaveLabel.show()
	$CenterContainer/WaveLabel.text = "WAVE " + str(wave - 1) + " DEFEATED"
	var fade_box_tween = create_tween()
	fade_box_tween.tween_property($FadeBox, "color", Color(0.0, 0.0, 0.0, 0.7), fade_time)
	await fade_box_tween.finished
	await get_tree().create_timer(pause_time).timeout
func load_wave_screen_out(wave: int):
	$CenterContainer/WaveLabel.text = "WAVE " + str(wave) + " INCOMING"
	var fade_box_out_tween = create_tween()
	fade_box_out_tween.tween_property($FadeBox, "color", Color(0.0, 0.0, 0.0, 0.0), fade_time)
	await fade_box_out_tween.finished
	$CenterContainer/WaveLabel.hide()
