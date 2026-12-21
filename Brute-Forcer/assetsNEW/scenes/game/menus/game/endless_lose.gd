extends Menu
class_name EndlessLose

@export var devs_beaten_unlock: StringName

@onready var menu_button: Button = %MenuButton
@onready var retry_button: Button = %RetryButton
@onready var name_input: LineEdit = %NameInput

static var score_entry: EndlessScore = null

func _ready() -> void:
	create_tween().tween_property(%BGLines, ^"modulate:a", 1.0, 8.0)\
		.set_trans(Tween.TRANS_CUBIC)
	var scores: Array[EndlessScore] = EndlessTitle.dev_scores_copy + Master.save_data.endless_scores
	scores.sort_custom(func(a, b): return a.score > b.score)
	var qualified := false
	if scores.size() < 10:
		qualified = true
	for s in scores:
		if score_entry.score > s.score:
			qualified = true
			break
	
	if score_entry.score > 500000:
		Master.current.award_unlock(devs_beaten_unlock)
	
	$CanvasLayer/NameEntry.visible = qualified
	if qualified:
		score_entry.name = Master.save_data.endless_last_used_name
		Master.save_data.endless_scores.append(score_entry)
		Master.save_data.write_save()
		name_input.text = Master.save_data.endless_last_used_name
		menu_button.disabled = score_entry.name.is_empty()
		retry_button.disabled = score_entry.name.is_empty()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_menu_button_pressed() -> void:
	switch.emit(Master.GameScenes.ENDLESS_TITLE)

func _on_retry_button_pressed() -> void:
	switch.emit(Master.GameScenes.ENDLESS)

func _on_lose_finished() -> void:
	$Music/results.play()


func _on_name_input_text_changed(new_text: String) -> void:
	score_entry.name = new_text.to_upper()
	Master.save_data.endless_last_used_name = score_entry.name
	Master.save_data.write_save()
	var caret = name_input.caret_column
	name_input.text = score_entry.name
	name_input.caret_column = caret
	menu_button.disabled = score_entry.name.is_empty()
	retry_button.disabled = score_entry.name.is_empty()
