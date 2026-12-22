extends Node3D

const Shapes = preload("res://scripts/shapes.gd")
const Breeze = preload("res://scripts/breeze.gd")
const EAST := 22
const PLANK := Color("bd7040")
const BARK := Color("794332")
const GOLD := Color("ffb735")
var art := Shapes.new()
var frontier := preload("res://scripts/frontier.gd").new()
var rng := RandomNumberGenerator.new()
var land := {}
var deposits := []
var crossing := false
var beacon: Node3D
var fire: Node3D
var faded: StandardMaterial3D

const CHUNK := 4
var terrain := preload("res://scripts/terrain.gd").new()
var chunks := {}
var pending := []
var center := Vector2i.MAX
var removed := {}
var cave := false
var sea: MeshInstance3D
var weather: Node3D

func generate(run_seed: int, mode: int, cleared: Dictionary, interior: bool, spawn: Vector3):
	removed = cleared
	cave = interior
	terrain.configure(run_seed,mode)
	faded = art.material.duplicate()
	faded.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	faded.albedo_color = Color(1,1,1,0.26)
	frontier.generate(self,run_seed,cave)
	if cave:
		return
	sea = MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.scale = Vector3(35,1,35)
	var water := ShaderMaterial.new()
	water.shader = preload("res://scripts/sea.gdshader")
	water.set_shader_parameter("phase",terrain.phase)
	sea.material_override = water
	add_child(sea)
	weather = Node3D.new()
	add_child(weather)
	for bank in [0,EAST]:
		var breeze := Breeze.new()
		breeze.position.x = bank
		weather.add_child(breeze)
	site(8)
	site(25)
	tower()
	stream(spawn,true)

func stream(p: Vector3, immediate := false):
	if cave:
		return
	var here := Vector2i(floori(p.x/(2*CHUNK)),floori(p.z/(2*CHUNK)))
	if center != here:
		center = here
		sea.position = Vector3(here.x*8,-0.85,here.y*8)
		weather.position = Vector3(here.x*8,0,here.y*8)
		pending.clear()
		for key: Vector2i in chunks.keys():
			if absi(key.x-here.x)>2 or absi(key.y-here.y)>2:
				unload_chunk(key)
		for x in range(-2,3):
			for z in range(-2,3):
				var key := here+Vector2i(x,z)
				if not chunks.has(key):
					pending.append(key)
		pending.sort_custom(func(a,b): return a.distance_squared_to(here)<b.distance_squared_to(here))
	# Only build a single incoming chunk per tick during ordinary travel.
	while not pending.is_empty():
		load_chunk(pending.pop_front())
		if not immediate:
			break

func unload_chunk(key: Vector2i):
	var chunk: Dictionary = chunks[key]
	for cell in chunk.cells:
		land.erase(cell)
	if chunk.ground:
		chunk.ground.queue_free()
	for item in chunk.items:
		if deposits.has(item):
			deposits.erase(item)
			item.node.queue_free()
	chunks.erase(key)

func load_chunk(key: Vector2i):
	var cells := []
	var ground: MeshInstance3D
	for x in CHUNK:
		for z in CHUNK:
			var c := key*CHUNK+Vector2i(x,z)
			if terrain.terrain(c)=="water" or (absi(c.x)<4 and c.y>=-11 and c.y<=-8):
				continue
			land[c] = true
			cells.append(c)
			var p := Vector3(c.x*2,0,c.y*2)
			art.box(p-Vector3.UP*0.14,Vector3(2,0.28,2),terrain.color_at(c))
			for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if terrain.terrain(c+d)=="water":
					art.box(p-Vector3.UP*0.44,Vector3(2,0.52,2),Color("a46442"))
					art.box(p-Vector3.UP*0.76,Vector3(2.38,0.26,2.38),Color("f6da94"))
					break
			rng.seed = hash(c)
			if (c.y==0 and absi(c.x)<15) or (c.x==0 and c.y<0 and c.y>=-7):
				for j in 5:
					var at := p+Vector3(rng.randf_range(-0.83,0.83),0,rng.randf_range(-0.46,0.46))
					art.gem(at,Vector3(0.62,0.045,0.39),Color("debf81"))
			else:
				meadow_detail(p)
	if cells:
		ground = art.finish(self)
	var first := deposits.size()
	for c: Vector2i in cells:
		var pos := Vector3(c.x*2,0,c.y*2)
		rng.seed = hash(Vector3i(c.x,c.y,terrain.run_seed))
		match terrain.deposit(c):
			"wood": tree(pos)
			"stone": rock(pos)
	chunks[key] = {"ground":ground,"cells":cells,"items":deposits.slice(first)}

