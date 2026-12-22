extends Node3D

const Shapes = preload("res://scripts/shapes.gd")
const Breeze = preload("res://scripts/breeze.gd")
const EAST := 22
const PLANK := Color("bd7040")
const BARK := Color("794332")
const GOLD := Color("ffb735")
var art := Shapes.new()
var rng := RandomNumberGenerator.new()
var land := {}
var deposits := []
var crossing := false
var beacon: Node3D
var fire: Node3D
var faded: StandardMaterial3D

func generate(run_seed: int):
	rng.seed = run_seed
	faded = art.material.duplicate()
	faded.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	faded.albedo_color = Color(1,1,1,0.26)
	var sea := MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.scale = Vector3(70,1,50)
	sea.position.y = -0.85
	var water := ShaderMaterial.new()
	water.shader = preload("res://scripts/sea.gdshader")
	sea.material_override = water
	add_child(sea)
	for center in [0,EAST]:
		island(center)
		var breeze := Breeze.new()
		breeze.position.x = center
		add_child(breeze)
	site(8)
	site(25)
	tower()
	for center in [0,EAST]:
		var slots := []
		for x in range(-3,4):
			for z in range(-2,3):
				if abs(x)+abs(z) > 4 or z == 0 or (center == EAST and abs(x*2-3)<2 and abs(z)<2):
					continue
				if center == 0 and x == 0 and abs(z) == 1:
					continue
				slots.append(Vector3(center+x*2+rng.randf_range(-0.4,0.4),0,z*2+rng.randf_range(-0.4,0.4)))
		# Sample without replacement, guaranteeing enough of each resource.
		for i in 14:
			var pos: Vector3 = slots.pop_at(rng.randi_range(0, slots.size()-1))
			if center == EAST and i < 7:
				rock(pos)
			else:
				tree(pos)

func island(center: int):
	for x in range(-4,5):
		for z in range(-3,4):
			if abs(x)+abs(z) > 5 or (abs(x)+abs(z)==5 and rng.randf()<0.22):
				continue
			var p := Vector3(center+x*2,0,z*2)
			land[Vector2i(center/2+x,z)] = true
			art.box(p-Vector3.UP*0.78,Vector3(2.44,0.24,2.44),Color("a4f3dc"))
			art.box(p-Vector3.UP*0.64,Vector3(2.28,0.42,2.28),Color("fed88b"))
			art.box(p-Vector3.UP*0.39,Vector3(2.04,0.46,2.04),Color("b87545"))
			var grass := Color("80ba66") if center == 0 else Color("a7b756")
			art.box(p-Vector3.UP*0.13,Vector3(2,0.26,2),grass.lightened(rng.randf_range(0,0.09)))
			for j in 8:
				var at := p + Vector3(rng.randf_range(-0.92,0.92),0,rng.randf_range(-0.92,0.92))
				if abs(at.z)<0.65:
					if j%2 == 0:
						art.gem(at,Vector3(0.58,0.04,0.36),Color("e7c787"))
					continue
				var color := Color("58a94d") if j%2==0 else Color("b6df5e")
				for k in [-1,1]:
					art.box(at+Vector3(k*0.038,0.065,0),Vector3(0.053,0.17,0.045),color,Vector3(0,0,-k*0.36))
				if j==0:
					art.gem(at+Vector3.UP*0.17,Vector3.ONE*0.15,Color("fff5df") if x%2 else GOLD)
	art.finish(self)

func tree(pos: Vector3):
	art.gem(Vector3(0,0.02,0),Vector3(1.36,0.044,1.04),Color("56913c"))
	var h := rng.randf_range(0.86,1.17)
	art.pole(Vector3.UP*0.56,0.44,1.12,BARK,0.7)
	if rng.randf() < 0.55:
		for i in 3:
			art.pole(Vector3.UP*(1.28+0.52*i),2.1-i*0.41,1.55,Color("147656").lightened(0.1*i),0.04)
	else:
		var leaf := Color("469c38") if rng.randf()<0.8 else Color("ec8530")
		art.gem(Vector3.UP*1.6,Vector3(2.04,1.88,1.84),leaf)
		art.gem(Vector3(0.25,2.12,0),Vector3(1.48,1.32,1.45),leaf.lightened(0.13))
		art.gem(Vector3(-0.65,1.7,0.32),Vector3.ONE*1.06,leaf.lightened(0.07))
	var node := art.finish(self,pos)
	node.scale = Vector3.ONE*h
	deposits.append({"node":node, "kind":"wood","hp":3,"max_hp":3})

func rock(pos: Vector3):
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
		if item.kind=="wood":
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
	if p.distance_to(beacon.position)<1.04:
		return false
	for item in deposits:
		if p.distance_to(item.node.position)<0.73:
			return false
	return true
