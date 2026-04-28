extends Sprite2D


# 默认准星纹理路径，若不导入外部文件，则绘制一个十字准星
@export var crosshair_texture_path: String = "res://crosshair.png"

@export var player: Node2D # 玩家结点
@export var distance: float = 100.0 # 准星固定距离
@export var show_debug: bool = false # 是否显示debug信息

var shooter_component: Node2D


func _ready() -> void:
	# 加载准星纹理
	if ResourceLoader.exists(crosshair_texture_path):
		texture = load(crosshair_texture_path)
	else:
		print("默认准星纹理丢失，将使用绘制材质")
		texture = create_default_crosshair()
	
	centered = true
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	shooter_component = get_node("../Player/ShooterComponent")


# 每帧更新准星结点的位置
func _physics_process(delta: float) -> void:
	#global_position = get_global_mouse_position() # 将准星更新到鼠标位置（已弃用）
	
	if player == null:
		return
	
	# 更新准星位置
	update_crosshair_position()
	
	# 准星位置传递给射击模块
	if shooter_component:
		shooter_component.update_aim_target(global_position)
		var player_pos: Vector2 = player.global_position
		var mouse_pos: Vector2 = get_global_mouse_position()
		var direction: Vector2 = (mouse_pos - player_pos).normalized()
		shooter_component.rotation = direction.angle()
	else:
		print("射击模块检测准星失败！")
	
	# 调试信息绘制
	if show_debug:
		queue_redraw()


# 将准星固定在一个以玩家为圆心的圆上
func update_crosshair_position():
	var player_pos: Vector2 = player.global_position
	var mouse_pos: Vector2 = get_global_mouse_position()
	
	var direction: Vector2 = (mouse_pos - player_pos).normalized()
	var crosshair_pos: Vector2 = player_pos + direction * distance
	
	global_position = crosshair_pos
	rotation = direction.angle()


func _draw() -> void:
	if not show_debug or player == null:
		return
	
	var player_pos: Vector2 = player.global_position
	var mouse_pos: Vector2 = get_global_mouse_position()
	var direction: Vector2 = (mouse_pos - player_pos).normalized()
	var crosshair_pos: Vector2 = player_pos + direction * distance
	
	# 连接线：from玩家to准星
	draw_line(to_local(player_pos), to_local(crosshair_pos), Color.GREEN, 1)
	# 连接线：from玩家to鼠标
	draw_dashed_line(to_local(player_pos), to_local(mouse_pos), Color.BLUE, 1)
	# 准星所在圆环
	draw_arc(to_local(player_pos), distance, 0, 360, 64, Color.YELLOW, 1)
	# 标记三个位置
	draw_circle(to_local(player_pos), 3, Color.GREEN)
	draw_circle(to_local(mouse_pos), 3, Color.BLUE)
	draw_circle(to_local(crosshair_pos), 3, Color.YELLOW)


# 绘制默认材质
func create_default_crosshair() -> ImageTexture:
	var size = 32
	var image = Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = size / 2.0
	var line_length = 12
	var line_thickness = 2
	
	# 绘制十字线
	for x in range(center - line_thickness/2.0, center + line_thickness/2.0):
		for y in range(center - line_length, center + line_length):
			if y >= 0 and y < size:
				image.set_pixel(x, y, Color.WHITE)
	for y in range(center - line_thickness/2.0, center + line_thickness/2.0):
		for x in range(center - line_length, center + line_length):
			if x >= 0 and x < size:
				image.set_pixel(x, y, Color.WHITE)
	
	# 绘制中心点
	for x in range(center - 1, center + 2):
		for y in range(center - 1, center + 2):
			if x >= 0 and x < size and y >= 0 and y < size:
				image.set_pixel(x, y, Color.RED)
	
	return ImageTexture.create_from_image(image)

func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
