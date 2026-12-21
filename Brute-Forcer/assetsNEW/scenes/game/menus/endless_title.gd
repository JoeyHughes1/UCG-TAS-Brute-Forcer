class_name EndlessTitle
extends Menu


## Dev/playtester scores to include on leaderboard
@export var dev_scores: Array[EndlessScore]

@export_group("Internal References")
@export var _scroll_container: ScrollContainer
@export var _pages: HBoxContainer
@export var _score_names: VBoxContainer
@export var _score_scores: VBoxContainer
@export var _score_clears: VBoxContainer


static var dev_scores_copy: Array[EndlessScore]


var page: int = 1

var _scrolling: bool = false


func _ready() -> void:
	super()
	dev_scores_copy = dev_scores
	_populate_scores()
	if Master.save_data.endless_scores.is_empty():
		page = 2
	_scroll_container.scroll_horizontal = _scroll_container.size.x * page


func change_page(dir: int) -> void:
	if _scrolling:
		return
	_scrolling = true
	
	page += signi(dir)
	if page < 0:
		page = _pages.get_child_count() - 2
		_scroll_container.scroll_horizontal = (page + 1) * _scroll_container.size.x
	if page >= _pages.get_child_count():
		page = 1
		_scroll_container.scroll_horizontal = 0.0
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_scroll_container, ^"scroll_horizontal", page * _scroll_container.size.x, 0.25)
	await tween.finished
	_scrolling = false


func _populate_scores() -> void:
	var scores: Array[EndlessScore] = dev_scores + Master.save_data.endless_scores
	scores.sort_custom(func(a, b): return a.score > b.score)
	for i in mini(scores.size(), 10):
		var entry = scores[i]
		(_score_names.get_child(i + 2)).text = entry.name
		var score = str(entry.score)
		var score_len = score.length()
		for c in range(1, score_len):
			if c % 3 == 0:
				score = score.insert(score_len - c, ",")
		(_score_scores.get_child(i + 2)).text = score
		(_score_clears.get_child(i + 2)).text = str(entry.cleared)


func _on_endless_start_pressed() -> void:
	switch.emit(Master.GameScenes.ENDLESS)
