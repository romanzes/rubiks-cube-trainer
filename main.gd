extends Node3D

# Title, concept, demo, three practice routes, and one explanation per demo move.
const COURSE = [
	["Your first turn", "The center sticker names each face. Edges have two colors and corners have three.\nImagine looking straight at the named center to tell which way is clockwise.", "R", "R", "U", "F", "Swipe along the arrow. Watch the stickers move around the red center."],
	["Turn it back", "The arrow now goes the other way. Look straight at the named center and turn against the hands of a clock.", "R'", "R'", "U'", "F'", "Turn it the other way."],
	["Two colors in a row", "Turn one color, then pause. Find the next center before making the second turn. The first turn alone will not solve the cube.", "R U", "R U", "U F", "F R'", "Find the next center before turning.|Follow the arrow."],
	["Find a white edge", "The rings mark one edge. It has two stickers. Turn green once to bring its white sticker beside the white center.", "F", "F", "R", "F'", "Check that both stickers match their centers."],
	["Half turns", "Watch the marked edge. Two turns of the same color in the same direction take it to the opposite face. This is a half turn.", "F F", "F F", "R R", "L L", "Swipe along the arrow to move the white and green edge halfway to its home.|Turn green again. The white sticker now sits beside the white center."],
	["The white cross", "Build a plus around the white center. Find the white and green edge beside the yellow center.\nIts green sticker already matches the green center. Two turns will put white beside white.", "F F", "U F F", "U' R R", "F F R R", "Swipe along the arrow to move the white and green edge halfway to its home.|Turn green again. The white sticker now sits beside the white center."],
	["Spot the corner", "Look for three rings on one piece. The white, red and green stickers form a corner. One red turn puts all three in place.", "R'", "R'", "R", "R R", "Watch the three rings move together."],
	["Bring the corner home", "The first move is already done. Turn yellow to line up the marked corner, then turn red back to tuck it into the white face.", "U R'", "U R'", "U' R'", "U U R'", "Move the corner back between yellow, green and red. The white sticker will be on the green face.|Return the marked corner to the white face and restore the white cross."],
	["Your first corner", "The rings mark one corner. Its three stickers always travel together.\nMatch them to the white, green and red centers.", "R U R'", "U R'", "R U R'", "U' R U R'", "Follow the arrow to move the marked corner between yellow, red and blue.|Move the corner back between yellow, green and red. The white sticker will be on the green face.|Return the marked corner to the white face and restore the white cross."],
	["Pair two pieces", "Start near the end of the insertion. Turn yellow to join the edge and corner. Turn green to put the pair in place.", "U F", "U F", "U' F", "U U F", "Pair the corner with the edge.|Turn green back to finish the middle layer."],
	["Make room for a pair", "Add two moves before the pair you know. Move the corner away, open its slot, then use the two turns you just learned.", "U' F' U F", "U F", "F' U F", "U' F' U F", "Move the corner aside.|Open the slot by turning green.|Pair the corner with the edge.|Turn green back to finish the middle layer."],
	["Middle edges", "Find the green and red edge beside the yellow center. Its green sticker matches the green center.\nThe edge belongs between green and red. Save the white corner as you move the edge into place.", "U R U' R' U' F' U F", "R' U' F' U F", "U' R' U' F' U F", "U R U' R' U' F' U F", "Move the edge away from its slot.|Turn red to free the white corner.|Bring the edge back.|Turn red back to protect the white cross.|Move the corner aside.|Open the slot by turning green.|Pair the corner with the edge.|Turn green back to finish the middle layer."],
	["Restore the cross", "Focus on the yellow edges. Finish with two reverse turns and watch the yellow stickers meet the center.", "U' F'", "U' F'", "U F'", "U U F'", "Reverse the yellow turn.|Turn green back and check the yellow edges."],
	["Three turns back", "Try the last three turns of the cross. Reverse red first, then finish with the yellow and green turns you know.", "R' U' F'", "F'", "U' F'", "R' U' F'", "Reverse the red turn.|Reverse the yellow turn.|Turn green back and check the yellow edges."],
	["Yellow cross", "Make a cross around the yellow center. Ignore the corners for now.\nYou’ll see short move names too. F means green, R red and U yellow in the starting view. An apostrophe reverses a turn.", "F R U R' U' F'", "U R' U' F'", "R U R' U' F'", "F R U R' U' F'", "Follow the arrow to start the pattern.|Turn red to free the edges.|Shift the yellow layer.|Reverse the red turn.|Reverse the yellow turn.|Turn green back and check the yellow edges."],
	["Line up the colors", "A yellow cross can still be out of line. Turn yellow until each edge matches the center on its other face.", "U", "U", "U'", "U U", "Check each edge against its center."],
	["A double yellow turn", "Practice the finish. Count two yellow turns as one half turn, reverse red, then check the alignment with one last yellow turn.", "U U R' U", "R' U", "U R' U", "U U R' U", "Start a half turn.|Finish the half turn.|Restore the red face.|Check each edge against its center."],
	["Match the edges", "Match the edges of the yellow cross to the centers around it.\nBlue and red already match. This pattern swaps the green and orange edges.", "R U R' U R U U R' U", "R U U R' U", "R' U R U U R' U", "R U R' U R U U R' U", "Start with a red turn.|Move the yellow layer one step.|Reverse the red turn.|Turn yellow again.|Move the next pair.|Start a half turn.|Finish the half turn.|Restore the red face.|Check each edge against its center."],
	["Meet orange", "Orange is opposite red. Drag outside the cube to see it. Follow the arrow to close the gap without losing the yellow cross.", "U' L", "L", "U' L", "U U L", "Undo the shift.|Close the orange slot and check the corners."],
	["Close both gaps", "Finish the corner cycle in two pairs. Turn yellow and red, then yellow and orange. Watch how the edges return.", "U R' U' L", "U' L", "R' U' L", "U R' U' L", "Shift the yellow layer again.|Close the red slot.|Undo the shift.|Close the orange slot and check the corners."],
	["Place the corners", "A corner belongs between its three matching centers, even if twisted. Keep the yellow, green and red corner in place while cycling the other three. L means orange in our starting view.", "U R U' L' U R' U' L", "L' U R' U' L", "U' L' U R' U' L", "U R U' L' U R' U' L", "Move the reference corner aside.|Open the red slot.|Reverse the yellow turn.|Open the orange slot.|Shift the yellow layer again.|Close the red slot.|Undo the shift.|Close the orange slot and check the corners."],
	["Meet white", "White is opposite yellow. Practice the last two moves of a twist. Turn red and then white, even if the corner already looks right.", "R D", "D", "R D", "R' D", "Reverse the red turn.|Restore the white layer. Complete the set even if other pieces look scrambled."],
	["Four moves at a time", "Turn red and white in reverse, then turn red and white clockwise. Always finish all four moves before starting another set.", "R' D' R D", "D' R D", "R' D' R D", "@", "Move the corner onto the white face.|Turn white to move the corner aside.|Reverse the red turn.|Restore the white layer. Complete the set even if other pieces look scrambled."],
	["Twist to finish", "Work where yellow, green and red meet. Repeat the four moves until yellow faces the same way as its center. D means white. Finish each set before turning yellow to bring in another corner.", "@ U @@ U'", "@", "@@", "@ U @@ U'", "Move the corner onto the white face.|Turn white to move the corner aside.|Reverse the red turn.|Restore the white layer. Complete the set even if other pieces look scrambled."],
	["Cross plus corner", "Combine two familiar skills. First use a green half turn to restore the cross. Then fit the marked white corner.", "F F R U R'", "R U R'", "F R U R'", "F F R U R'", "Swipe along the arrow to move the white and green edge halfway to its home.|Turn green again. The white sticker now sits beside the white center.|Follow the arrow to move the marked corner between yellow, red and blue.|Move the corner back between yellow, green and red. The white sticker will be on the green face.|Return the marked corner to the white face and restore the white cross."],
	["Corner plus edge", "Insert the white corner in three turns. Pause to find the green and red edge. Finish with the middle layer sequence.", "R U R' U R U' R' U' F' U F", "U R U' R' U' F' U F", "R' U R U' R' U' F' U F", "R U R' U R U' R' U' F' U F", "Free the white corner.|Move the corner into position.|Restore the white layer.|Move the edge away from its slot.|Turn red to free the corner.|Bring the edge back.|Reverse the red turn.|Move the corner aside.|Open the green slot.|Pair the corner and edge.|Restore the green face."],
	["Put it together", "Combine the stages. Look for the first unfinished layer, solve it, then check again. These short solves mix familiar patterns. Use hints to see one possible route.", "F F R U R' U R U' R' U' F' U F", "R U R' U R U' R' U' F' U F", "F F R U R' U R U' R' U' F' U F", "F F R U R' U R U' R' U' F' U F F R U R' U' F'", "Swipe along the arrow to move the white and green edge halfway to its home.|Turn green again. The white sticker now sits beside the white center.|Free the white corner.|Move the corner into position.|Restore the white layer.|Move the edge away from its slot.|Turn red to free the corner.|Bring the edge back.|Reverse the red turn.|Move the corner aside.|Open the green slot.|Pair the corner and edge.|Restore the green face."]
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
const LANGUAGES = ["en","de","ru","ja"]
const LANGUAGE_NAMES = ["English","Deutsch","Русский","日本語"]
const TEXT = preload("res://translations.gd").TEXT
var bold = SystemFont.new()

func localize(source: String) -> String:
	var index = LANGUAGES.find(data.get("language","en"))
	if index<=0 or not TEXT.has(source):
		return source
	return TEXT[source][index-1]

func choose_language(code):
	data.language = code
	save()
	menu("main")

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
	var japanese = preload("res://Japanese.ttf")
	bold.fallbacks = [japanese]
	var regular = FontVariation.new()
	regular.base_font = ThemeDB.fallback_font
	regular.fallbacks = [japanese]
	ui.theme = Theme.new()
	ui.theme.default_font = regular
	var cfg = ConfigFile.new()
	var profile = SAVE
	# Desktop user:// directories are named after the project.
	if OS.has_feature("pc") and not FileAccess.file_exists(SAVE):
		profile = OS.get_user_data_dir().get_base_dir().path_join("Rubiks Cube Training/studio.cfg")
	if cfg.load(profile)==OK:
		data = cfg.get_value("game","data",data)
	if not data.has("course_version"):
		# Each completed original lesson now covers a group of three.
		data.level = clampi(data.level * 3, 0, COURSE.size())
		data.course_version = 2
	if data.get("language","") not in LANGUAGES:
		mode = "language"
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
	hint = s==1
	won = false
	cube.build(3)
	if l in [3,4]:
		var face = COURSE[l][2+s][0]
		cube.mark_piece(Vector3.DOWN + cube.DIR[cube.FACES.find(face)])
	if l in [6,7,8,24]:
		cube.mark_piece(Vector3(1,-1,1))
	route = Array(COURSE[l][2+s].replace("@","R' D' R D R' D' R D ").split(" ",false))
	# Keep arrows available by default for multi-part sequences.
	if route.size()>=6:
		hint = true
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
		elif mode!="main" and data.get("language","") in LANGUAGES:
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
	l.text = localize(str(t))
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
	b.text = localize(t)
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
	page = mini(data.level,COURSE.size()-1) / 9 if mode=="levels" else 0
	render()

var guide
var page = 0
func render():
	guide = null
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	cube.visible = mode in ["learn","zen"]
	if mode=="language":
		caption("Choose a language",156,80,40,INK,true)
		for i in LANGUAGES.size():
			var selected = data.get("language","")==LANGUAGES[i]
			btn(LANGUAGE_NAMES[i],480,270+i*78,320,62,choose_language.bind(LANGUAGES[i]),PALE if selected else "1a2334",TEAL if selected else INK,21)
		return
	if mode=="main":
		caption(ProjectSettings.get_setting("application/config/name"),169,88,48,INK,true)
		btn("Lessons",480,312,320,62,menu.bind("levels"),PALE,TEAL,21)
		btn("Zen Mode",480,390,320,62,menu.bind("library"),"1a2334",INK,21)
		btn("Settings",480,468,320,62,menu.bind("language"),"1a2334",INK,21)
		btn("Exit",480,546,320,62,exit_game,"ffffff08",MUTED,20)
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
	home.tooltip_text = localize("Home  •  Esc")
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
	var status = localize("%d × %d   •   %d moves")%[cube.n,cube.n,history.size()] if zen else COURSE[level][0]
	caption(status,330,48,22,INK,true)
	btn("Reset view",477 if won else 398,404,154,50,command.bind(cube.home))
	if not won:
		btn("Undo",563,404,154,50,command.bind(undo))
	if zen:
		btn("Shuffle",728,404,154,50,command.bind(shuffle_board))
	else:
		btn("Restart",649 if won else 728,404,154,50,start.bind(level,stage))
	caption("Swipe a row to turn it. Drag outside the cube to look around.",525,38,18,MUTED)
	caption("Starting colors     R red    L orange    U yellow    D white    F green    B blue",568,38,17,MUTED)
	caption("Shift reverses a turn. Z undoes it. Space plays the next demo move.",609,38,17,MUTED)

func route_progress():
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
		return [step, inverse(detour.back())]
	return [step, ""]

func suggestion():
	var progress = route_progress()
	if progress[1]:
		return progress[1]
	return route[progress[0]] if progress[0]<route.size() else ""

func practice_tip():
	if level==8 and history.size()>0:
		return "Fit the marked corner between the green and red centers with white on the white face."
	if level==8:
		return ["", "The first turn is done. Turn yellow clockwise, then red counterclockwise.",
			"Turn red clockwise, then yellow clockwise. Finish by reversing the red turn.",
			"Turn yellow until the marked corner meets yellow, green and red. Then repeat the three moves."][stage]
	if hint:
		return "Follow the arrows one move at a time. Hide the hint when you’re ready."
	return "Restore six solid colors. Use a hint if you get stuck."

func twist_note(move):
	if move[0]=="U":
		return "Bring the next corner into position."
	return COURSE[level][6].split("|")[["R'","D'","R","D"].find(move)]

func hint_note():
	var progress = route_progress()
	if progress[1]:
		return "This turn retraces your last move to get back to the practice sequence."
	var step = progress[0]
	if level==8:
		var index = step+3-route.size()
		if index<0:
			return "Move the marked corner between yellow, green and red. Its white sticker should be on red."
		return COURSE[level][6].split("|")[index]
	if level in [22,23]:
		return twist_note(route[step])
	if level==26 and stage==3:
		# The final puzzle adds the yellow cross to the full demonstration.
		var prefix = COURSE[level][6].split("|")
		if step<prefix.size():
			return prefix[step]
		return COURSE[14][6].split("|")[step-prefix.size()]
	var demo = COURSE[level][2].split(" ")
	var offset = demo.size()-route.size()
	if offset>=0 and Array(demo).slice(offset)==route:
		return COURSE[level][6].split("|")[step+offset]
	return localize("Move %d of %d")%[step+1,route.size()]

func describe(m):
	if m.length()>1 and m[1]!="'":
		return "Swipe the middle strip along the arrow."
	var color = cube.center_color(m[0])
	var direction = "counterclockwise" if m.ends_with("'") else "clockwise"
	var instruction = localize("Turn the %s face %s.")%[localize(color),localize(direction)]
	return instruction if level<14 else instruction+"    ·    "+m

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
		if level==23:
			note = twist_note(m)
		caption(describe(m),607,43,24,TEAL,true)
		caption(note,651,36,18,INK)
		var action = btn(localize("Tap to demonstrate   ·   %d / %d")%[idx+1,route.size()],420,696,440,43,play.bind(m),"00000000",MUTED,16)
		action.tooltip_text = localize("Show this move")
	else:
		var progress = localize("Practice %d of 3")%stage
		if hint and route.size()>1:
			progress += "    ·    "+localize("Move %d of %d")%[route_progress()[0]+1,route.size()]
		caption(progress,74,32,17,TEAL,true)
		caption(practice_tip(),106,58,18,MUTED)
		if hint:
			caption(describe(m),605,42,22,TEAL,true)
			caption(hint_note(),646,37,17,INK)
		elif stage==2:
			# Fade from an arrow to a verbal cue before independent practice.
			caption(describe(suggestion()),624,46,21,TEAL,true)
		if history.size():
			btn("Undo",401,694,148,46,undo,"1a2334",INK)
		btn("Reset",566 if history.size() else 480,694,148,46,start.bind(level,stage),"1a2334",INK)
		btn("Hide hint" if hint else "Show hint",731 if history.size() else 652,694,148,46,toggle_hint,PALE,TEAL)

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
	label("Choose a lesson" if learn else "Zen Mode",62,108,750,65,36,INK,true)
	label("Each lesson includes a demonstration and three practice puzzles." if learn else "Create a cube or resume a saved one. Every turn saves automatically.",64,172,950,36,19,MUTED)
	if learn:
		if page>0:
			btn("Previous",884,118,130,44,change_page.bind(-1))
		label("%d / 3"%(page+1),1016,118,70,44,17,MUTED,true,true)
		if page<2:
			btn("Next",1088,118,130,44,change_page.bind(1))
	else:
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
		var id = page*9+i if learn else data.boards.size()-1-page*6-i
		var unlocked = not learn or id<=data.level
		if unlocked:
			btn("",x,y,371,146,start.bind(id,0) if learn else open_board.bind(id))
		else:
			box(x,y,371,146,"101521")
		var b = {} if learn else data.boards[id]
		label((localize("LESSON  %02d")%(id+1)) if learn else localize("CUBE  %02d")%b.id,x+22,y+12,280,32,15,TEAL if unlocked else MUTED,true)
		label(COURSE[id][0] if learn else "%d × %d"%[b.size,b.size],x+22,y+46,332,44,23,INK if unlocked else MUTED,true)
		label(("Completed" if id<data.level else ("Start lesson" if unlocked else "Locked")) if learn else localize("%d moves")%b.moves.size(),x+22,y+96,260,34,16,MUTED)
		if unlocked:
			var arrow = put(Control.new(),x+313,y+88,24,24)
			arrow.draw.connect(func():
				arrow.draw_line(Vector2(2,12),Vector2(21,12),Color(TEAL),2.2,true)
				arrow.draw_polyline(PackedVector2Array([Vector2(14,5),Vector2(21,12),Vector2(14,19)]),Color(TEAL),2.2,true))

func change_page(delta):
	page+=delta
	render()
