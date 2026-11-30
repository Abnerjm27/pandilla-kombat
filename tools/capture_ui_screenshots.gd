extends SceneTree

func _initialize() -> void:
	_run()

func _run() -> void:
	var out_dir := "C:/Users/abner/.gemini/antigravity/scratch/pandilla-kombat/tools/ui_shots"
	DirAccess.make_dir_recursive_absolute(out_dir)

	var mm: Node = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(mm)
	await create_timer(0.3).timeout
	var img1: Image = root.get_texture().get_image()
	img1.save_png(out_dir + "/main_menu.png")

	mm._options_overlay.visible = true
	await create_timer(0.15).timeout
	root.get_texture().get_image().save_png(out_dir + "/options_modal.png")

	mm._reset_confirm_overlay.visible = true
	await create_timer(0.15).timeout
	root.get_texture().get_image().save_png(out_dir + "/reset_confirm.png")
	mm.queue_free()

	await create_timer(0.1).timeout
	var gs: Node = root.get_node("GameState")
	gs.tag_mode = false
	gs.vs_cpu = false
	gs.p1_id = "c6"
	gs.p2_id = "c7"
	var cs: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs)
	await create_timer(0.6).timeout
	var img2: Image = root.get_texture().get_image()
	img2.save_png(out_dir + "/character_select_1v1.png")
	cs.queue_free()

	await create_timer(0.1).timeout
	gs.tag_mode = true
	gs.vs_cpu = true
	var cs_tag: Node = load("res://scenes/character_select.tscn").instantiate()
	root.add_child(cs_tag)
	await create_timer(0.6).timeout
	root.get_texture().get_image().save_png(out_dir + "/character_select_2v2.png")
	cs_tag.queue_free()
	quit(0)
