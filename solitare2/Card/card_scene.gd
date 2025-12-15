extends Card

@export var visual : SubViewportContainer

func _ready():
	flip_up()

func update_data()->void:
	#$SubViewportContainer/SubViewport/CanvasLayer/CardBackground/MarginContainer/RankLabel.text = String(str(colors_array))
	if drop_lock:
		visual.modulate =  Color(0.5, 0.5, 0.5, 1) #grayed out
	#elif is_dragging:
		#$Sprite2D.modulate =  Color(1.25, 1.25, 1.25, 1) #highlighted
	elif is_in_stack and !is_hovering:
		visual.modulate =  Color(0.5, 0.8, 0.5, 1) #green
	elif is_in_stack and is_hovering:
		visual.modulate = Color(0.7, 1.0, 0.7, 1) #green
	elif is_hovering:
		visual.modulate =  Color(1.2, 1.2, 1.2, 1) #highlighted
	else:
		visual.modulate =  Color(1, 1, 1, 1) #normal

func hover_entered()->void:
	super.hover_entered()
	var tween = create_tween()
	tween.tween_property(visual, "scale", Vector2(1.03,1.03), 0.1) \
	.set_trans(Tween.TRANS_EXPO) \
	.set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.7).timeout
	if is_hovering and !is_dragging:
		#$Panel.show()
		pass

func hover_exited()->void:
	super.hover_exited()
	#$Panel.hide()
	var tween = create_tween()
	tween.tween_property(visual, "scale", Vector2(1.0,1.0), 0.1) \
	.set_trans(Tween.TRANS_EXPO) \
	.set_ease(Tween.EASE_OUT)

func drag_entered()->void:
	super.drag_entered()
	#$Panel.hide()

func clicked()->void:
	flipped_up = !flipped_up
	if flipped_up:
		flip_up()
	else:
		flip_down()


#func animate_twitch()->void:
	#var tween = create_tween()
	#tween.tween_property($Sprite2D, "scale", Vector2(0.745,1.118), 0.1) 
	##\
	##.set_trans(Tween.TRANS_EXPO) \
	##.set_ease(Tween.EASE_IN)
	#
	#tween.tween_property($Sprite2D, "scale", Vector2(0.675,1.013), 0.1) 
	##\
	##.set_trans(Tween.TRANS_EXPO) \
	##.set_ease(Tween.EASE_OUT)

func flip_up():
	flipped_up = true
	var tween = create_tween()
	tween.tween_property(visual, "rotation_y", 0, 0.6) \
	.set_trans(Tween.TRANS_SINE)
	

func flip_down():
	flipped_up = false
	var tween = create_tween()
	tween.tween_property(visual, "rotation_y", 180, 0.6) \
	.set_trans(Tween.TRANS_SINE)
