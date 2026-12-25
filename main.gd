extends Node3D

const COURSE = [
["Your first turn","Centers identify each face. Edges have two colors and corners have three.\nR means right, U means top, and F means front. An apostrophe reverses the turn.","R","U'","F","R'","Swipe up along the arrow. The red center stays in place."],
["The white cross","Build a white plus underneath. Find a white edge on top and match its other color to the side center. Turn that side twice. Repeat for each edge. Orbit to inspect the underside.","F F","R R","U F F","F F R R","Bring the white edge halfway down.|Finish the half turn. White faces down and green meets its center."],
["First corners","Find a white corner above its matching slot on the front right, white facing right. Lift the slot, slide the corner in and close it. For other slots, change which side you face.","R U R'","U' R U R'","F F R U R'","L' U' L R U R'","Lift the right side to open the slot.|Swing the white corner toward the opening.|Lower the right side to restore the cross."],
["Middle edges","Choose a top edge without yellow. Match its front color to the center. If the top color belongs on the right, use this insertion. For the left, mirror R with L and reverse every turn.","U R U' R' U' F' U F","U' L' U L U F U' F'","U U R U' R' U' F' U F","R U R' U R U' R' U' F' U F","Move the edge away from its slot.|Lift the right column.|Bring the edge back.|Close the right side.|Move the displaced corner aside.|Open the front slot.|Pair the corner with the edge.|Close the front to finish the middle layer."],
["Yellow cross","Ignore the corners. Hold a yellow line horizontally or an L at the back and left. Run this sequence and check again. From a dot, start on any side. Repeat until all four edges show yellow.","F R U R' U' F'","U F R U R' U' F'","F R U R' U' F' U F R U R' U' F'","U' F R U R' U' F'","Open the front.|Lift the right side.|Shift the top edges.|Return the right side.|Reverse the top shift.|Close the front and check the yellow edges."],
["Match the edges","Turn the top until two side colors match their centers. Hold adjacent matches at the back and right. If opposite, run the sequence once and realign. Check the sides after the final turn.","R U R' U R U U R' U","U R U R' U R U U R' U","U U R U R' U R U U R' U","U' R U R' U R U U R' U","Lift the right side.|Advance the top.|Close the right side.|Advance again.|Lift the next pair.|Start a half turn.|Finish the half turn.|Restore the right side.|Align the side colors."],
["Place the corners","A corner belongs between the three centers of its colors, even when twisted. Hold one correctly placed corner at top front right. If none fit, start anywhere. Cycle the other three once or twice.","U R U' L' U R' U' L","U R U' L' U R' U' L U R U' L' U R' U' L","U B U' F' U B' U' F","U R U' L' U R' U' L @ U @@ U'","Move the reference corner aside.|Lift the right slot.|Return the top.|Lift the left slot.|Shift the top again.|Close the right slot.|Undo the shift.|Close the left slot and check all triples."],
["Twist to finish","Keep the same front. Repeat R' D' R D twice or four times until the top front right corner shows yellow on top. Always finish all four moves. Turn only U to bring in the next corner. The lower layers recover at the end.","@ U @@ U'","@@ U @ U'","@ U U @@ U U","@ U @ U @ U U","Lower the working corner.|Move the bottom aside.|Raise the right column.|Restore the bottom. Finish the full set before moving on."],
["Put it together","Combine the stages. Look for the first unfinished layer, solve it, then check again. These short solves mix familiar patterns. Use hints to see one possible route.","R U R' U R U' R' U' F' U F","F F R U R' U R U' R' U' F' U F","U R U' R' U' F' U F F R U R' U' F'","R U R' U R U' R' U' F' U F F R U R' U' F' R U R' U R U U R' U","Insert the white corner.|Slide it into the slot.|Close the first layer.|Move the edge away from its slot.|Lift the right column.|Bring the edge back.|Close the right side.|Move the corner aside.|Open the front slot.|Pair the corner and edge.|Close the front."]
]
var cube = preload("res://cube.gd").new()
var ui = Control.new()
var data = {"level":0,"boards":[],"count":0}
var level = 0
var stage = 0
var mode = "main"
var board = 0
var route = []
var history = []
var hint = false
var won = false
var save_error = false
var bold = SystemFont.new()
const INK = "f4f7ff"
const MUTED = "b4c1d4"
const TEAL = "84eed8"
const PALE = "20373e"
const SAVE = "user://studio.cfg"
var music = AudioStreamPlayer.new()
var music_fade: Tween

