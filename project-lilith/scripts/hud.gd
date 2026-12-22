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
	var cam: Camera3D = game.get_node("Camera")
	var bridge: bool = game.stage==game.Stage.BRIDGE
	var spot := Vector3(8 if bridge else 25,0,0)
	var pos := cam.unproject_position(spot+Vector3.UP*1.2)
	var edge := pos.x>1190 or pos.x<90
	var x := clampf(pos.x,90,1190)
	var y := clampf(pos.y,154,580)
	var mark := "BRIDGE" if bridge else "BEACON"
	if edge:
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
	label(45,49,"01    /    CROSS THE INLET" if bridge else "02    /    LIGHT THE BEACON",16,MINT)
	var w: int = game.need_wood
	var s: int = game.need_stone
	var task := "Deliver to the gold circle"
	if w>game.wood:
		task = "Chop trees for timber"
	elif s>game.stone:
		task = "Mine the blue rocks"
	label(45,80,task,22)
	label(45,108,"Still needed    %s wood"%w+("" if bridge else "    %s stone"%s),16,GOLD)
	panel(972,22,284,86)
	label(991,52,"PACK",15,MINT)
	label(1050,52,"%d wood    %d stone"%[game.wood,game.stone],17)
	label(991,86,"HP",15,CORAL)
	for i in game.max_health:
		panel(1034+i*18,72,15,15,CORAL if i<game.health else Color("415060"),5)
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
