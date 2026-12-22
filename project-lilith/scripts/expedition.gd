extends Node3D

const Islands = preload("res://scripts/islands.gd")
const Frontier = preload("res://scripts/frontier.gd")
const Actors = preload("res://scripts/actors.gd")
const Hud = preload("res://scripts/hud.gd")
const SAVE := "user://expedition_01.cfg"
const BRIDGE_COST := 6
const BEACON_WOOD := 4
const BEACON_STONE := 6
const MAX_BONUS := 3
const REACH := 1.98
const PERIOD := 0.44

enum Stage { BRIDGE, DRAFT, BEACON, WIN, LOST }
enum Perk { NONE, DOUBLE_HAUL, SWIFT_AXE, GUARD }

var stage := Stage.BRIDGE
var perk := Perk.NONE
var world: Islands
var actors: Actors
var player: Node3D
var hud: Hud
var enemies := []
var wood := 0
var stone := 0
var need_wood := BRIDGE_COST
var need_stone := 0
var health := 5
var max_health := 5
var bonus := 0
var saved := true
var cooldown := 0.0
var hurt := 0.0
var deposit_time := 0.0
var dash_time := 0.0
var dash_dir := Vector3.ZERO
var facing := Vector3.RIGHT
var target := {}
var run_seed: int
var sound: AudioStreamPlayer
var sounds := {}
var testing := false

func _ready():
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d4e5ff")
	env.ambient_light_energy = 0.43
	$Camera.environment = env
	get_viewport().msaa_3d = Viewport.MSAA_4X
	sound = AudioStreamPlayer.new()
	sound.volume_db = -15
	add_child(sound)
	hud = Hud.new()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.game = self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not testing:
		var cfg := ConfigFile.new()
		if cfg.load(SAVE)==OK:
			bonus = clampi(int(cfg.get_value("camp","bonus",0)),0,MAX_BONUS)
	slots.testing = testing

var selecting := true
var has_world := false
var mode := 0
var exploring := false
var slots := preload("res://scripts/world_save.gd").new()
var outdoor: Islands
var interior: Islands
var collected := []
var defeated := []
var removed := {}
var save_timer := 0.0
var menu_slots := {}

func has_save(which: int) -> bool:
	if not menu_slots.has(which):
		menu_slots[which] = slots.load_slot(which)
	return not menu_slots[which].is_empty()

func saved_seed(which: int) -> int:
	return menu_slots[which].seed if has_save(which) else 0

func store_world():
	if mode==0 or not has_world:
		return
	var p := player.position
	saved = slots.save_slot(mode,{
		"seed":run_seed,"pos":[p.x,p.z],"cave":underground(),"exploring":exploring,
		"removed":removed.keys(),"relics":collected,"defeated":defeated,
		"wood":wood,"stone":stone,"need_wood":need_wood,"need_stone":need_stone,
		"stage":stage,"perk":perk,"health":health,"max_health":max_health})
	menu_slots.erase(mode)
	save_timer = 5.0

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and has_world:
		store_world()

func start_run(value: int):
	open_world(0,value,false)

func open_world(which: int, value: int, resume: bool):
	var data := slots.load_slot(which) if resume else {}
	if resume and data.is_empty():
		saved = false
		return
	if outdoor:
		outdoor.queue_free()
		interior.queue_free()
		player.queue_free()
	mode = which
	selecting = false
	has_world = true
	saved = true
	run_seed = data.get("seed",value)
	exploring = data.get("exploring",false)
	collected = data.get("relics",[])
	defeated = data.get("defeated",[])
	removed = {}
	for id in data.get("removed",[]):
		removed[id] = true
	stage = data.get("stage",Stage.BRIDGE)
	perk = data.get("perk",Perk.NONE)
	need_wood = data.get("need_wood",BRIDGE_COST)
	need_stone = data.get("need_stone",0)
	wood = data.get("wood",0)
	stone = data.get("stone",0)
	max_health = data.get("max_health",5+bonus)
	health = data.get("health",max_health)
	outdoor = Islands.new()
	interior = Islands.new()
	add_child(outdoor)
	add_child(interior)
	var coords: Array = data.get("pos",[0,0])
	var spawn := Vector3(coords[0],0,coords[1])
	var cave: bool = data.get("cave",false)
	outdoor.generate(run_seed,mode,removed,false,Vector3.ZERO if cave else spawn)
	interior.generate(run_seed,mode,removed,true,Vector3.ZERO)
	for layer in [outdoor,interior]:
		for point in layer.frontier.relics.keys():
			if Frontier.SHRINES.find(point) in collected:
				layer.frontier.relics[point].queue_free()
				layer.frontier.relics.erase(point)
	if stage!=Stage.BRIDGE:
		outdoor.bridge()
	if stage==Stage.WIN or exploring:
		outdoor.light_beacon()
	actors = Actors.new()
	player = actors.make_player(self)
	actors.cargo(wood,stone)
	enemies.clear()
	var locations := [Vector3(16,0,-0.4),Vector3(22,0,0.5),Vector3(27,0,0)]
	for i in locations.size():
		if i not in defeated:
			enemies.append({"id":i,"node":actors.slime(outdoor,locations[i]),"hp":5,"max_hp":5,"wind":0.0,"rest":0.0,"side":1})
	switch_layer(cave,spawn)
	if not resume:
		store_world()
	save_timer = 5.0

