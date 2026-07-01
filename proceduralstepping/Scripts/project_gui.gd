extends CanvasLayer

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	$Base/FPS.text = "FPS: " + str(Engine.get_frames_per_second())
