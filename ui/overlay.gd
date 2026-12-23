extends Control

const AMBER := Color("edbc74")
var stack := VBoxContainer.new()
var compact := false

func second_column():
	stack = VBoxContainer.new()
	add_child(stack)
	stack.position = Vector2(996,293)
	stack.add_theme_constant_override("separation",15)

func condense():
	compact = true
	stack.position.y = 58
	stack.add_theme_constant_override("separation",10)

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(.025,.045,.054,.66)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	add_child(stack)
	stack.position = Vector2(120,175)
	stack.add_theme_constant_override("separation",18)

func line(caption: String, size := 24, tint := Color.WHITE):
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size",size)
	label.modulate = tint
	stack.add_child(label)

func option(caption: String, action: Callable):
	var button := Button.new()
	button.text = "   "+caption
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(630,54) if compact else Vector2(510,63)
	button.add_theme_font_size_override("font_size",23)
	for mode in ["normal","hover","pressed","focus"]:
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("45524e")
		if mode=="normal":
			panel.bg_color = Color(.08,.11,.12,.84)
		panel.border_width_left = 4
		panel.border_color = AMBER
		button.add_theme_stylebox_override(mode,panel)
	button.pressed.connect(action)
	stack.add_child(button)
	return button

func add_scores(arena):
	var panel := preload("res://ui/scores.gd").new()
	panel.name = "Scores"
	panel.arena = arena
	panel.position = Vector2(940,540-86-arena.roster.size()*23)
	add_child(panel)
