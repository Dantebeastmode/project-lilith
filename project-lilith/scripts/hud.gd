extends Control

const BuildInfo = preload("res://scripts/systems/BuildInfo.gd")
const INK := Color("13283a")
const PAPER := Color("fff6d9")
const GOLD := Color("ffca57")
const MINT := Color("71e6bc")
const CORAL := Color("ff7662")
const TITLES := ["Double haul","Quick swing","Iron heart"]
const DESCRIPTIONS := ["Twice the resources","Swing 85% faster","+3 health this run"]
var game
var font := ThemeDB.fallback_font

func _process(_delta):
	queue_redraw()

func panel(x,y,w,h,color := INK, radius := 14):
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,Rect2(x,y,w,h))

func label(x,y,value,pt := 18,color := PAPER,center := false):
	var left: float = x
	if center:
		left -= font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x/2
	draw_string(font,Vector2(left,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,color)

func _draw():
	if not game:
		return
	if game.stage in [game.Stage.WIN,game.Stage.LOST]:
		draw_end()
		return
	if Input.is_key_pressed(KEY_TAB) and game.stage!=game.Stage.DRAFT:
		draw_map()
		return
	var cam: Camera3D = game.get_node("Camera")
	var bridge: bool = game.stage==game.Stage.BRIDGE
	var spot := Vector3(8 if bridge else 25,0,0)
	if game.underground():
		spot = game.entrance()
	var pos := cam.unproject_position(spot+Vector3.UP*1.2)
	var edge := pos.x>1190 or pos.x<90 or pos.y<154 or pos.y>580
	var x := clampf(pos.x,90,1190)
	var y := clampf(pos.y,154,580)
	var mark := "BRIDGE" if bridge else "BEACON"
	if game.underground():
		mark = "EXIT"
	if edge:
		if pos.y<154 or pos.y>580:
			mark += "  ↑" if pos.y<154 else "  ↓"
		else:
			mark = mark+"  →" if pos.x>1190 else "←  "+mark
	panel(x-61,y-25,122,34,INK,17)
	label(x,y-2,mark,16,GOLD,true)
	if not edge:
		draw_colored_polygon(PackedVector2Array([Vector2(x-8,y+8),Vector2(x+8,y+8),Vector2(x,y+19)]),INK)
	for foe in game.enemies:
		if foe.wind>0:
			var p := cam.unproject_position(foe.node.position)
			var ring := PackedVector2Array()
			for i in 41:
				var a := i*TAU/40
				ring.append(p+Vector2(cos(a)*96,sin(a)*70))
			draw_polyline(ring,CORAL,5,true)
			label(p.x,p.y-68,"!",30,CORAL,true)
	if not game.target.is_empty():
		var hit: Vector2 = cam.unproject_position(game.target.node.position+Vector3.UP*1.7)
		panel(hit.x-30,hit.y,60,9,INK,4)
		panel(hit.x-28,hit.y+2,56.0*game.target.hp/game.target.max_hp,5,GOLD,2)
	panel(24,22,348,103)
	label(45,49,"01    /    CROSS THE RIVER" if bridge else "02    /    LIGHT THE BEACON",16,MINT)
	var w: int = game.need_wood
	var s: int = game.need_stone
	var task := "Deliver to the gold circle"
	if w>game.wood:
		task = "Chop trees for timber"
	elif s>game.stone:
		task = "Mine the blue rocks"
	label(45,80,task,22)
	label(45,108,"Still needed    %s wood"%w+("" if bridge else "    %s stone"%s),16,GOLD)
	panel(24,134,348,36)
	label(44,158,"TAB   Map     •     Relics %d/4     •     %s"%[4-game.world.frontier.relics.size(),"Cavern" if game.underground() else "Cave north"],15,MINT)
	if game.player.position.distance_to(game.entrance())<2.1:
		panel(512,586,256,40)
		label(640,613,"E   Return to forest" if game.underground() else "E   Enter crystal cave",19,GOLD,true)
	panel(972,22,284,86)
	label(991,52,"PACK",15,MINT)
	label(1050,52,"%d wood    %d stone"%[game.wood,game.stone],17)
	label(991,86,"HP",15,CORAL)
	for i in game.max_health:
		panel(1034+i*14,72,12,15,CORAL if i<game.health else Color("415060"),5)
	if game.perk:
		panel(1076,115,180,34)
		label(1166,138,TITLES[game.perk-1],16,GOLD,true)
	if game.stage != game.Stage.DRAFT:
		var can_dash: bool = game.dash_time <= 0
		var status := "ready" if can_dash else "%.1fs" % (ceilf(game.dash_time * 10) / 10)
		panel(340,652,600,42)
		label(360,679,"WASD   Move",16)
		panel(481,658,186,30,MINT if can_dash else Color("254358"),9)
		label(574,679,"SPACE   Dash " + status,16,INK if can_dash else GOLD,true)
		label(686,679,"Stand near targets to swing",16)
	panel(1092,672,168,28,Color("13283adc"),10)
	label(1176,692,"%s  •  build %s"%[BuildInfo.VERSION,BuildInfo.BUILD_ID],14,PAPER,true)
	if game.stage==game.Stage.DRAFT:
		draw_rect(Rect2(0,0,1280,720),Color("07182999"))
		panel(205,192,870,323)
		label(640,239,"BRIDGE COMPLETE",18,MINT,true)
		label(640,285,"Choose a perk for this run",30,PAPER,true)
		for i in 3:
			var cx := 372+i*268
			panel(cx-125,318,250,151,Color("254358"))
			panel(cx-17,332,34,34,GOLD,9)
			label(cx,356,str(i+1),20,INK,true)
			label(cx,402,TITLES[i],22,PAPER,true)
			label(cx,437,DESCRIPTIONS[i],17,MINT,true)

func draw_end():
	var win: bool = game.stage==game.Stage.WIN
	draw_set_transform(Vector2(330,0))
	panel(360,210,560,274)
	label(640,260,"EXPEDITION COMPLETE" if win else "EXPEDITION LOST",17,MINT if win else CORAL,true)
	label(640,314,"Beacon restored" if win else "Back to camp",34,PAPER,true)
	label(640,356,"Camp bonus   +%d starting health   /   max +3"%game.bonus,18,PAPER,true)
	if not game.saved:
		label(640,385,"Save unavailable • session only",16,CORAL,true)
	label(640,438,"R    Start another expedition",21,GOLD,true)
	label(640,681,"%s  •  build %s"%[BuildInfo.VERSION,BuildInfo.BUILD_ID],15,PAPER,true)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and game.stage==game.Stage.DRAFT:
		for i in 3:
			if Rect2(247+i*268,318,250,151).has_point(event.position):
				game.choose(i+1)

func draw_map():
	var cave: bool = game.underground()
	var center := Vector2(0,-100) if cave else Vector2(11,0)
	var zoom := 16 if cave else 9
	var origin := Vector2(640,360)-center*zoom
	draw_rect(Rect2(0,0,1280,720),Color("07182999"))
	panel(215,74,850,576,INK)
	label(640,112,"Crystal cave" if cave else "River valley",24,PAPER,true)
	for c: Vector2i in game.world.land:
		if (c.y < -30)==cave:
			draw_rect(Rect2(origin+(Vector2(c)*2-Vector2.ONE)*zoom,Vector2.ONE*zoom*2),Color("766794") if cave else Color("48825f"))
	for item in game.world.deposits:
		var loc: Vector3 = item.node.position
		if (loc.z < -60)==cave:
			draw_circle(origin+Vector2(loc.x,loc.z)*zoom,3,Color("234f40") if item.kind=="wood" else Color("83bdda"))
	if not cave:
		if game.world.crossing:
			draw_line(origin+Vector2(8,0)*zoom,origin+Vector2(14,0)*zoom,GOLD,10)
		for x in [8,25]:
			label(origin.x+x*zoom,origin.y-14,"Bridge" if x==8 else "Beacon",16,PAPER,true)
	var door: Vector3 = game.entrance()
	var pin := origin+Vector2(door.x,door.z)*zoom
	label(pin.x,pin.y-10,"Exit" if cave else "Cave",18,PAPER,true)
	for p: Vector3 in game.world.frontier.relics:
		if (p.z < -60)==cave:
			draw_circle(origin+Vector2(p.x,p.z)*zoom,7,GOLD)
	var player: Vector3 = game.player.position
	var dot := origin+Vector2(player.x,player.z)*zoom
	draw_circle(dot,9,INK)
	draw_circle(dot,6,MINT)
	label(640,614,"Mint = you     •     Gold = relic (+1 max HP and heal)     •     E at cave door",17,PAPER,true)
