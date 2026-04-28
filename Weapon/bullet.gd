extends Sprite2D
class_name Bullet

@export var speed: float = 500.0
var velocity: Vector2
var start_position: Vector2
var target_position: Vector2
var has_reached_target: bool = false


func set_direction(dir: Vector2, start: Vector2, target: Vector2) -> void:
	velocity = dir * speed
	start_position = start
	target_position = target


func _physics_process(delta: float) -> void:
	if has_reached_target:
		return
		
	# 移动子弹
	var previous_position: Vector2 = global_position
	global_position += velocity * delta
	
	# 检查是否越过或抵达准星位置
	var to_target: Vector2 = target_position - previous_position
	var to_current: Vector2 = global_position - previous_position
	
	# 如果当前移动方向与指向目标的方向夹角改变，说明已经越过目标
	if to_target.dot(to_current) <= 0:
		_reach_target()
	else:
		# 额外检查距离，防止高速穿透
		var distance_to_target: float = global_position.distance_to(target_position)
		if distance_to_target < velocity.length() * delta:
			_reach_target()


func _reach_target() -> void:
	if has_reached_target:
		return
	has_reached_target = true
	# 对齐到准星位置
	global_position = target_position
	queue_free()


#func _on_body_entered(body: Node2D) -> void:
	## 如果碰撞到玩家或其他对象时的处理（可选）
	#if body.has_method("take_damage"):
		#body.take_damage()
	#queue_free()
