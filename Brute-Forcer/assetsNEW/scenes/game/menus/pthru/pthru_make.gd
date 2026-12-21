extends Menu
class_name PthruMake

@export var modifier_parents : Array[Node]

@onready var PthruNameBox = $PthruNameBox as LineEdit
@onready var PlayerNameBox = $PlayerNameBox as LineEdit

@onready var mod_desc := $ModDesc as Label

var mods_set : Modifiers = Modifiers.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerNameBox.text = Settings.default_player_name
	for p in modifier_parents:
		for child : Control in p.get_children():
			var label := child.get_child(0) as Label
			var toggle := child.get_child(1) as ModifierButton
			if toggle.disabled:
				label.text = "???"
				child.mouse_entered.connect(func(): mod_desc.text = "???")
			else:
				child.mouse_entered.connect(mod_describe.bind(child.name))

func _process(delta: float) -> void:
	$Confirm.disabled = PthruNameBox.text.is_empty() or PlayerNameBox.text.is_empty()

func _on_confirm_pressed() -> void:
	var p : PthruData = PthruData.new()
	p.pthru_name = PthruNameBox.text
	p.player_name = PlayerNameBox.text
	Settings.default_player_name = p.player_name
	Settings.save_settings()
	if Input.is_action_pressed("Restart") and Input.is_action_pressed("Skip"):
		p.furthest_world_ID = 7
	for m : ModifierButton in get_tree().get_nodes_in_group(&"modifier_buttons"):
		mods_set.mods[m.mod_name] = m.button_pressed
	p.modifiers = mods_set
	p.save_to_file()
	Master.save_data.pthrus.push_front(p)
	Master.save_data.write_save()
	LevelSelect.current_play_world = 0
	LevelSelect.current_play_level = 0
	back.emit(PthruSelect.OUTCOMES.PTHRU_CREATED)

func mod_describe(name : String):
	mod_desc.text = tr("GAME_Mod" + name) + ": " + tr("GAME_Mod" + name + "D")
