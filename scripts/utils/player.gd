# scripts/utils/player.gd
extends CharacterBody2D
class_name Player

@export var speed: float = 30
const STOP_RADIUS := 8.0  # ระยะที่ถือว่า "ถึงแล้ว"

# ➊ อ้างอิง TileMap ที่ชื่อ 0_groud
@onready var ground: TileMapLayer = get_node("../../0_groud") as TileMapLayer

var target: Vector2
var auto_move: bool = false  # โหมด “คลิกแล้วให้วิ่งไปจุดหมาย”

func _ready() -> void:
	target = global_position

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_set_target_to_mouse()
	elif InputMap.has_action("click") and event.is_action_pressed("click"):
		_set_target_to_mouse()

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if direction != Vector2.ZERO:
		auto_move = false
		velocity = direction.normalized() * speed
	else:
		if auto_move:
			var to_target := target - global_position
			if to_target.length() > STOP_RADIUS:
				velocity = to_target.normalized() * speed
			else:
				velocity = Vector2.ZERO
				auto_move = false
		else:
			velocity = Vector2.ZERO

	move_and_slide()

	if ground:
		var rect = ground.get_used_rect()
		var tile_size = ground.tile_set.tile_size
		var min_bound = rect.position * tile_size
		var max_bound = (rect.position + rect.size) * tile_size
		global_position.x = clamp(global_position.x, min_bound.x, max_bound.x)
		global_position.y = clamp(global_position.y, min_bound.y, max_bound.y)

func _set_target_to_mouse() -> void:
	target = get_global_mouse_position()
	auto_move = true