func _ready():
	bold.font_names = ["Segoe UI","Arial"]
	bold.font_weight = 700
	var cfg = ConfigFile.new()
	var profile = SAVE
	# Desktop user:// directories are named after the project.
	if OS.has_feature("pc") and not FileAccess.file_exists(SAVE):
		profile = OS.get_user_data_dir().get_base_dir().path_join("Rubiks Cube Training/studio.cfg")
	if cfg.load(profile)==OK:
		data = cfg.get_value("game","data",data)
	music.stream = preload("res://focus.ogg")
	music.volume_db = -60
	add_child(music)
	update_music()
	var env = Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	var sky = CanvasLayer.new()
	sky.layer = -1
	add_child(sky)
	var glow = ColorRect.new()
	sky.add_child(glow)
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.material = ShaderMaterial.new()
	glow.material.shader = preload("res://atmosphere.gdshader")
	env.background_color = Color("f1f5f7")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.69
	get_viewport().world_3d.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-50,-38,0)
	sun.light_energy = 0.63
	add_child(cube)
	cube.swipe.connect(play)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level = mini(data.level,COURSE.size()-1)
	render()

func update_music():
	if music_fade:
		music_fade.kill()
	music_fade = create_tween()
	if data.get("music",true) and mode!="ended":
		if not music.playing:
			music.play()
		music.stream_paused = false
		music_fade.tween_property(music,"volume_db",-10.0,1.4).set_trans(Tween.TRANS_SINE)
	else:
		music_fade.tween_property(music,"volume_db",-60.0,0.3)
		music_fade.tween_callback(func(): music.stream_paused = true)

func toggle_music():
	data.music = not data.get("music",true)
	update_music()
	save()
	if mode=="home":
		render()

func save():
	var cfg = ConfigFile.new()
	cfg.set_value("game","data",data)
	save_error = cfg.save(SAVE)!=OK

func inverse(m):
	return m.trim_suffix("'") if m.ends_with("'") else m+"'"

func start(l,s):
	mode = "learn"
	level = l
	stage = s
	history = []
	hint = false
	won = false
	cube.build(3)
	route = Array(COURSE[l][2+s].replace("@","R' D' R D R' D' R D ").split(" ",false))
	for i in range(route.size()-1,-1,-1):
		cube.turn(inverse(route[i]),true)
	render()

func play(m):
	if cube.busy or won or mode not in ["learn","zen"]:
		return
	if mode=="learn" and stage==0 and m!=route[history.size()]:
		return
	history.append(m)
	if mode=="zen":
		save()
	await cube.turn(m)
	check()

func check():
	if mode=="learn":
		won = cube.solved() if stage else history.size()==route.size()
		if won and stage==3:
			data.level = maxi(data.level,level+1)
			save()
	render()

func undo():
	if history.size():
		var m = history.pop_back()
		if mode=="zen":
			save()
		await cube.turn(inverse(m))
		check()

func create_board(size):
	data.count+=1
	data.boards.append({"id":data.count,"size":size,"moves":[]})
	save()
	open_board(data.boards.size()-1)

func open_board(i):
	board = i
	mode = "zen"
	won = false
	var b = data.boards[i]
	history = b.moves
	cube.build(b.size)
	for m in history:
		cube.turn(m,true)
	render()

func shuffle_board():
	for i in 24:
		var m = cube.FACES[randi()%6]+(str(randi_range(1,(cube.n-1)>>1)) if cube.n>3 and randf()<0.35 else "")+("'" if randf()<0.5 else "")
		history.append(m)
		cube.turn(m,true)
	save()
	render()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M and mode!="ended":
		toggle_music()
		return
	if cube.busy:
		return
	if e.is_action_pressed("ui_cancel"):
		if mode in ["learn","zen"]:
			menu("home")
		elif mode=="home":
			resume()
		elif mode!="main":
			menu("main")
		return
	if mode in ["learn","zen"]:
		if guide and guide.swiped(e):
			cube.drag = null
			play(guide.move)
			return
		cube.pointer(e)
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode==KEY_Z and not won:
				undo()
				return
			if e.keycode==KEY_SPACE and mode=="learn" and not stage and not won:
				play(suggestion())
				return
			var key = OS.get_keycode_string(e.keycode)
			if key.length()==1 and key in cube.FACES:
				play(key+("'" if e.shift_pressed else ""))

func style(color,r=12):
	var st = StyleBoxFlat.new()
	st.bg_color = Color(color)
	st.set_corner_radius_all(r)
	return st

