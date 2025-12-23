class_name StackZone
extends Droppable

signal stack_changed

var is_empty : bool = true :
	set(variable):
		is_empty = variable
	get():
		return check_empty()
#change is empty to just check array made from get all cards
func check_empty()->bool:
	var children : Array = get_children()
	for node in children:
		if node is Card:
			return false
	return true

func get_all_cards_in_stack()->Array[Card]:
	var cards_below : Array[Card]
	for child in get_children():
		if child is Card:
			cards_below = child.get_all_cards_below(cards_below)
	return cards_below

func card_entered()->void:
	#print(get_all_cards_in_stack())
	update_distance_between_cards()

func card_exited()->void:
	#print(get_all_cards_in_stack())
	update_distance_between_cards()

func update_distance_between_cards()->void:
	var cards_in_stack : Array[Card] = get_all_cards_in_stack()
	stack_changed.emit()
	#get the height of control node
	#var height : float = self.size.y
	#get the height of card after scaling
	#subtract card height from control height
	#divide the total distance by ammount of cards in stack
	#
	#make a single function that handles distance between cards AND scale that gets called on reparent but also on hover
