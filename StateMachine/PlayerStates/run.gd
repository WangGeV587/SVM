extends StateMachine.State

# 移动参数
@export var max_speed: float = 300.0      # 最大移动速度
@export var acceleration: float = 15.0    # 加速度（数值越大加速越快）
@export var friction: float = 6.0        # 减速度（数值越大减速越快）

# 获取根节点
@onready var player = get_node("../..")

var input_direction: Vector2 = Vector2.ZERO
var current_velocity: Vector2 = Vector2.ZERO

func enter(previous_state: State = null, data = null):
	print("切换至跑步状态")


# 移动根节点
func physics_update(delta: float):
	input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if input_direction != Vector2.ZERO:
		var target_velocity = input_direction * max_speed
		current_velocity = current_velocity.lerp(target_velocity, acceleration * delta)
	else:
		current_velocity = current_velocity.lerp(Vector2.ZERO, friction * delta)
	
	player.velocity = current_velocity
	player.move_local_x(player.velocity.x * delta)
	player.move_local_y(player.velocity.y * delta)
	#player.move_and_slide()
