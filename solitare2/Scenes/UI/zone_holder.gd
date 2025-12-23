class_name ZoneHolder
extends Control

@export var zone : StackZone
@export var margin : MarginContainer
@export var default_card_gap : float = 20

func set_margin(value : int)->void:
	margin.add_theme_constant_override("margin_top", value)

func set_zone_scale(value : float)->void:
	zone.scale = Vector2(value,value)


func _on_stack_zone_stack_changed():
	set_gap()

func _on_resized():
	set_gap()

func set_gap()->void:
	#print("called")
	var cards : Array[Card] = zone.get_all_cards_in_stack()
	var temp_card_gap : float = default_card_gap
	if cards.size() > 0:
		#var stack_scale : float = cards[-1].global_scale.y
		#var card_rect : Rect2 = get_rect2_from_collision(cards[-1].shape_owner_get_owner(0))
		#var card_height : float = card_rect.size.y * stack_scale
		var margin_top : float = margin.get_theme_constant("margin_top")
		var margin_bottom : float = margin.get_theme_constant("margin_bottom")
		var margin_total : float = margin_top + margin_bottom
		#(margin.get_theme_constant("margin_top") - card_height/2) + (margin.get_theme_constant("margin_bottom") - card_height/2) 
		var height_without_margin : float = size.y - margin_total
		#print(height_without_margin, " ",card_height)
		var total_stack_height : float = (default_card_gap * cards.size())
		#var heigh_without_divided : float = height_without_card / cards.size()
		if total_stack_height > height_without_margin:
			var overflow_percentage : float = height_without_margin / total_stack_height
			print(overflow_percentage)
			temp_card_gap = default_card_gap * overflow_percentage
		for card in cards:
			card.card_gap = temp_card_gap
			card.update_position()


func get_rect2_from_collision(collision_shape_2d: CollisionShape2D) -> Rect2:
	var shape = collision_shape_2d.shape
	if shape is RectangleShape2D:
		# The size property of Rect2 is the width and height
		var shape_size = shape.size
		var half_size = size / 2.0
		# The position of Rect2 is the top-left corner
		# The global_position of the CollisionShape2D is the center
		var pos = collision_shape_2d.global_position - half_size
		return Rect2(pos, shape_size)
	else:
		# Return an empty Rect2 or handle other shapes
		return Rect2()
