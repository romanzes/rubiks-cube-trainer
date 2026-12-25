extends Node3D

const COURSE = [
["Your first turn","Centers name each face. Edges have two colors and corners have three. Keep yellow on top and green facing you. R means right, U top, F front. Turn clockwise facing that side. A tick reverses it.","R","U'","F","R'","Watch the right column rise. The red center stays put as four edges and four corners move."],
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
var mode = "learn"
var board = 0
var route = []
var history = []
var hint = false
var won = false
var save_error = false
var bold = SystemFont.new()
const INK = "182737"
const MUTED = "566979"
const TEAL = "007969"
const PALE = "e0f3ee"
const SAVE = "user://studio.cfg"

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
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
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
	start(level,0)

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
	if mode in ["learn","zen"]:
		cube.pointer(e)
		if e is InputEventKey and e.pressed and not e.echo:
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

func btn(t,x,y,w,h,cb,bg="ffffff",fg=INK,size=17):
	var b = Button.new()
	b.text = t
	b.add_theme_font_override("font",bold)
	b.add_theme_font_size_override("font_size",size)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,style(bg if state=="normal" else ("005749" if fg=="ffffff" else "c7e7e2")))
		b.add_theme_color_override("font_"+state+"_color",Color(fg))
	b.add_theme_color_override("font_color",Color(fg))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	put(b,x,y,w,h)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.pressed.connect(func():
		if not cube.busy: cb.call())
	return b

func menu(which):
	mode = which
	page = 0
	render()

var page = 0
func render():
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	cube.visible = mode in ["learn","zen"]
	box(0,0,1280,80,"ffffff",0)
	for i in 4:
		box(42+i%2*19,22+(i>>1)*19,16,16,["06ab91","ffbd2e","3275ea","ff6752"][i],4)
	label(ProjectSettings.get_setting("application/config/name"),93,12,500,56,27,INK,true)
	var learn = mode in ["learn","levels"]
	btn("Lessons",815,16,130,48,menu.bind("levels"),PALE if learn else "ffffff",TEAL if learn else INK)
	btn("Zen mode",951,16,130,48,menu.bind("library"),"ffffff" if learn else PALE,INK if learn else TEAL)
	label("%d / 9 complete"%data.level,1090,16,160,48,16,MUTED,true,true)
	if not cube.visible:
		catalog()
		return
	box(36,110,426,618)
	btn("Below",497,108,105,42,cube.below)
	btn("Reset view",1100,108,138,42,cube.home)
	label("Swipe a row to turn   •   Drag outside the cube to orbit",492,568,750,36,16,MUTED,false,true)
	if learn:
		lesson()
	else:
		zen()
	var suggested = suggestion() if learn and not won and (stage==0 or hint) else ""
	for i in 6:
		var f = "R U F L D B".split(" ")[i]
		var x = 494+i*125
		for j in 2:
			var m = f+("'" if j else "")
			var active = suggested==m
			btn(m,x+j*58,623,54,53,play.bind(m),TEAL if active else "ffffff","ffffff" if active else INK,21)
		box(x+12,681,88,5,cube.COLORS[cube.FACES.find(f)] if f!="D" else "c7cfd8",2)
	label("Clockwise as viewed from that face     /     '  counterclockwise     /     Shift + letter for reverse",475,694,785,36,15,MUTED,false,true)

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
	label("LESSON  %02d   /   09"%(level+1),66,135,224,32,15,TEAL,true)
	btn("All levels",310,132,122,38,menu.bind("levels"),"eff4f6",MUTED,15)
	label(a[0],65,178,380,53,32,INK,true)
	for i in 4:
		box(66+i*93,246,86,6,TEAL if i<=stage else "e3ebef",3)
	label("GUIDED DEMO" if not stage else "PRACTICE   %d  /  3"%stage,66,269,360,32,15,TEAL,true)
	label(a[1] if not stage else "Restore six solid colors. Try the pattern from the demo. Any solution counts.\n\nR right   L left   U top   D bottom\nF front   B back   •   Reset view to orient",66,306,365,150,17)
	box(64,469,370,124,PALE)
	var idx = history.size()
	if won:
		label("Nicely done!",82,478,340,42,23,TEAL,true)
		label("Lesson complete." if stage==3 else ("Now try it yourself." if not stage else "Ready for the next puzzle?"),82,520,330,55)
		btn("Continue   →" if stage<3 else "Back to levels",66,645,366,54,advance,TEAL,"ffffff")
		return
	var m = suggestion() if not stage or hint else ""
	if not stage:
		var notes = a[6].split("|")
		var note = notes[idx] if idx<notes.size() else "Follow the highlighted turn."
		if level==7:
			note = "Bring the next corner into position." if m[0]=="U" else notes[["R'","D'","R","D"].find(m)]
		label("%02d / %02d     %s"%[idx+1,route.size(),m],82,476,332,32,19,TEAL,true)
		label(describe(m)+" "+note,82,507,333,80,16)
	else:
		label("Moves   %d"%idx,82,478,330,35,20,TEAL,true)
		label(m+"    "+describe(m) if hint else "Try from memory, or reveal a move.",82,516,330,63)
	btn("Undo",66,637,88,56,undo,"eef3f6")
	btn("Retry",162,637,88,56,start.bind(level,stage),"eef3f6")
	btn("Show   "+m if not stage else ("Hide hint" if hint else "Hint"),258,637,174,56,play.bind(m) if not stage else toggle_hint,TEAL,"ffffff")

