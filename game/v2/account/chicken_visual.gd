extends Node3D
## Original chicken frames and saddle offsets, driven only by server state.

const Presenter = preload("res://v2/characters/appearance_presenter.gd")
const Original = preload("res://world/chicken_mount.gd")
const Direction = preload("res://player/directional_animation.gd")
var actor: Node3D
var rider: Presenter
var sprite: AnimatedSprite3D


func _ready() -> void:
	sprite = AnimatedSprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.pixel_size = 0.04
	sprite.position.y = 1.12
	sprite.sprite_frames = Original.make_frames()
	add_child(sprite)
	sprite.play(&"idle_down_left")


func present(
	show_mount: bool, mounted: bool, at: Vector3, facing: StringName, walking: bool
) -> void:
	visible = show_mount
	rider.riding = show_mount and mounted
	rider.position.y = 1.05
	if not visible:
		return
	global_position = actor.global_position if mounted else at
	var direction := String(facing) if mounted else "down_left"
	sprite.position = Vector3.UP * 1.12
	if mounted:
		if direction == "down":
			sprite.position += rider.movement_view.global_basis.z * 1.1
		rider.position.y += Original.RIDER_LIFT + (0.45 if direction == "down" else 0.0)
	sprite.flip_h = direction.contains("right")
	direction = direction.replace("right", "left")
	if direction == "up_left":
		direction = "up"
	Direction.play_direction(sprite, StringName(direction), mounted and walking)
