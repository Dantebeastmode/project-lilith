extends Control

const BuildInfo = preload("res://scripts/systems/BuildInfo.gd")
const INK := Color("13283a")
const PAPER := Color("fff6d9")
const GOLD := Color("ffca57")
const MINT := Color("71e6bc")
const CORAL := Color("ff7662")
const TITLES := ["Double haul","Quick swing","Iron heart"]
const DESCRIPTIONS := ["Twice the resources","Swing 85% faster","+3 health this run"]
const MODES := ["Expedition","Adventure","Endless"]
const SIZES := ["A short run through the valley","A vast world with borders","New lands as you travel"]
const RANDOM := Rect2(385,520,138,48)
const NEW_WORLD := Rect2(654,520,184,48)
const PRIMARY := Rect2(852,520,246,48)
const BACK := Rect2(938,92,160,40)
const CANCEL := Rect2(404,398,206,48)
const REPLACE := Rect2(626,398,250,48)
var seed_field := LineEdit.new()
var choice := 0
var slots := {}
var menu_open := false
var confirming := false
var game
var font := ThemeDB.fallback_font

func _ready():
	add_child(seed_field)
	seed_field.position = Vector2(182,520)
	seed_field.size = Vector2(190,48)
	seed_field.max_length = 9
	seed_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	seed_field.add_theme_font_size_override("font_size",21)
	seed_field.add_theme_color_override("font_color",PAPER)
	seed_field.select_all_on_focus = true
	seed_field.placeholder_text = "1–999999999"
	seed_field.hide()

func _process(_delta):
	sync_menu()
	queue_redraw()

func sync_menu():
	if not game or menu_open == game.selecting:
		return
	menu_open = game.selecting
	confirming = false
	seed_field.visible = menu_open
	if menu_open:
		choice = game.mode
		slots.clear()
		for i in [1,2]:
			if game.has_save(i):
				slots[i] = game.saved_seed(i)
		seed_field.text = str(randi_range(1,999999999))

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
	if game.selecting:
		draw_worlds()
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
	var edge := pos.x>1190 or pos.x<90 or pos.y<200 or pos.y>580
	var x := clampf(pos.x,90,1190)
	var y := clampf(pos.y,200,580)
	var mark := "BRIDGE" if bridge else "BEACON"
	if game.underground():
		mark = "EXIT"
	if edge:
		if pos.y<200 or pos.y>580:
			mark += "  ↑" if pos.y<200 else "  ↓"
		else:
			mark = mark+"  →" if pos.x>1190 else "←  "+mark
	if not game.exploring or game.underground():
		panel(x-61,y-25,122,34,INK,17)
		label(x,y-2,mark,16,GOLD,true)
		if not edge:
			draw_colored_polygon(PackedVector2Array([Vector2(x-8,y+8),Vector2(x+8,y+8),Vector2(x,y+19)]),INK)
	for foe in game.enemies:
		if foe.wind>0 and not game.underground():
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
	var objective := "01    /    CROSS THE RIVER" if bridge else "02    /    LIGHT THE BEACON"
	label(45,49,"BEACON RESTORED" if game.exploring else objective,16,MINT)
	var w: int = game.need_wood
	var s: int = game.need_stone
	var task := "Deliver to the gold circle"
	if w>game.wood:
		task = "Chop trees for timber"
	elif s>game.stone:
		task = "Mine the blue rocks"
	label(45,80,"Explore the world" if game.exploring else task,22)
	label(45,108,"TAB    View nearby terrain" if game.exploring else "Still needed    %s wood"%w+("" if bridge else "    %s stone"%s),16,GOLD)
	panel(24,134,348,36)
	var door_offset: Vector3 = game.entrance() - game.player.position
	var heading := "N" if door_offset.z < 0 else "S"
	if absf(door_offset.x) > absf(door_offset.z):
		heading = "E" if door_offset.x > 0 else "W"
	var door_name := "Exit" if game.underground() else "Cave"
	label(44,158,"TAB   Map     •     Relics %d/4     •     %s %s"%[game.collected.size(),door_name,heading],15,MINT)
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
		panel(20,642,302,62,Color("13283aed"))
		label(38,667,"%s   •   Seed %d"%[MODES[game.mode],game.run_seed],16)
		label(38,691,"ESC   Worlds" if game.saved else "ESC   Worlds    •    Save failed",15,MINT if game.saved else CORAL)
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
	label(640,260,MODES[game.mode].to_upper() + (" COMPLETE" if win else "    /    DEFEATED"),17,MINT if win else CORAL,true)
	label(640,314,"Beacon restored" if win else "Back to camp",34,PAPER,true)
	label(640,356,"Camp bonus   +%d starting health   /   max +3"%game.bonus,18,PAPER,true)
	if not game.saved:
		label(640,385,"Save unavailable • session only",16,CORAL,true)
	var action := "Start another expedition" if game.mode == 0 else ("Keep exploring" if win else "Respawn in this world")
	label(640,425,"R    "+action,21,GOLD,true)
	label(640,460,"ESC    Worlds",16,MINT,true)
	label(640,681,"%s  •  build %s"%[BuildInfo.VERSION,BuildInfo.BUILD_ID],15,PAPER,true)

