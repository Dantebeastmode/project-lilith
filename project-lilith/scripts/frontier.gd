extends RefCounted
## Shared tile coordinates keep shores, cave walls and collision in sync.
const MOUTH := Vector3(0,0,-14)
const EXIT := Vector3(0,0,-94)
const HEART := Vector3(-12,0,-106)
const SHRINES := [HEART,Vector3(-18,0,12),Vector3(38,0,-12),Vector3(34,0,14)]
var relics := {}
var rng := RandomNumberGenerator.new()

func generate(world, run_seed: int):
	rng.seed = run_seed
	for x in range(-14,26):
		for z in range(-12,13):
			if x in [5,6]:
				continue
			var radius := pow(absf((x-5.5)/20.0),4)+pow(absf(z/12.5),4)
			if radius+0.09*sin(x*1.2+z*0.7)>1:
				continue
			if abs(x)<4 and z<=-8:
				continue
			world.land[Vector2i(x,z)] = true
	var a = world.art
	var extras := []
	for cell: Vector2i in world.land:
		var p := Vector3(cell.x*2,0,cell.y*2)
		var grass := Color("83be66").lerp(Color("4b9964"),clampf(-p.z/17,0,1))
		if p.x>11:
			grass = Color("95ba57").lerp(Color("dbaf57"),clampf(p.z/16,0,1))
		a.box(p-Vector3.UP*0.14,Vector3(2,0.28,2),grass.lightened(rng.randf_range(0,0.055)))
		for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if not world.land.has(cell+dir):
				a.box(p-Vector3.UP*0.44,Vector3(2,0.52,2),Color("a46442"))
				a.box(p-Vector3.UP*0.76,Vector3(2.38,0.26,2.38),Color("f6da94"))
				break
		var trail := cell.y==0 or (cell.x==0 and cell.y<0)
		if trail:
			for j in 5:
				var at := p+Vector3(rng.randf_range(-0.83,0.83),0,rng.randf_range(-0.46,0.46))
				a.gem(at,Vector3(0.62,0.045,0.39),Color("debf81"))
		else:
			world.meadow_detail(p)
		if p.distance_to(Vector3(8,0,0))<3 or trail or (absf(p.z)<=5 and minf(absf(p.x),absf(p.x-22))<8):
			continue
		if p.distance_to(MOUTH)<4 or p in SHRINES:
			continue
		var density := 0.20+0.14*sin(p.x*0.55)*cos(p.z*0.47)
		if rng.randf()<density:
			extras.append(p)
	a.finish(world)
	for p in extras:
		if rng.randf()<0.22:
			world.rock(p)
		else:
			world.tree(p)
	cavern(world)
	for point in SHRINES:
		shrine(world,point)

func cavern(world):
	var a = world.art
	# Rocky ridge above the northern trail, with a timber-framed opening.
	for i in range(-4,5):
		var h := 4.2+cos(i*1.7)
		a.gem(Vector3(i*1.72,0,-19),Vector3(5,h*2,8),Color("637184"))
		a.gem(Vector3(i*1.72,h*0.65,-19),Vector3(3.8,h,5.6),Color("518369"))
	a.gem(MOUTH+Vector3(0,0,-0.95),Vector3(3.75,5.4,1.6),Color("16132a"))
	for portal in [MOUTH,EXIT]:
		for s in [-1,1]:
			a.box(portal+Vector3(s*1.46,1.14,-0.4),Vector3(0.4,2.55,0.42),Color("80472c"))
			a.gem(portal+Vector3(s*1.46,1.48,-0.1),Vector3(0.33,0.54,0.33),Color("ffcc50"))
		if portal == EXIT:
			continue
		a.box(portal+Vector3(0,2.44,-0.4),Vector3(3.75,0.42,0.49),Color("b57947"))
	a.finish(world)
	a.box(Vector3(0,-0.64,-102),Vector3(72,0.5,54),Color("111328"))
	var floor_cells := {}
	for x in range(-9,8):
		for z in range(-7,4):
			var c := Vector2i(x,z)
			if c.length()>3.6 and c.distance_to(Vector2i(-6,-3))>3.15 and c.distance_to(Vector2i(5,-4))>2.9 and not (abs(x)<=5 and z in [-2,-1]):
				continue
			floor_cells[c+Vector2i(0,-50)] = true
	for c: Vector2i in floor_cells:
		world.land[c] = true
		var p := Vector3(c.x*2,0,c.y*2)
		a.box(p-Vector3.UP*0.2,Vector3(2,0.4,2),Color("454264").lightened(rng.randf_range(0,0.09)))
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if floor_cells.has(c+d):
				continue
			var at := p+Vector3(d.x,0,d.y)*1.42
			var height := rng.randf_range(1.5,3.7) if d.y<0 else 0.85
			a.pole(at,2.22,height*2,Color("343254"),0.71)
			if rng.randf()<0.48:
				for i in 3:
					a.pole(at+Vector3(i*0.31-0.3,height,0),0.46,1.7-i*0.32,Color("4ed1ee"),0.05,Vector3(0,0,0.35-i*0.35))
	a.finish(world)
	for at in [Vector3(2,0,-100),Vector3(-4,0,-100),Vector3(-10,0,-108),Vector3(10,0,-108),Vector3(12,0,-106),Vector3(8,0,-110)]:
		world.rock(at)
	light(world,Vector3(0,3,-99),Color("6bdfff"))
	light(world,Vector3(10,3,-106),Color("ac75ff"))

func light(world, p: Vector3, tint: Color):
	var glow := OmniLight3D.new()
	world.add_child(glow)
	glow.position = p
	glow.light_color = tint
	glow.light_energy = 5
	glow.omni_range = 8

func shrine(world, p: Vector3):
	var a = world.art
	a.pole(Vector3.UP*0.2,1.6,0.4,Color("585875"))
	a.pole(Vector3.UP*0.45,1.1,0.18,Color("ffd863"))
	a.finish(world,p)
	a.gem(Vector3.ZERO,Vector3(0.72,1.31,0.72),Color("ffb23c"))
	var shard = a.finish(world,p+Vector3.UP*1.5)
	shard.create_tween().set_loops().tween_property(shard,"rotation:y",TAU,3).from(0.0)
	relics[p] = shard
	light(world,p+Vector3.UP*2,Color("ffb854"))