func switch_layer(cave: bool, spawn: Vector3):
	world = interior if cave else outdoor
	outdoor.visible = not cave
	interior.visible = cave
	world.stream(spawn,true)
	player.position = spawn
	$Sun.light_energy = 0.24 if cave else 0.92
	hurt = 0
	deposit_time = 0
	dash_time = 0
	cooldown = 0
	facing = Vector3.RIGHT
	target = {}
	$Camera.position = camera_goal()

func underground() -> bool:
	return world == interior

func entrance() -> Vector3:
	return Frontier.EXIT if underground() else Frontier.MOUTH

func camera_goal() -> Vector3:
	return Vector3(player.position.x+1.3,15,player.position.z+13.7)

func _unhandled_key_input(event: InputEvent):
	if selecting or not event.pressed or event.echo:
		return
	if event.keycode==KEY_ESCAPE:
		store_world()
		selecting = true
		return
	if stage == Stage.DRAFT:
		match event.keycode:
			KEY_1: choose(Perk.DOUBLE_HAUL)
			KEY_2: choose(Perk.SWIFT_AXE)
			KEY_3: choose(Perk.GUARD)
	elif stage in [Stage.WIN,Stage.LOST]:
		if event.keycode == KEY_R:
			if mode==0:
				start_run(randi_range(1,999999999))
			else:
				if stage==Stage.WIN:
					exploring = true
				else:
					health = max_health
					switch_layer(false,Vector3.ZERO)
				stage = Stage.BEACON
				store_world()
	elif event.keycode == KEY_E and player.position.distance_to(entrance())<2.1:
		switch_layer(not underground(),Frontier.MOUTH+Vector3.BACK if underground() else Frontier.EXIT+Vector3.FORWARD)
		tone(360)
	elif event.keycode == KEY_SPACE and dash_time<=0:
		dash_dir = facing
		dash_time = 1.1

func choose(choice: Perk):
	if stage != Stage.DRAFT:
		return
	perk = choice
	if choice == Perk.GUARD:
		max_health += 3
		health = max_health
	stage = Stage.BEACON
	need_wood = BEACON_WOOD
	need_stone = BEACON_STONE
	tone(670)
	store_world()

func _physics_process(delta: float):
	if selecting or stage not in [Stage.BRIDGE,Stage.BEACON]:
		return
	world.stream(player.position)
	save_timer -= delta
	if mode!=0 and save_timer<=0:
		store_world()
	var input := Input.get_vector("move_left","right","up","down")
	var dir := Vector3(input.x,0,input.y)
	if dir != Vector3.ZERO:
		facing = dir
	dash_time -= delta
	hurt = maxf(0,hurt-delta)
	var step := dir*delta*5.3
	if dash_time>0.93:
		step = dash_dir*delta*14
	var p := player.position
	for axis in [Vector3.AXIS_X,Vector3.AXIS_Z]:
		var next := p
		next[axis] += step[axis]
		if world.walkable(next):
			p = next
	player.position = p
	world.clear_view(p)
	for point: Vector3 in world.frontier.relics.keys():
		if point.distance_to(p)<1.3:
			world.frontier.relics[point].queue_free()
			world.frontier.relics.erase(point)
			collected.append(Frontier.SHRINES.find(point))
			max_health += 1
			health = max_health
			tone(930)
	$Camera.position = $Camera.position.lerp(camera_goal(),1-exp(-delta*8))
	if stage == Stage.BEACON and not underground():
		update_enemies(delta)
	if stage == Stage.LOST:
		return
	cooldown = maxf(0,cooldown-delta)
	deposit_time -= delta
	target = {}
	var site := Vector3(8 if stage==Stage.BRIDGE else 25,0,0)
	if not underground() and p.distance_to(site)<1.48 and ((wood>0 and need_wood>0) or (stone>0 and need_stone>0)):
		if deposit_time<=0:
			deposit(site)
	else:
		if stage==Stage.BEACON and not underground():
			target = nearest(enemies)
		if target.is_empty():
			target = nearest(world.deposits)
		if not target.is_empty():
			dir = target.node.position-p
			if cooldown<=0:
				strike()
	actors.animate(delta,dir,cooldown/attack_period(),hurt)

