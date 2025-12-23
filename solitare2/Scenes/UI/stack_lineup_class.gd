class_name StackZoneLineup
extends HBoxContainer

@export var is_enemy_zones : bool = false
@export var default_margin : int = 125

var zone_holder_scene : PackedScene = preload("res://Scenes/UI/zone_holder.tscn")
#var enemy_zone_scene : PackedScene = preload()
var card_dimensions : RectangleShape2D = preload("res://Resources/CardShape.tres")
var card_scale : float = 1
var card_scene : PackedScene = preload("res://Card/CardScene.tscn")

var resource_path : String = "res://Resources/CardResources/TestCard"
var resource_extention : String = ".tres"

var stacks : Array[ZoneHolder] = []
var last_moved_stack : StackZone = null

func flip_bottom_row()->void:
	for stack in stacks:
		if stack.zone.get_bottom_card():
			stack.zone.get_bottom_card().flip_up()

func add_random_card(_card : Resource)->void:
	if stacks:
		var new_card = card_scene.instantiate()
		new_card.connect("quick_move",quick_mover)
		new_card.connect("update_last_moved_stack",set_last_moved_stack)
		new_card.card_data = random_card_data()
		var random_zone_holder = stacks[randi() % stacks.size()]
		if random_zone_holder.zone.get_bottom_card():
			new_card.return_position = Vector2(0,20)
			#random_zone_holder.zone.get_bottom_card().add_child(new_card)
			add_child(new_card)
			new_card.change_parent(random_zone_holder.zone.get_bottom_card())
		elif random_zone_holder.zone is StackZone:
			#random_zone_holder.zone.add_child(new_card)
			add_child(new_card)
			new_card.change_parent(random_zone_holder.zone)
		#if new_card.has_method("check_stack_upwards"):
			#new_card.check_stack_upwards()
		#stacks[randi_range(0,stacks.len())].add_child(new_card)
	await get_tree().process_frame
	update_stacks()
	recalculate_zone_sizes()

func add_stack()->void:
	var new_stack_holder := zone_holder_scene.instantiate()
	add_child(new_stack_holder)
	await get_tree().process_frame
	recalculate_zone_sizes()
	update_stacks()

func quick_mover(card : Card)->void:
	if last_moved_stack and last_moved_stack != card.get_stack_zone():
		var bottom_of_last_moved_stack = last_moved_stack.get_bottom_card()
		if bottom_of_last_moved_stack is Card:
			if bottom_of_last_moved_stack.is_legal_drop(card):
				card.change_parent(bottom_of_last_moved_stack)
				return
	#var filtered_stacks : Array[StackZone]
	var bottom_card : Card = null
	for stack in stacks:
		#ignore this stack if card belongs to it
		if card.get_stack_zone() != stack.zone:
			if stack.zone.get_bottom_card() is Card:
				bottom_card = stack.zone.get_bottom_card()
				if card.is_legal_drop(bottom_card):
					card.change_parent(bottom_card)
					last_moved_stack = stack.zone
					return
			elif stack.zone.is_empty:
				card.change_parent(stack.zone)
				last_moved_stack = stack.zone
				return
	#if filtered_stacks.size() > 0:
		#card.change_parent(filtered_stacks[0].get_bottom_card())
	#print(filtered_stacks)

#erase stack removes a specific card stack zone
func erase_stack(stack : StackZone)->void:
	if stacks.has(stack):
		stacks.erase(stack)
	update_stacks()

#remove stack just removes the last stack zone
func remove_stack()->void:
	if stacks:
		remove_child(stacks[stacks.size()])
	update_stacks()

func set_last_moved_stack(stack : StackZone)->void:
	last_moved_stack = stack

func update_stacks()->void:
	var temp_stacks : Array[ZoneHolder]
	for child in get_children():
		if child is ZoneHolder:
			temp_stacks.append(child)
	stacks = temp_stacks

func recalculate_zone_sizes()->void:
	await get_tree().process_frame
	var recalculated_margin : float = default_margin
	var new_scale = 1
	
	var rect: Rect2 = card_dimensions.get_rect()
	if stacks:
		var card_size = stacks[0].size
		if card_size.x < rect.size.x:
			var difference : float = (card_size.x - rect.size.x) / 100
			new_scale = 1.0 + difference
			recalculated_margin = default_margin * new_scale
	for child in get_children():
		if child is ZoneHolder:
			child.set_margin(recalculated_margin)
			child.set_zone_scale(new_scale)

func random_card_data()->CardData:
	var random_numer : int = randi_range(1,21)
	var path : String = resource_path + str(random_numer) + resource_extention
	var card_data : CardData = load(path)
	return card_data
