extends Node3D

const FACES = "RULDFB"
const DIR = [Vector3.RIGHT, Vector3.UP, Vector3.LEFT, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
const COLORS = ["ff5546","ffda36","ff912b","ffffff","08bf91","3383ff"]
var n := 3
var parts := []
var cam : Camera3D
var busy := false
var drag = null
signal swipe(move)

func _ready():
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 8.45
	cam.position.z = 12
	get_parent().add_child.call_deferred(cam)
	position = Vector3(0,-0.09,0)
	home()

func below():
	basis = Basis(Vector3.RIGHT,-1.12)*Basis(Vector3.UP,-0.42)

func home():
	basis = Basis(Vector3.RIGHT,0.51)*Basis(Vector3.UP,-0.62)

func rounded(ext:Vector3,r:float,color:String):
	var s = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in DIR:
		var x = Vector3.UP if abs(z.y)<0.5 else Vector3.RIGHT
		var y = z.cross(x)
		var a = abs(ext.dot(x))
		var b = abs(ext.dot(y))
		var xx = [-a,-a+r*0.32,-a+r,a-r,a-r*0.32,a]
		var yy = [-b,-b+r*0.32,-b+r,b-r,b-r*0.32,b]
		for i in 5:
			for j in 5:
				for k in [0,3,1,0,2,3]:
					var p = z*ext+x*xx[i+k%2]+y*yy[j+(k>>1)]
					var q = p.clamp(-ext+Vector3.ONE*r,ext-Vector3.ONE*r)
					var normal = (p-q).normalized()
					s.set_normal(normal)
					s.add_vertex(q+normal*r)
	s.index()
	var mesh = s.commit()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.69
	mesh.surface_set_material(0,mat)
	return mesh

func build(size):
	n = size
	for p in parts:
		p.free()
	parts.clear()
	home()
	var body = rounded(Vector3.ONE*0.496,0.085,"192331")
	var tiles = []
	for c in COLORS:
		tiles.append(rounded(Vector3(0.445,0.445,0.067),0.064,c))
	var h = (n-1)*0.5
	for i in n:
		for j in n:
			for k in n:
				var v = Vector3(i,j,k)-Vector3.ONE*h
				if v.abs()[v.abs().max_axis_index()] < h:
					continue
				var p = MeshInstance3D.new()
				p.mesh = body
				add_child(p)
				p.position = v*3/n
				p.scale = Vector3.ONE*3/n
				parts.append(p)
				for f in 6:
					var d = DIR[f]
					if v.dot(d)==h:
						var t = MeshInstance3D.new()
						p.add_child(t)
						t.mesh = tiles[f]
						t.position = d*0.447
						t.quaternion = Quaternion(Vector3.BACK,d)
						t.set_meta("dir",d)

# Attach the rings before scrambling so they follow the same piece through every turn.
func mark_corner(location: Vector3):
	for part in parts:
		if not part.position.is_equal_approx(location):
			continue
		var ring = TorusMesh.new()
		ring.inner_radius = 0.105
		ring.outer_radius = 0.17
		var ink = StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.albedo_color = Color("11192a")
		ring.material = ink
		for tile in part.get_children():
			var marker = MeshInstance3D.new()
			marker.mesh = ring
			marker.rotation.x = PI/2
			marker.position.z = 0.069
			tile.add_child(marker)
		return

# A middle-slice swipe can move the centers independently of the camera.
func center_color(face):
	var target = DIR[FACES.find(face)]
	for part in parts:
		if part.position.is_equal_approx(target):
			var original = part.get_child(0).get_meta("dir")
			return ["red","yellow","orange","white","green","blue"][DIR.find(original)]
	return ""

func solved():
	# Whole-cube rotations made by turning parallel slices also count.
	var faces = {}
	for p in parts:
		for t in p.get_children():
			var color = t.get_meta("dir")
			var side = (p.basis*color).normalized().round()
			if faces.has(side) and faces[side]!=color:
				return false
			faces[side] = color
	return true

func turn(m:String,instant=false):
	var d = DIR[FACES.find(m[0])]
	var depth = m.substr(1).to_int()
	var layer = []
	for p in parts:
		if roundi((n-1)*0.5-p.position.dot(d)*n/3)==depth:
			layer.append(p)
	var angle = PI/2 if m.ends_with("'") else -PI/2
	if not instant:
		busy = true
		var pivot = Node3D.new()
		add_child(pivot)
		for p in layer:
			p.reparent(pivot,false)
		await create_tween().tween_method(func(a): pivot.basis=Basis(d,a),0.0,angle,0.24).set_trans(Tween.TRANS_SINE).finished
		for p in layer:
			p.reparent(self,false)
		pivot.free()
	for p in layer:
		p.transform = Transform3D(Basis(d,angle),Vector3.ZERO)*p.transform
		p.position = (p.position*n*2/3).round()*1.5/n
		p.basis = Basis(p.basis.x.normalized().round(),p.basis.y.normalized().round(),p.basis.z.normalized().round()).scaled(Vector3.ONE*3/n)
	busy = false

func pointer(e):
	if e is InputEventMouseButton:
		drag = null
		if busy or not e.pressed or e.position.y<112 or e.position.y>652:
			return
		var o = to_local(cam.project_ray_origin(e.position))
		var ray = basis.inverse()*Vector3.FORWARD
		var hit = AABB(Vector3.ONE*-1.51,Vector3.ONE*3.02).intersects_ray(o,ray)
		if hit==null or e.button_index==2:
			drag = ["orbit"]
		elif e.button_index==1:
			var normal = Vector3.ZERO
			var idx = hit.abs().max_axis_index()
			normal[idx] = sign(hit[idx])
			drag = [hit,normal,e.position]
	elif e is InputEventMouseMotion and drag!=null:
		if drag.size()==1:
			basis = (Basis(Vector3.UP,e.relative.x*0.009)*Basis(Vector3.RIGHT,e.relative.y*0.009)*basis).orthonormalized()
		elif e.position.distance_to(drag[2])>26:
			var delta = e.position-drag[2]
			var best = -INF
			var axis
			for d in DIR:
				if d.dot(drag[1])!=0:
					continue
				var v = basis*d
				var score = Vector2(v.x,-v.y).normalized().dot(delta)
				if score>best:
					best = score
					axis = drag[1].cross(d)
			var depth = clampi(floori((1.5-axis.dot(drag[0]))*n/3),0,n-1)
			drag = null
			var prime = depth<n/2.0
			if not prime:
				axis = -axis
				depth = n-1-depth
			swipe.emit(FACES[DIR.find(axis)]+(str(depth) if depth else "")+("'" if prime else ""))

