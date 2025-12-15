class_name Card
extends Draggable

@export var card_data : CardData = preload("res://Resources/CardResources/TestCard1.tres")

var colors_array : Array[String] :
	set(value):
		colors_array = value
	get():
		if card_data == null:
			return colors_array
		var temp_colour_array : Array[String]
		if card_data.blue: temp_colour_array.append("blue")
		if card_data.red: temp_colour_array.append("red")
		if card_data.purple: temp_colour_array.append("purple")
		if card_data.green: temp_colour_array.append("green")
		if card_data.white: temp_colour_array.append("white")
		if card_data.black: temp_colour_array.append("black")
		return temp_colour_array
var flipped_up : bool = true

var drop_lock : bool = false :
	set(value):
		drop_lock = value
		update_data()
var is_in_stack : bool = false :
	set(value):
		is_in_stack = value
		update_data()

func _ready():
	super._ready()
	update_position()
	update_data()
	if self == get_bottom_card():
		check_stack_upwards()

func drop_check():
	#early return if not hovering over anything
	if !hover_target:
		return
	#get the most-child card
	#get the parent because hover target is a hitbox, which is a child of card
	if hover_target:
		var target_parent = hover_target.get_parent()
		#var card_target : Card = hover_target.get_parent()
		if hover_target is StackZone and hover_target.is_empty:
			change_parent(hover_target)
		if target_parent is Card:
			var bottom_of_stack : Card = target_parent.get_bottom_card()
			if is_legal_drop(self, bottom_of_stack):
				change_parent(bottom_of_stack)
		if hover_target is StackZone and hover_target.get_bottom_card():
			var bottom_of_stack : Card = hover_target.get_bottom_card()
			if is_legal_drop(self,bottom_of_stack):
				change_parent(bottom_of_stack)
	update_position()

func hover_entered()->void:
	super.hover_entered()

func drag_entered():
	if can_drag_check() and flipped_up:
		click_position = get_local_mouse_position()
		update_ignore_list()
		click_check = 1.0
		z_index = 1
		is_dragging = true
		update_data()
	if get_parent() is Card and get_parent().flipped_up:
		get_parent().check_stack_upwards()
	check_stack_upwards()

func drag_exited():
	super.drag_exited()
	check_stack_upwards()

func flip_down():
	pass

func flip_up():
	pass

func check_stack_upwards()->void:
	clear_upwards()
	print(self)
	#await get_tree().create_timer(0.07).timeout
	var has_child_card : bool = false
	for child in get_children():
		if child is Card:
			if !child.is_dragging:
				has_child_card = true
			#if has child card and child IS in stack, check the legality of dropping and set self in stack if passed
			if child.is_in_stack:
				if is_legal_drop(self, child):
					is_in_stack = true
					draggable = true
	#set in stack if no kids found (excluding dragged cards)
	if !has_child_card and !drop_lock:
		is_in_stack = true
		draggable = true
	#propagate up partents
	if get_parent() is Card:
		get_parent().check_stack_upwards()

func clear_upwards()->void:
	is_in_stack = false
	draggable = false
	if get_parent() is Card:
		get_parent().clear_upwards()

#the check_legal should be re-used for shuffling but sheck if false instead of true
func is_legal_drop(dropped_card : Card, target_card : Card)->bool:
	if target_card.drop_lock or !target_card.flipped_up:
		return false
	for string in dropped_card.colors_array:
		if target_card.colors_array.has(string):
			#print("legal")
			return true
	return false

func change_parent(new_parent : Node)->void:
	#call old parent's methods
	var old_parent = get_parent()
	if old_parent is Card:
		if !old_parent.flipped_up:
			old_parent.flip_up()
			old_parent.get_bottom_card().check_stack_upwards()
	
	self.reparent(new_parent)
	
	#call new parent's methods
	if new_parent is Card:
		pass
	get_bottom_card().check_stack_upwards()

func update_position()->void:
	if self.get_parent() is Card:
		return_position = Vector2(0,30)
	else:
		return_position = Vector2.ZERO

func get_bottom_card()->Card:
	for child in get_children():
		if child is Card:
			if !child.is_dragging:
				return child.get_bottom_card()
	return self

func get_top_card()->Card:
	var parent := get_parent()
	if parent is Card:
		return parent.get_top_card()
	return self

#sets ignore list to all droppable nodes in nested children
#this is useful so nodes dont detect their own stack as viable drop targets
func update_ignore_list()->void:
	var temp_ignore_ist : Array[Droppable]
	#get the top node
	var highest_parent : Card = get_top_card()
	if highest_parent.get_parent() is StackZone:
		temp_ignore_ist.append(highest_parent.get_parent())
	for child in get_all_children(highest_parent):
		if child is Droppable:
			temp_ignore_ist.append(child)
	drop_ignore_list = temp_ignore_ist
