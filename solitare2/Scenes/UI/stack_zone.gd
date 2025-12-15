class_name StackZone
extends Droppable

var is_empty : bool = true :
	set(variable):
		is_empty = variable
	get():
		return check_empty()

func check_empty()->bool:
	var children : Array = get_children()
	for node in children:
		if node is Card:
			return false
	return true
