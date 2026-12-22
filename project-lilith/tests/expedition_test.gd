extends SceneTree
## Run with godot --headless --fixed-fps 60 --script tests/expedition_test.gd
const Scene = preload("res://scenes/expedition.tscn")
var game
var frames := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, message: String):
	if not ok:
		push_error("FAILED: "+message)
		quit(1)
		await process_frame

func wait_frames(n: int):
	for i in n:
		await physics_frame
		frames += 1

func move_to(x: float, z: float):
	var dest := Vector3(x,0,z)
	for i in 360:
		var diff: Vector3 = dest-game.player.position
		if diff.length()<0.12:
			break
		var action := ("up" if diff.z<0 else "down") if absf(diff.z)>0.09 else ("move_left" if diff.x<0 else "right")
		Input.action_press(action)
		await wait_frames(1)
		Input.action_release(action)
	await check(game.player.position.distance_to(dest)<0.18,"route to %s stopped at %s"%[dest,game.player.position])

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await wait_frames(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await wait_frames(2)

func check_obstacle_chase():
	# Place one resource directly across an otherwise open stretch of path.
	game.start_run(42)
	game.enemies.resize(1)
	var foe: Dictionary = game.enemies[0]
	foe.node.position = Vector3(18,0,0)
	game.player.position = Vector3(22,0,0)
	game.world.deposits[0].node.position = Vector3(20,0,0)
	for i in 180:
		game.update_enemies(1.0/60)
		await check(game.world.walkable(foe.node.position),"enemy entered an obstacle")
		if foe.wind>0:
			return
	await check(false,"enemy stuck before reaching attack range")

func cave_trip():
	await move_to(0,-13)
	await key(KEY_E)
	await check(game.underground(),"enter cave")
	await move_to(0,-104)
	await move_to(-12,-104)
	await move_to(-12,-106)
	await check(game.max_health==6 and game.world.frontier.relics.size()==3,"cave relic")
	await move_to(-12,-104)
	await move_to(0,-104)
	await move_to(0,-95)
	await key(KEY_E)
	await check(not game.underground() and game.health==6,"leave cave")
	await move_to(0,0)
	print("PASS: cave round trip and relic")

func run():
	game = Scene.instantiate()
	game.testing = true
	root.add_child(game)
	await check_obstacle_chase()
	game.start_run(42)
	await cave_trip()
	for seed_value in range(12):
		game.start_run(seed_value)
		var rocks := 0
		for entry in game.world.deposits:
			if entry.kind=="stone":
				rocks += 1
		await check(rocks>=13 and game.world.deposits.size()>100,"resources")
		await check(not game.world.walkable(Vector3(11,0,0)),"gap blocked")
		await check(game.world.walkable(Vector3.ZERO),"spawn")
		await wait_frames(1)
	game.start_run(42)
	await wait_frames(2)
	await move_to(8.6,0)
	Input.action_press("right")
	await key(KEY_SPACE)
	await check(game.dash_time>0,"dash enters cooldown")
	var remaining: float = game.dash_time
	await key(KEY_SPACE)
	await check(game.dash_time<remaining,"cannot repeat dash during cooldown")
	await wait_frames(26)
	Input.action_release("right")
	await check(game.player.position.x<9,"dash cannot cross open water")
	await move_to(-6,0)
	await check(game.dash_time<=0,"dash recharges")
	for x in range(-6,7,2):
		await move_to(x,0)
		for z in [-0.74,0.74]:
			await move_to(x,z)
			await wait_frames(90)
			await move_to(x,0)
			if game.wood>=10:
				break
		if game.wood>=10:
			break
	await check(game.wood>=10,"auto harvest")
	await move_to(6.8,0)
	await wait_frames(12)
	await check(game.need_wood>0 and game.need_wood<6,"partial delivery")
	await move_to(8,0)
	await wait_frames(60)
	await check(game.stage==game.Stage.DRAFT and game.world.crossing,"bridge")
	await key(KEY_1)
	await check(game.perk==game.Perk.DOUBLE_HAUL,"draft input")
	for x in [14.5,16,18,20,22,24,26]:
		await move_to(x,0)
		await wait_frames(160)
		if game.stone<6:
			for z in [-0.76,0.76]:
				await move_to(x,z)
				await wait_frames(140)
				await move_to(x,0)
		if game.stone>=6 and x>=22:
			break
	await move_to(25,0)
	await wait_frames(120)
	await check(game.stage==game.Stage.WIN and game.world.fire.visible,"expedition won")
	print("Full input route passed after ",frames," frames. Health ",game.health)
	await key(KEY_R)
	await check(game.stage==game.Stage.BRIDGE and game.health==6 and game.wood==0 and game.perk==0,"new run")
	for choice in [game.Perk.SWIFT_AXE, game.Perk.GUARD]:
		game.stage = game.Stage.DRAFT
		game.choose(choice)
		await check(game.attack_period()<0.3 if choice==2 else game.health==9,"perk effect")
		game.health = 1
		game.enemies[0].node.position = game.player.position+Vector3.RIGHT
		await wait_frames(50)
		await check(game.stage==game.Stage.LOST,"enemy damage and loss")
		await key(KEY_R)
		await check(game.bonus==1 and game.health==6,"loss reset")
	print("PASS: 12 layouts, progression, all perks, damage, loss and restart")
	quit()
