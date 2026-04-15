extends Node
class_name StateMachine

## <StateMachin bass class>
## How to use:
## 1. Add child state node(extend from State)
## 2. Use change_state()

signal state_changed(state_name: String)

@export var initial_state: String = ""
var current_state: State = null
var states: Dictionary = {}


func _ready():
	# collect all states
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.state_machine = self
	
	# switch to inital state
	if initial_state != "" and states.has(initial_state):
		change_state(initial_state)
	elif states.size() > 0:
		change_state(states.keys()[0])


func _process(delta: float):
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float):
	if current_state:
		current_state.physics_update(delta)


func _input(event: InputEvent):
	if current_state:
		current_state.handle_input(event)

func change_state(new_state_name: String, data = null) -> bool:
	if not states.has(new_state_name):
		push_error(new_state_name, "does not exist.")
		return false
	
	if current_state and current_state.name == new_state_name:
		return false
	
	if current_state:
		current_state.exit()
	
	var previous_state = current_state
	current_state = states[new_state_name]
	
	current_state.enter(previous_state, data)
	
	state_changed.emit(new_state_name)
	return true


func get_current_state_name() -> String:
	return current_state.name if current_state else ""


func is_in_state(state_name: String) -> bool:
	return current_state and current_state.name == state_name


# State base class
class State extends Node:
	var state_machine: StateMachine = null
	
	func enter(previous_state: State = null, data = null):
		pass
	
	func exit():
		pass
	
	func update(delta: float):
		pass
	
	func physics_update(delta: float):
		pass
	
	func handle_input(event: InputEvent):
		pass
	
	func change_state(state_name: String, data = null) -> bool:
		if state_machine:
			return state_machine.change_state(state_name, data)
		return false
