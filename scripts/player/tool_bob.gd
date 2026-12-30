extends Node3D
## Put on the tool holder under the camera.
@export var body: CharacterBody3D
var _t := 0.0
@onready var _home := position

func _process(delta: float) -> void:
	var speed := 0.0
	if body:
		speed = Vector2(body.velocity.x, body.velocity.z).length()
	var walk := clampf(speed / 3.0, 0.0, 1.0)
	_t = fposmod(_t + delta * lerpf(1.6, 9.0, walk), TAU * 2.0)
	var amp := lerpf(0.004, 0.018, walk)
	position = _home + Vector3(cos(_t * 0.5) * amp, sin(_t) * amp, 0.0)
