extends CharacterBody2D

@onready var state_machine = $StateMachine
@onready var shooter_component = $ShooterComponent

@export var state_path: Dictionary = {
	"Run": "res://StateMachine/PlayerStates/run.tscn",
} # 键=状态名称（实例化后的结点名称）：值=状态场景的文件路径


func _ready() -> void:
	print("玩家初始化开始……")
	
	if state_machine:
		# 遍历字典，获取状态场景的路径
		for state_name in state_path:
			var path = state_path[state_name]
			var scene = load(path)
		
			if scene:
				# 实例化场景，添加为状态机的子结点
				var instance = scene.instantiate()
				instance.name = state_name
				state_machine.add_child(instance)
				print("状态", state_name, "加载成功")
			else:
				print("状态", state_name, "加载失败！")
	else:
		print("状态机结点获取失败！")
	
	if not shooter_component:
		print("射击模块缺失！")
	
	print("玩家初始化结束")
	state_machine.initialize()


func _physics_process(delta: float) -> void:
	shooter_component.update_player_position(global_position)
