extends SceneTree

func _init():
	var px = Parallax2D.new()
	px.repeat_size = Vector2(1000.0, 0.0)
	px.repeat_times = 3
	print('repeat_size:', px.repeat_size, 'repeat_times:', px.repeat_times)
	quit()
