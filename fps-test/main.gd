extends Node

func _ready() -> void:
	Engine.max_fps = 60.0

func _process(delta: float) -> void:
	print(Engine.get_frames_per_second())