func put(c,x,y,w,h):
	ui.add_child(c)
	c.position = Vector2(x,y)
	c.size = Vector2(w,h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func box(x,y,w,h,c="ffffff",r=16):
	var p = Panel.new()
	p.add_theme_stylebox_override("panel",style(c,r))
	return put(p,x,y,w,h)

func label(t,x,y,w,h,size=17,c=INK,strong=false,center=false):
	var l = Label.new()
	l.text = str(t)
	l.add_theme_color_override("font_color",Color(c))
	l.add_theme_font_size_override("font_size",size)
	if strong:
		l.add_theme_font_override("font",bold)
	l.size = Vector2(w,h)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return put(l,x,y,w,h)

func btn(t,x,y,w,h,cb,bg="1a2334",fg=INK,size=17):
	var b = Button.new()
	b.text = t
	b.add_theme_font_override("font",bold)
	b.add_theme_font_size_override("font_size",size)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,style(bg if state=="normal" else "32435a"))
		b.add_theme_color_override("font_"+state+"_color",Color(fg))
	b.add_theme_color_override("font_color",Color(fg))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	put(b,x,y,w,h)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.pressed.connect(func():
		if not cube.busy: cb.call())
	return b

var previous = ""

func resume():
	mode = previous
	render()

func command(action):
	resume()
	action.call()

func menu(which):
	cube.drag = null
	var was_ended = mode=="ended"
	if mode in ["learn","zen"]:
		previous = mode
	mode = which
	if was_ended or mode=="ended":
		update_music()
	page = 0
	render()

var guide
var page = 0
func render():
	guide = null
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	cube.visible = mode in ["learn","zen"]
	if mode=="main":
		caption(ProjectSettings.get_setting("application/config/name"),169,88,48,INK,true)
		btn("Lessons",480,312,320,62,menu.bind("levels"),PALE,TEAL,21)
		btn("Zen Mode",480,390,320,62,menu.bind("library"),"1a2334",INK,21)
		btn("Exit",480,468,320,62,exit_game,"ffffff08",MUTED,20)
		return
	if mode=="ended":
		caption("You can close this tab now.",300,65,28,INK,true)
		btn("Main menu",530,404,220,54,menu.bind("main"),PALE,TEAL)
		return
	if not cube.visible:
		btn("Main menu",54,30,144,46,menu.bind("main"))
		if previous:
			btn("Resume",212,30,130,46,resume,PALE,TEAL)
		if mode=="home":
			home_menu()
		else:
			btn("Lessons",901,30,145,46,menu.bind("levels"))
			btn("Zen Mode",1060,30,155,46,menu.bind("library"))
			catalog()
		return

	var home = btn("",34,32,52,52,menu.bind("home"),"ffffff0e")
	home.tooltip_text = "Home  •  Esc"
	home.draw.connect(func():
		home.draw_polyline(PackedVector2Array([Vector2(14,25),Vector2(26,14),Vector2(38,25)]),Color(INK),2.2,true)
		home.draw_polyline(PackedVector2Array([Vector2(17,23),Vector2(17,37),Vector2(23,37),Vector2(23,29),Vector2(29,29),Vector2(29,37),Vector2(35,37),Vector2(35,23)]),Color(INK),2.2,true))
	if mode=="learn":
		lesson()
	if save_error:
		caption("Could not save progress. Check storage.",4,22,15,"ffbb95")

func caption(t,y,h,size=20,color=INK,strong=false):
	return label(t,160,y,960,h,size,color,strong,true)

func exit_game():
	if OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		menu("ended")
	else:
		get_tree().quit()

func home_menu():
	btn("Music %s   (M)"%("on" if data.get("music",true) else "off"),1040,30,184,46,toggle_music,PALE,TEAL)
	caption(ProjectSettings.get_setting("application/config/name"),112,75,39,INK,true)
	btn("Lessons",429,230,205,58,menu.bind("levels"),PALE,TEAL,20)
	btn("Zen Mode",646,230,205,58,menu.bind("library"),PALE,TEAL,20)
	var zen = previous=="zen"
	var status = "%d × %d   •   %d moves"%[cube.n,cube.n,history.size()] if zen else COURSE[level][0]
	caption(status,330,48,22,INK,true)
	btn("Reset view",477 if won else 398,404,154,50,command.bind(cube.home))
	if not won:
		btn("Undo",563,404,154,50,command.bind(undo))
	if zen:
		btn("Shuffle",728,404,154,50,command.bind(shuffle_board))
	else:
		btn("Restart",649 if won else 728,404,154,50,start.bind(level,stage))
	caption("Swipe a row to turn it. Drag outside the cube to look around.",525,38,18,MUTED)
	caption("R right    L left    U top    D bottom    F front    B back",568,38,17,MUTED)
	caption("Shift reverses a turn. Z undoes it. Space plays the next demo move.",609,38,17,MUTED)

