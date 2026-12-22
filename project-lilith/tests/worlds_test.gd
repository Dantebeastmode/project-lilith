extends SceneTree
## Exercises the real selection UI and world streaming without touching player saves.
var game
var failed := false

func _initialize():
	run.call_deferred()

func verify(ok: bool, message: String):
	if not ok:
		failed = true
		push_error(message)

func press(code: Key):
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
		await process_frame

func run():
	game = preload("res://scenes/expedition.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	await process_frame
	await press(KEY_2)
	game.hud.seed_field.text = "1234"
	await press(KEY_ENTER)
	verify(game.mode==1 and game.run_seed==1234,"select Adventure")
	var origin := Vector3(-4,0,-2)
	game.player.position = origin+Vector3.BACK*1.1
	for i in 100:
		await physics_frame
	verify(game.removed.has("s:-4:-2"),"harvest tree")
	await press(KEY_ESCAPE)
	await press(KEY_3)
	game.hud.seed_field.text = "5678"
	await press(KEY_ENTER)
	verify(game.mode==2 and game.run_seed==5678 and game.wood==0,"select Endless")
	Input.action_press("move_left")
	for i in 1550:
		await physics_frame
	Input.action_release("move_left")
	verify(game.player.position.x < -125,"walk beyond Adventure limits")
	verify(game.world.chunks.size()<=25,"bounded chunks")
	var far: Vector3 = game.player.position
	await press(KEY_ESCAPE)
	await press(KEY_2)
	await press(KEY_N)
	verify(game.hud.confirming,"confirm replacement")
	await press(KEY_ESCAPE)
	await press(KEY_ENTER)
	verify(game.mode==1 and game.wood>=2 and game.run_seed==1234,"Adventure slot restored")
	verify(not game.world.deposits.any(func(item): return item.node.position==origin),"tree stays gone")
	game.world.stream(Vector3(80,0,0),true)
	game.world.stream(Vector3.ZERO,true)
	verify(not game.world.deposits.any(func(item): return item.node.position==origin),"harvest survives chunk eviction")
	verify(game.world.terrain.terrain(Vector2i(-65,0))=="water","Adventure boundary")
	await press(KEY_ESCAPE)
	await press(KEY_3)
	await press(KEY_ENTER)
	verify(game.mode==2 and game.player.position.distance_to(far)<0.25,"Endless slot restored")
	game.stage = game.Stage.LOST
	game.health = 0
	await press(KEY_R)
	verify(game.health==game.max_health and game.run_seed==5678,"persistent respawn")
	game.world.bridge()
	game.stage = game.Stage.DRAFT
	await press(KEY_2)
	game.wood = 4
	game.stone = 6
	for i in 10:
		game.deposit(Vector3(25,0,0))
	await press(KEY_R)
	game.store_world()
	game.open_world(2,0,true)
	verify(game.exploring and game.world.fire.visible and game.world.crossing,"post-win exploration restored")
	await press(KEY_ESCAPE)
	await press(KEY_1)
	await press(KEY_ENTER)
	verify(game.mode==0 and not game.world.crossing,"fresh expedition")
	if not failed:
		print("PASS: mode selection, streaming, persistence, respawn, exploration")
	quit(1 if failed else 0)