func _gui_input(event):
	if game.selecting:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and game.stage==game.Stage.DRAFT:
		for i in 3:
			if Rect2(247+i*268,318,250,151).has_point(event.position):
				game.choose(i+1)


func draw_map():
	var cave: bool = game.underground()
	var player: Vector3 = game.player.position
	var local: bool = game.mode != 0 and not cave
	var center := Vector2(0,-100) if cave else Vector2(11,0)
	if local:
		center = Vector2(player.x,player.z)
	var zoom := 16 if cave else (12 if local else 9)
	var origin := Vector2(640,360)-center*zoom
	var bounds := Rect2(235,129,810,462)
	var captions := bounds.grow_individual(-36,-30,-36,-4)
	draw_rect(Rect2(0,0,1280,720),Color("07182999"))
	panel(215,74,850,576,INK)
	var title := "Nearby terrain     •     X %d   Z %d"%[player.x,player.z] if local else "River valley"
	label(640,112,"Crystal cave" if cave else title,24,PAPER,true)
	var cells: Array = game.world.land.keys()
	if not cave:
		cells.clear()
		var mid := Vector2i((center/2).round())
		for dx in range(-21,22):
			for dy in range(-13,14):
				var cell := mid+Vector2i(dx,dy)
				if absi(cell.x)<4 and cell.y>=-11 and cell.y<=-8:
					continue
				if game.world.terrain.terrain(cell)!="water":
					cells.append(cell)
	for c: Vector2i in cells:
		var tile := Rect2(origin+(Vector2(c)*2-Vector2.ONE)*zoom,Vector2.ONE*zoom*2)
		if bounds.intersects(tile):
			draw_rect(bounds.intersection(tile),Color("766794") if cave else Color("48825f"))
	for item in game.world.deposits:
		var loc: Vector3 = item.node.position
		var marker := origin+Vector2(loc.x,loc.z)*zoom
		if bounds.has_point(marker):
			draw_circle(marker,3,Color("234f40") if item.kind=="wood" else Color("83bdda"))
	if not cave:
		var left := origin+Vector2(8,0)*zoom
		var right := origin+Vector2(14,0)*zoom
		if game.world.crossing and bounds.has_point(left) and bounds.has_point(right):
			draw_line(left,right,GOLD,10)
		for x in [8,25]:
			var site := origin+Vector2(x,0)*zoom
			if captions.has_point(site):
				label(site.x,site.y-14,"Bridge" if x==8 else "Beacon",16,PAPER,true)
	var door: Vector3 = game.entrance()
	var pin := origin+Vector2(door.x,door.z)*zoom
	if captions.has_point(pin):
		label(pin.x,pin.y-10,"Exit" if cave else "Cave",18,PAPER,true)
	for p: Vector3 in game.world.frontier.relics:
		var point := origin+Vector2(p.x,p.z)*zoom
		if bounds.has_point(point):
			draw_circle(point,7,GOLD)
	var dot := origin+Vector2(player.x,player.z)*zoom
	draw_circle(dot,9,INK)
	draw_circle(dot,6,MINT)
	label(640,620,"Mint = you     •     Gold = relic (+1 max HP and heal)     •     E at cave door",17,PAPER,true)

func card_rect(i: int) -> Rect2:
	return Rect2(182+i*310,208,296,246)

func button(box: Rect2, text: String, color: Color, active := true):
	var hovered := active and box.has_point(get_local_mouse_position())
	var tint := color.lightened(0.12) if hovered else color
	panel(box.position.x,box.position.y,box.size.x,box.size.y,tint if active else Color("253d4e"),10)
	var ink := INK if color in [MINT,CORAL] else PAPER
	label(box.get_center().x,box.get_center().y+6,text,17,ink if active else Color("93a3ad"),true)

func landscape(at: Vector2, i: int):
	var sky: Color = [Color("23596a"),Color("43496c"),Color("333864")][i]
	var accent: Color = [MINT,GOLD,Color("c8aaff")][i]
	draw_set_transform(at)
	panel(0,0,270,98,sky,10)
	draw_circle(Vector2(204-i*19,31),18,accent)
	for n in 3:
		var ridge := PackedVector2Array([Vector2(0,88)])
		for j in 10:
			var h := sin(j*4.1+i*3.6+n*1.6)*15 + 42 + n*15
			ridge.append(Vector2(j*30,h))
		ridge.append(Vector2(270,88))
		draw_colored_polygon(ridge,sky.lerp(INK,0.38+n*0.28))
	panel(0,82,270,16,sky.lerp(INK,0.94),6)
	for j in 5:
		var x := 25+j*16
		var h := 21+13*sin(j*2.5+i)
		draw_colored_polygon(PackedVector2Array([Vector2(x-10,87),Vector2(x,78-h),Vector2(x+10,87)]),INK)
	draw_set_transform(Vector2.ZERO)