func suggestion():
	# Track detours separately so reversing a mistake resumes the demonstration.
	var step = 0
	var detour = []
	for move in history:
		if detour.is_empty() and step<route.size() and move==route[step]:
			step+=1
		elif not detour.is_empty() and move==inverse(detour.back()):
			detour.pop_back()
		else:
			detour.append(move)
	if not detour.is_empty():
		return inverse(detour.back())
	return route[step] if step<route.size() else ""

func describe(m):
	var face = ["right","top","left","bottom","front","back"][cube.FACES.find(m[0])]
	if m.length()>1 and m[1]!="'":
		face = "inner slice next to the "+face
	return "Turn the "+face+" face "+("counterclockwise" if m.ends_with("'") else "clockwise")+"."


func lesson():
	var a = COURSE[level]
	var idx = history.size()
	caption(a[0],23,54,34,INK,true)
	if won:
		caption("Lesson complete" if stage==3 else "Solved",82,42,21,TEAL,true)
		var action_text = "Next puzzle" if stage else "Try it yourself"
		if stage==3:
			action_text = "Next lesson" if level+1<COURSE.size() else "All lessons"
		btn(action_text,535,654,210,52,advance,PALE,TEAL,19)
		return
	var m = suggestion() if not stage or hint else ""
	if m:
		guide = preload("res://direction.gd").new()
		guide.cube = cube
		guide.move = m
		put(guide,0,0,1280,760)
	if not stage:
		caption(a[1],79,78,18,MUTED)
		var notes = a[6].split("|")
		var note = notes[idx] if idx<notes.size() else "Follow the arrow."
		if level==7:
			note = "Bring the next corner into position." if m[0]=="U" else notes[["R'","D'","R","D"].find(m)]
		caption("%s    ·    %s"%[m,describe(m)],607,43,24,TEAL,true)
		caption(note,651,36,18,INK)
		var action = btn("Tap to demonstrate   ·   %d / %d"%[idx+1,route.size()],420,696,440,43,play.bind(m),"00000000",MUTED,16)
		action.tooltip_text = "Show this move"
	else:
		caption("Practice %d of 3    ·    Restore six solid colors."%stage,83,45,19,MUTED)
		if hint:
			caption(m+"    ·    "+describe(m),616,50,22,TEAL,true)
		btn("Hide hint" if hint else "Show hint",553,674,174,48,toggle_hint,"00000000",MUTED)

func toggle_hint():
	hint = not hint
	render()

func advance():
	if stage<3:
		start(level,stage+1)
	elif level+1<COURSE.size():
		start(level+1,0)
	else:
		menu("levels")

func catalog():
	var learn = mode=="levels"
	label("Choose a lesson" if learn else "Zen mode",62,108,750,65,36,INK,true)
	label("Each lesson includes a demonstration and three practice puzzles." if learn else "Create a cube or resume a saved one. Every turn saves automatically.",64,172,950,36,19,MUTED)
	if not learn:
		for i in 6:
			btn("+   %d × %d"%[i+2,i+2],64+194*i,233,178,57,create_board.bind(i+2),TEAL,"0a1920")
		label("My cubes",64,313,300,52,23,INK,true)
		if data.boards.is_empty():
			label("Select a size above to start your first cube.",64,380,700,50,18,MUTED)
		if page:
			btn("Previous",934,316,130,44,change_page.bind(-1))
		if page*6+6<data.boards.size():
			btn("Next",1074,316,130,44,change_page.bind(1))
	for i in (9 if learn else mini(6,data.boards.size()-page*6)):
		var x = 64+i%3*389
		var y = (232 if learn else 383)+floori(i/3.0)*164
		var id = i if learn else data.boards.size()-1-page*6-i
		var unlocked = not learn or i<=data.level
		if unlocked:
			btn("",x,y,371,146,start.bind(i,0) if learn else open_board.bind(id))
		else:
			box(x,y,371,146,"101521")
		var b = {} if learn else data.boards[id]
		label(("LESSON  %02d"%(i+1)) if learn else "CUBE  %02d"%b.id,x+22,y+12,280,32,15,TEAL if unlocked else MUTED,true)
		label(COURSE[i][0] if learn else "%d × %d"%[b.size,b.size],x+22,y+46,332,44,23,INK if unlocked else MUTED,true)
		label(("Completed" if i<data.level else ("Start lesson" if unlocked else "Locked")) if learn else "%d moves"%b.moves.size(),x+22,y+96,260,34,16,MUTED)
		if unlocked:
			label("→",x+313,y+88,43,45,25,TEAL,true)

func change_page(delta):
	page+=delta
	render()
