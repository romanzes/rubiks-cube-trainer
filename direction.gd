extends Control

var cube
var move: String
var elapsed := 0.0

var tail := Vector2.ZERO
var tip := Vector2.ZERO
var press = null

# Keep the indicated swipe usable even if the layer is nearly edge-on.
func swiped(event):
	if event is InputEventMouseButton:
		press = null
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed and tail!=tip:
			var point = Geometry2D.get_closest_point_to_segment(event.position,tail,tip)
			if point.distance_to(event.position)<22:
				press = event.position
	elif event is InputEventMouseMotion and press!=null:
		var delta = event.position-press
		if delta.length()>22:
			press = null
			return delta.normalized().dot(tail.direction_to(tip))>0.84
	return false

func _process(delta):
	elapsed += delta
	queue_redraw()

func _draw():
	if cube.busy:
		return
	# Choose the adjacent face offering the clearest swipe at the current angle.
	var axis = cube.DIR[cube.FACES.find(move[0])]
	var normal = Vector3.ZERO
	var best = -1.0
	for d in cube.DIR:
		if axis.dot(d)==0 and (cube.basis*d).z>best:
			best = (cube.basis*d).z
			normal = d
	var tangent = axis.cross(normal)*(1 if move.ends_with("'") else -1)
	var depth = move.substr(1).to_int()
	var mid = axis*(1-depth)+normal*1.51
	var a = cube.cam.unproject_position(cube.to_global(mid-tangent*1.08))
	var b = cube.cam.unproject_position(cube.to_global(mid+tangent*1.08))
	var u = a.direction_to(b)
	var offset = u*sin(elapsed*3.2)*5.0
	a+=offset
	b+=offset
	tail = a
	tip = b
	var wing = u.orthogonal()*15
	var head = PackedVector2Array([b-u*19+wing,b,b-u*19-wing])
	for width in [13,7]:
		var color = Color("101826") if width==13 else Color.WHITE
		draw_line(a,b-u*2,color,width,true)
		draw_polyline(head,color,width,true)
		for p in [a,b,head[0],head[2]]:
			draw_circle(p,width*0.5,color,true,-1,true)