func toggle_hint():
	hint = not hint
	render()

func advance():
	if stage==3:
		menu("levels")
	else:
		start(level,stage+1)

func catalog():
	var learn = mode=="levels"
	label("Choose a lesson" if learn else "Zen mode",62,108,750,65,36,INK,true)
	label("Each lesson includes a demonstration and three practice puzzles." if learn else "Create a cube or resume a saved one. Every turn saves automatically.",64,172,950,36,19,MUTED)
	if not learn:
		for i in 6:
			btn("+   %d × %d"%[i+2,i+2],64+194*i,233,178,57,create_board.bind(i+2),TEAL,"ffffff")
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
			box(x,y,371,146,"e5ecef")
		var b = {} if learn else data.boards[id]
		label(("LESSON  %02d"%(i+1)) if learn else "CUBE  %02d"%b.id,x+22,y+12,280,32,15,TEAL if unlocked else MUTED,true)
		label(COURSE[i][0] if learn else "%d × %d"%[b.size,b.size],x+22,y+46,332,44,23,INK if unlocked else MUTED,true)
		label(("Completed" if i<data.level else ("Start lesson" if unlocked else "Locked")) if learn else "%d moves"%b.moves.size(),x+22,y+96,260,34,16,MUTED)
		if unlocked:
			label("→",x+313,y+88,43,45,25,TEAL,true)

func change_page(delta):
	page+=delta
	render()

func zen():
	var b = data.boards[board]
	label("ZEN MODE    /    CUBE %02d"%b.id,66,140,340,38,16,TEAL,true)
	label("%d × %d cube"%[b.size,b.size],66,183,350,60,36,INK,true)
	label("Solved" if cube.solved() else "In progress",66,254,355,48,23,TEAL,true)
	label("Save failed • Check storage" if save_error else "%d moves  •  Saved automatically"%history.size(),66,308,355,44,17,MUTED)
	label("Swipe any row or column, including inner layers. The buttons turn the outer faces. Reset view to return to the original orientation.",66,362,355,145,18)
	btn("Shuffle",66,534,176,55,shuffle_board,TEAL,"ffffff")
	btn("Undo",252,534,176,55,undo,PALE,TEAL)
	btn("My cubes",66,632,362,56,menu.bind("library"),"eef3f6")