func resource_id(pos: Vector3) -> String:
	return "%s:%d:%d"%["c" if cave else "s",int(pos.x),int(pos.z)]

func meadow_detail(p: Vector3):
	# The tile position fixes the meadow pattern independently of resource rolls.
	var detail := RandomNumberGenerator.new()
	detail.seed = hash(p)
	for i in 5:
		var at := p + Vector3(detail.randf_range(-0.87,0.87),0,detail.randf_range(-0.87,0.87))
		if absf(at.z)<0.75:
			continue
		var grass := Color("478743") if i%2 else Color("adcf57")
		var h := detail.randf_range(0.12,0.24)
		for side in [-1,1]:
			art.box(at+Vector3(side*0.05,h*0.4,0),Vector3(0.055,h,0.05),grass,Vector3(0,0,-side*0.54))
		if i == 0 and detail.randf()<0.65:
			var petal := Color("fff7d4") if detail.randf()<0.65 else Color("ff9768")
			for j in 2:
				var stem := at+Vector3(j*0.18,0.1,-j*0.12)
				art.box(stem,Vector3(0.03,0.2,0.03),Color("457845"))
				var flower := stem+Vector3.UP*0.10
				art.box(flower,Vector3(0.18,0.055,0.08),petal)
				art.box(flower,Vector3(0.08,0.05,0.18),petal)
				art.box(flower+Vector3.UP*0.035,Vector3.ONE*0.07,GOLD)

func tree(pos: Vector3):
	if removed.has(resource_id(pos)):
		return
	var detail := RandomNumberGenerator.new()
	detail.seed = hash(pos)
	var h := rng.randf_range(0.86,1.17)
	art.gem(Vector3(0,0.02,0),Vector3(1.36,0.044,1.04),Color("56913c"))
	art.pole(Vector3.UP*0.7,0.43,1.4,BARK,0.65)
	for i in 4:
		var angle := i*PI/2
		var root_pos := Vector3(0.25,0.12,0).rotated(Vector3.UP,angle)
		art.box(root_pos,Vector3(0.51,0.18,0.18),BARK,Vector3(0,angle,-0.44))
	if rng.randf() < 0.55:
		var fir := Color("126550").lerp(Color("348549"),detail.randf())
		var lean := detail.randf_range(-0.075,0.075)
		for i in 3:
			var center := Vector3(lean*i,1.29+0.51*i,0)
			var width := 1.86-i*0.39
			art.pole(center,width,1.33,fir.lightened(i*0.075),0.08,Vector3(0,i*0.36,-lean))
			art.pole(center-Vector3.UP*0.69,width*0.89,0.09,fir.darkened(0.18),1.09)
	else:
		var leaf := Color("438839").lerp(Color("80a83b"),detail.randf())
		if rng.randf()>=0.8:
			leaf = Color("df7130")
		art.gem(Vector3.UP*1.61,Vector3(1.85,1.57,1.78),leaf.darkened(0.12))
		for i in 3:
			var angle := i*TAU/3
			var limb := Vector3(0.33,1.09,0).rotated(Vector3.UP,angle)
			art.pole(limb,0.19,0.99,BARK,0.66,Vector3(0,angle,-0.84))
			var tuft := Vector3(0.58,detail.randf_range(1.55,1.96),0).rotated(Vector3.UP,angle)
			art.gem(tuft,Vector3(1.05,1.04,1.05),leaf.lightened(i*0.043))
		art.gem(Vector3(-0.09,2.2,0.05),Vector3(1.42,1.16,1.29),leaf.lightened(0.15))
	var node := art.finish(self,pos)
	node.rotation.y = detail.randf_range(0,TAU)
	node.scale = Vector3.ONE*h
	deposits.append({"node":node, "kind":"wood","hp":3,"max_hp":3})