func draw_worlds():
	draw_rect(Rect2(0,0,1280,720),Color("091b2a"))
	panel(142,62,996,596,INK,24)
	label(182,115,"PROJECT LILITH",17,MINT)
	label(182,170,"Choose your world",38)
	if game.has_world:
		button(BACK,"ESC   Back",Color("254358"))
	for i in 3:
		var box := card_rect(i)
		var p := box.position
		var focused := choice == i
		var hovered := box.has_point(get_local_mouse_position())
		panel(p.x,p.y,box.size.x,box.size.y,MINT if focused else Color("3e6375") if hovered else Color("264355"))
		panel(p.x+2,p.y+2,292,242,Color("1b3f4a") if focused else Color("1a3245"),12)
		landscape(p+Vector2(13,13),i)
		panel(p.x+18,p.y+128,28,28,MINT if focused else Color("345366"),7)
		label(p.x+32,p.y+148,str(i+1),16,INK if focused else PAPER,true)
		label(p.x+59,p.y+150,MODES[i],23)
		label(p.x+18,p.y+185,SIZES[i],16,Color("c0d2dd"))
		var info := "Fresh start every run" if i==0 else "Persistent world"
		if slots.has(i):
			info = "Saved   •   Seed %d" % slots[i]
		label(p.x+18,p.y+222,info,16,GOLD if slots.has(i) else MINT)
	label(182,502,"NEW WORLD SEED",15,MINT)
	button(RANDOM,"Random",Color("305166"))
	if slots.has(choice):
		button(NEW_WORLD,"New world",Color("305166"),valid_seed())
		button(PRIMARY,"Continue",MINT)
	else:
		button(PRIMARY,"Start expedition" if choice==0 else "Create world",MINT,valid_seed())
	var hint := "1–3   Select     •     F   Seed     •     G   Random     •     Enter   Play"
	if slots.has(choice):
		hint += "     •     N   New world"
	if not valid_seed():
		hint = "Enter a seed between 1 and 999999999."
	if not game.saved:
		hint = "Save failed. Your latest progress may be lost if you switch worlds."
	label(182,619,hint,16,CORAL if not game.saved else PAPER)
	label(1060,619,"Build "+BuildInfo.BUILD_ID,15,MINT,true)
	if confirming:
		draw_rect(Rect2(0,0,1280,720),Color("071829ea"))
		panel(332,220,616,280,INK,20)
		label(640,280,"Replace your %s world?"%MODES[choice],26,PAPER,true)
		label(640,324,"This will erase progress on seed %d."%slots[choice],18,CORAL,true)
		label(640,356,"New seed   %s"%seed_field.text,17,PAPER,true)
		button(CANCEL,"Esc   Cancel",Color("305166"))
		button(REPLACE,"Replace world",CORAL)

func valid_seed() -> bool:
	return seed_field.text.is_valid_int() and seed_field.text.to_int() >= 1 and seed_field.text.to_int() <= 999999999

func launch(resume: bool, approve := false):
	if not resume and not valid_seed():
		return
	if not resume and slots.has(choice) and not approve:
		confirming = true
		seed_field.hide()
		return
	var value: int = slots[choice] if resume else seed_field.text.to_int()
	game.open_world(choice,value,resume)
	sync_menu()

func _input(event):
	if not game or not game.selecting:
		return
	sync_menu()
	var click: bool = event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed
	var key := KEY_NONE
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode
	if not click and key==KEY_NONE:
		return
	var pos := get_local_mouse_position()
	if confirming:
		get_viewport().set_input_as_handled()
		if key==KEY_ESCAPE or (click and CANCEL.has_point(pos)):
			confirming = false
			seed_field.show()
		elif key in [KEY_ENTER,KEY_KP_ENTER] or (click and REPLACE.has_point(pos)):
			launch(false,true)
		return
	if click and seed_field.get_rect().has_point(pos):
		return
	if seed_field.has_focus():
		if not click and key not in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]:
			return
		seed_field.release_focus()
		if not click:
			get_viewport().set_input_as_handled()
			return
	get_viewport().set_input_as_handled()
	if click:
		for i in 3:
			if card_rect(i).has_point(pos):
				choice = i
	elif key in [KEY_1,KEY_2,KEY_3]:
		choice = key-KEY_1
	if key==KEY_F:
		seed_field.grab_focus()
	elif key==KEY_G or (click and RANDOM.has_point(pos)):
		seed_field.text = str(randi_range(1,999999999))
	elif key in [KEY_ENTER,KEY_KP_ENTER] or (click and PRIMARY.has_point(pos)):
		launch(slots.has(choice))
	elif key==KEY_N or (click and NEW_WORLD.has_point(pos) and slots.has(choice)):
		launch(false)
	elif game.has_world and (key==KEY_ESCAPE or (click and BACK.has_point(pos))):
		game.selecting = false
		sync_menu()
