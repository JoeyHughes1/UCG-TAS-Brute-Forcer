extends Menu
class_name PthruSelect

const LEVEL_COMPLETION_RATIO := 0.4
const PRISM_COMPLETION_RATIO := 0.6

#TODO: Scrub old system out of the code! FILE_ACTIONS is now obsolete!
enum FILE_ACTIONS {
	NEW = 0,
	LOAD = 1,
	DELETE = 2
}

enum OUTCOMES {
	NOTHING = 0,
	PTHRU_CREATED = 1,
	PTHRU_DELETED = 2
}

@onready var action_buttons = $Actions.get_children()

const PTHRU_BUTTON = preload("res://assetsNEW/scenes/menu_objects/buttons/pthru_button.tscn")

var selected_pthru : PthruButton
##False for Load, True for Delete
var select_mode := false:
	set(new_value):
		if new_value:
			$Header.text = "Select File to Delete"
		else:
			$Header.text = "Select File to Play"
		select_mode = new_value

func _ready():
	load_save_list()
	
	#for i in range(0, action_buttons.size()):
		#action_buttons[i].pressed.connect(action.bind(i))

func action(act : FILE_ACTIONS):
	if act == FILE_ACTIONS.NEW:
		overlay.emit(Master.GameScenes.PTHRU_MAKE)
	elif act == FILE_ACTIONS.LOAD:
		if selected_pthru != null:
			Master.game_data.current_pthru = Master.save_data.pthrus[selected_pthru.pthru_array_ID]
			switch.emit(Master.GameScenes.PTHRU_MENU)
		else:
			##TODO: Play unsuccessful sound
			push_error("Button access fail")
	else:
		act == FILE_ACTIONS.DELETE

func load_save_list():
	var pthrus := Master.save_data.pthrus
	for p in range(0, pthrus.size()):
		var b := PTHRU_BUTTON.instantiate() as PthruButton
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(save_select.bind(b))
		button_group.add_child(b)
		b.pthru_array_ID = p
		
		var level_completion := float(pthrus[p].levels_beaten()) / float(Master.game_data.total_levels())
		var prism_completion := float(pthrus[p].total_prisms) / float(Master.game_data.total_prisms())
		var total_completion := level_completion * LEVEL_COMPLETION_RATIO + prism_completion * PRISM_COMPLETION_RATIO
		if pthrus[p].total_prisms >= 565:
			total_completion = 1.0
		b.completion.text = "%d%%" % int(total_completion * 100.0)
		if total_completion >= 1.0:
			b.mark_peaked()
		
		b.pthru_name.text = "\"%s\"" % [pthrus[p].pthru_name]
		b.player_name.text = "\"%s\"" % [pthrus[p].player_name]

func save_select(button : PthruButton):
	selected_pthru = button
	if select_mode:
		overlay.emit(Master.GameScenes.CONFIRM, 1)
	else:
		Master.game_data.current_pthru = Master.save_data.pthrus[selected_pthru.pthru_array_ID]
		Master.game_data.current_pthru.check_total_score()
		LevelSelect.current_play_world = -1
		LevelSelect.current_play_level = -1
		switch.emit(Master.GameScenes.PTHRU_MENU)

func on_overlay_return(state : int = 0):
	match state:
		OUTCOMES.NOTHING:
			pass
		OUTCOMES.PTHRU_CREATED:
			#for i in button_group.get_children():
				#i.queue_free()
			#load_save_list()
			Master.game_data.current_pthru = Master.save_data.pthrus[0]
			Master.game_data.current_pthru.check_total_score()
			switch.emit(Master.GameScenes.PTHRU_MENU)
		OUTCOMES.PTHRU_DELETED:
			var pthru_data := Master.save_data.pthrus.pop_at(selected_pthru.pthru_array_ID) as PthruData
			var path = pthru_data.get_file_path()
			DirAccess.remove_absolute(path)
			Master.save_data.write_save()
			for i in button_group.get_children():
				i.queue_free()
			load_save_list()