func rock(pos: Vector3):
	if removed.has(resource_id(pos)):
		return
	for i in 3:
		art.gem(Vector3(i*0.46-0.46,0.31,i%2*0.37),Vector3(1.12,1.52-i*0.33,1.14),Color("77869b").lightened(i*0.11),Vector3(0.15,i,-0.35))
	art.pole(Vector3(0.1,0.91,0.19),0.34,0.74,Color("76eff5"),0.24,Vector3(0,0,-0.4))
	deposits.append({"node":art.finish(self,pos), "kind":"stone","hp":4,"max_hp":4})

func site(x: float):
	for side in [-1,1]:
		art.pole(Vector3(x,0.45,side*1.24),0.24,1.15,BARK)
		art.pole(Vector3(x,0.94,side*1.24),0.27,0.11,GOLD)
		art.box(Vector3(x+0.3,0.76,side*1.24),Vector3(0.54,0.27,0.045),Color("ed5035"))
	art.pole(Vector3(x,0.025,0),2.25,0.04,GOLD)
	art.pole(Vector3(x,0.052,0),2.04,0.03,PLANK)
	for i in [-1,1]:
		art.box(Vector3(x,0.075,0.21*i),Vector3(0.67,0.03,0.14),Color.WHITE,Vector3(0,i*0.72,0))
	art.finish(self)

func bridge():
	crossing = true
	for i in 10:
		var x := 9.2+i*0.4
		art.box(Vector3(x,-0.06,0),Vector3(0.383,0.16,2.45),PLANK.lightened((i%3)*0.08))
		for s in [-1,1]:
			art.pole(Vector3(x,0.026,s*0.98),0.075,0.02,BARK)
			if i%3==0:
				art.pole(Vector3(x,0,1.21*s),0.24,1.86,BARK)
				art.pole(Vector3(x,0.79,1.21*s),0.27,0.12,GOLD)
	for s in [-1,1]:
		art.box(Vector3(11,0.59,s*1.21),Vector3(4,0.12,0.13),PLANK)
	var deck := art.finish(self)
	deck.position.y = -1.2
	deck.create_tween().tween_property(deck,"position:y",0.0,0.44).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func tower():
	art.pole(Vector3.UP*1.12,1.62,2.24,Color("ede2c2"),0.68)
	for i in 3:
		art.pole(Vector3.UP*(0.36+0.8*i),1.62-i*0.18,0.21,Color("c44e34"))
	art.pole(Vector3.UP*2.3,1.8,0.26,BARK)
	for x in [-1,1]:
		for z in [-1,1]:
			art.pole(Vector3(x*0.45,2.88,z*0.45),0.1,1,BARK)
	art.pole(Vector3.UP*3.64,1.86,0.82,Color("c84437"),0.06)
	beacon = art.finish(self,Vector3(25,0,-2.6))
	art.gem(Vector3.UP*2.9,Vector3.ONE*1.04,Color("fff479"))
	fire = art.finish(beacon)
	fire.visible = false

func light_beacon():
	fire.visible = true
	for i in 8:
		var angle := i*PI/4
		var ray := Vector3(cos(angle),sin(angle),0)
		art.box(ray*1.32,Vector3(0.9,0.09,0.09),Color("ffdf58"),Vector3(0,0,angle))
	var rays := art.finish(fire,Vector3(0,2.9,0.68))
	rays.create_tween().set_loops().tween_property(rays,"rotation:z",TAU,9.0).from(0.0)
	var glow := OmniLight3D.new()
	fire.add_child(glow)
	glow.position = Vector3(0,2.9,0.75)
	glow.light_color = Color("ffcf42")
	glow.light_energy = 4.0

func clear_view(p: Vector3):
	for item in deposits:
		if item.kind=="wood" and absf(item.node.position.x-p.x)<14:
			var node: MeshInstance3D = item.node
			var offset := node.position-p
			var occludes := absf(offset.x)<1.26 and offset.z>0.12 and offset.z<2.9
			node.material_override = faded if occludes else art.material

func walkable(p: Vector3) -> bool:
	if crossing and p.x>8 and p.x<14 and abs(p.z)<0.94:
		return true
	for dx in [-0.24,0.24]:
		for dz in [-0.24,0.24]:
			if not land.has(Vector2i(roundi((p.x+dx)/2),roundi((p.z+dz)/2))):
				return false
	if beacon and p.distance_to(beacon.position)<1.04:
		return false
	for item in deposits:
		if p.distance_to(item.node.position)<0.73:
			return false
	return true
