extends Node
class_name StateMachine

## 状态机类
## 使用方法：
## Step1. 在状态机结点下创建状态子结点，状态子结点继承状态类
## Step2. 调用状态类的change_state()成员函数进行状态切换

signal state_changed(state_name: String)

@export var initial_state: String = "Run"
var current_state: State = null
var states: Dictionary = {}


#func _ready():
	#print("状态机初始化开始")
	## collect all states
	#for child in get_children():
		#if child is State:
			#states[child.name] = child
			#child.state_machine = self
	#
	## switch to inital state
	#if initial_state != "" and states.has(initial_state):
		#change_state(initial_state)
	#elif states.size() > 0:
		#change_state(states.keys()[0])
	#print("状态机初始化结束")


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


# 工具函数：获取当前状态
func get_current_state_name() -> String:
	return current_state.name if current_state else ""


# 工具函数：检查当前状态
func is_in_state(state_name: String) -> bool:
	return current_state and current_state.name == state_name


# 状态基类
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


# Player结点先将状态结点添加到状态机结点下，再释放信号，状态机接收到信号后才可以开始初始化
func _on_player_add_child_finished() -> void:
	print("状态机初始化开始……")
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
	print("状态机初始化结束")
