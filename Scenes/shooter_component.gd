extends Node2D
class_name ShooterComponent

# 射击间隔（秒）
@export var fire_rate: float = 0.15
# 子弹场景（需包含速度和移动逻辑）
@export var bullet_scene: PackedScene
# 子弹随机散布角度（度）
@export var spread_angle: float = 5.0

var shoot_timer: Timer

# 内部状态
var is_shooting: bool = false
# 玩家位置（由外部更新）
var player_global_position: Vector2
# 准星目标位置（由外部更新）
var aim_target_global_position: Vector2


func _ready() -> void:
	# 创建并配置计时器
	shoot_timer = Timer.new()
	add_child(shoot_timer)
	shoot_timer.wait_time = fire_rate
	shoot_timer.one_shot = false
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				start_shooting()
			else:
				stop_shooting()


func start_shooting() -> void:
	if is_shooting:
		return
	is_shooting = true
	# 立即发射第一发子弹
	shoot_now()
	# 启动连续射击计时器
	shoot_timer.start()


func stop_shooting() -> void:
	if not is_shooting:
		return
	is_shooting = false
	shoot_timer.stop()


func _on_shoot_timer_timeout() -> void:
	if is_shooting:
		shoot_now()


func shoot_now() -> void:
	if not bullet_scene:
		push_error("ShooterComponent: 未设置子弹场景！")
		return
	
	# 计算射击方向（从玩家位置指向准星位置）
	var raw_direction: Vector2 = (aim_target_global_position - player_global_position).normalized()
	
	# 应用角度随机散布（转换为弧度）
	var random_angle_offset: float = randf_range(-spread_angle, spread_angle)
	var final_direction: Vector2 = raw_direction.rotated(deg_to_rad(random_angle_offset))
	
	# 实例化子弹并设置位置和方向
	var bullet: Bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = player_global_position
	
	# 传递起始位置、目标位置和方向
	if bullet.has_method("set_direction"):
		bullet.set_direction(final_direction, player_global_position, aim_target_global_position)
	else:
		# 如果没有专门方法，可尝试直接设置速度向量
		bullet.velocity = final_direction * bullet.speed
		bullet.start_position = player_global_position
		bullet.target_position = aim_target_global_position


# 以下为外部调用的更新方法（可选）
func update_player_position(pos: Vector2) -> void:
	player_global_position = pos


func update_aim_target(pos: Vector2) -> void:
	aim_target_global_position = pos