func attack_period() -> float:
	return PERIOD * (0.54 if perk==Perk.SWIFT_AXE else 1.0)

func nearest(items: Array) -> Dictionary:
	var result := {}
	var best := REACH
	for item in items:
		var dist := player.position.distance_to(item.node.position)
		if dist<best:
			best = dist
			result = item
	return result

func strike():
	cooldown = attack_period()
	target.hp -= 1
	var node: Node3D = target.node
	var p := node.position
	tone(195 if target.has("kind") else 130)
	if target.hp>0:
		var t := node.create_tween()
		t.tween_property(node,"rotation:z",0.17,0.06)
		t.tween_property(node,"rotation:z",0.0,0.12)
		return
	if target.has("kind"):
		var count := 4 if perk==Perk.DOUBLE_HAUL else 2
		var timber: bool = target.kind=="wood"
		if timber:
			wood += count
		else:
			stone += count
		removed[world.resource_id(p)] = true
		world.deposits.erase(target)
		actors.cargo(wood,stone)
		fly(p+Vector3.UP, player.position+Vector3.UP,timber)
		tone(480)
	else:
		defeated.append(target.id)
		enemies.erase(target)
		tone(310)
	target = {}
	var tween := node.create_tween()
	tween.tween_property(node,"scale",Vector3.ZERO,0.17)
	tween.tween_callback(node.queue_free)

func fly(from: Vector3, to: Vector3, timber: bool):
	if timber:
		actors.art.pole(Vector3.ZERO,0.25,0.81,Color("b1602e"),1,Vector3(0,0,1.3))
	else:
		actors.art.gem(Vector3.ZERO,Vector3.ONE*0.49,Color("899bb0"))
	var item := actors.art.finish(world,from)
	var t := item.create_tween()
	t.tween_property(item,"position",(from+to)/2+Vector3.UP*0.85,0.12)
	t.tween_property(item,"position",to,0.13)
	t.tween_callback(item.queue_free)

func deposit(site: Vector3):
	deposit_time = 0.14
	var timber := wood>0 and need_wood>0
	if timber:
		wood -= 1
		need_wood -= 1
	else:
		stone -= 1
		need_stone -= 1
	actors.cargo(wood,stone)
	fly(player.position+Vector3.UP,site,timber)
	tone(780-30*(need_wood+need_stone))
	if need_wood+need_stone>0:
		return
	if stage==Stage.BRIDGE:
		world.bridge()
		stage = Stage.DRAFT
	else:
		actors.body.visible = true
		world.light_beacon()
		stage = Stage.WIN
		bonus = mini(MAX_BONUS,bonus+1)
		if not testing:
			var cfg := ConfigFile.new()
			cfg.set_value("camp","bonus",bonus)
			saved = cfg.save(SAVE)==OK
	store_world()

func update_enemies(delta: float):
	for foe in enemies:
		var n: Node3D = foe.node
		var diff := player.position-n.position
		foe.rest -= delta
		if foe.wind>0:
			foe.wind -= delta
			n.scale.y = 0.62 if foe.wind>0 else 1.0
			if foe.wind<=0:
				foe.rest = 1.1
				if diff.length()<1.6 and hurt<=0 and dash_time<=0.93:
					health -= 1
					hurt = 1.05
					tone(90)
					if health<=0:
						actors.body.visible = true
						stage = Stage.LOST
						store_world()
						return
		elif diff.length()<1.25 and foe.rest<=0:
			foe.wind = 0.54
		elif diff.length()<5.6 and diff.length()>0.85:
			n.rotation.y = atan2(diff.x,diff.z)
			n.position = chase_step(n.position, diff.normalized()*delta*2.35, foe)

func chase_step(origin: Vector3, step: Vector3, foe: Dictionary) -> Vector3:
	if world.walkable(origin+step):
		return origin+step
	# Probe increasingly wide turns. Prefer the last successful side on ties
	# so a slime facing a trunk head-on keeps moving around it.
	for turn in [PI/6, PI/3, PI/2, 2*PI/3]:
		for side in [foe.side, -foe.side]:
			var next := origin+step.rotated(Vector3.UP, turn*side)
			if world.walkable(next):
				foe.side = side
				return next
	return origin

func tone(hz: int):
	if testing:
		return
	if not sounds.has(hz):
		var wave := AudioStreamWAV.new()
		wave.format = AudioStreamWAV.FORMAT_8_BITS
		wave.mix_rate = 22050
		var data := PackedByteArray()
		for i in 2400:
			data.append(int(100*sin(TAU*hz*i/22050.0)*pow(1-i/2400.0,3)) & 255)
		wave.data = data
		sounds[hz] = wave
	sound.stream = sounds[hz]
	sound.play()
