extends Node3D
var parts:=[]
var sel:StaticBody3D=null
var play:=false
var plr:CharacterBody3D=null
var cam:Camera3D
var yaw:=0.6
var pitch:=-0.45
var col:=Color("#1b4d96")
var lbl:Label
var ebar:PanelContainer
var pbar:PanelContainer
func _ready():
	var env:=WorldEnvironment.new();var e:=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=Color(0.53,0.81,0.98);env.environment=e;add_child(env)
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-50,35,0);add_child(sun)
	cam=Camera3D.new();add_child(cam);ucam()
	brick(Vector3(0,-0.5,0),Vector3(64,1,64),Color("#2e7d32"),false)
	brick(Vector3(0,0.5,0),Vector3(6,1,6),Color("#ffffff"),true)
	brick(Vector3(6,1,-4),Vector3(4,2,4),Color("#1b4d96"),true)
	ui()
func brick(p:Vector3,s:Vector3,c:Color,ed:bool)->StaticBody3D:
	var b:=StaticBody3D.new();var m:=MeshInstance3D.new();var bm:=BoxMesh.new();bm.size=s;var mt:=StandardMaterial3D.new();mt.albedo_color=c;bm.material=mt;m.mesh=bm;b.add_child(m)
	var cs:=CollisionShape3D.new();var bs:=BoxShape3D.new();bs.size=s;cs.shape=bs;b.add_child(cs);b.position=p;add_child(b)
	if ed:b.set_meta("s",s);b.set_meta("c",c.to_html(false));parts.append(b)
	return b
func ui():
	var cv:=CanvasLayer.new();add_child(cv);ebar=PanelContainer.new();var sb:=StyleBoxFlat.new();sb.bg_color=Color(0.05,0.17,0.38);ebar.add_theme_stylebox_override("panel",sb);ebar.set_anchors_preset(Control.PRESET_TOP_WIDE);cv.add_child(ebar)
	var hb:=HBoxContainer.new();ebar.add_child(hb);var t:=Label.new();t.text=" ZUKAROX STUDIO | ";hb.add_child(t)
	var b1:=Button.new();b1.text="+ Part";b1.pressed.connect(func():sel=brick(Vector3(randi_range(-6,6),1,randi_range(-6,6)),Vector3(4,2,4),col,true));hb.add_child(b1)
	var b2:=Button.new();b2.text="Up +Y";b2.pressed.connect(func():if sel:sel.position.y+=1.0);hb.add_child(b2)
	var b3:=Button.new();b3.text="White";b3.pressed.connect(func():col=Color("#ffffff");if sel:sel.get_child(0).mesh.material.albedo_color=col;sel.set_meta("c","ffffff"));hb.add_child(b3)
	var b4:=Button.new();b4.text="Blue";b4.pressed.connect(func():col=Color("#0d2c61");if sel:sel.get_child(0).mesh.material.albedo_color=col;sel.set_meta("c","0d2c61"));hb.add_child(b4)
	var b5:=Button.new();b5.text="Delete";b5.pressed.connect(func():if sel:parts.erase(sel);sel.queue_free();sel=null);hb.add_child(b5)
	var b6:=Button.new();b6.text="Export .json";b6.pressed.connect(exp_json);hb.add_child(b6)
	var b7:=Button.new();b7.text=" PLAY SOLO ";b7.pressed.connect(splay);hb.add_child(b7)
	pbar=PanelContainer.new();pbar.add_theme_stylebox_override("panel",sb);pbar.set_anchors_preset(Control.PRESET_TOP_WIDE);pbar.visible=false;cv.add_child(pbar)
	var ph:=HBoxContainer.new();pbar.add_child(ph);var pl:=Label.new();pl.text=" PLAY SOLO (WSAD + Space) ";pl.size_flags_horizontal=Control.SIZE_EXPAND_FILL;ph.add_child(pl)
	var bs:=Button.new();bs.text=" STOP ";bs.pressed.connect(eplay);ph.add_child(bs)
	lbl=Label.new();lbl.text="Ready. Left-click brick, Right-click drag to orbit.";lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE);cv.add_child(lbl)
func exp_json():
	var a=[];for p in parts:var s:Vector3=p.get_meta("s");a.append({"pos":{"x":p.position.x,"y":p.position.y,"z":p.position.z},"size":{"x":s.x,"y":s.y,"z":s.z},"color":"#"+p.get_meta("c")})
	var f:=FileAccess.open(OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)+"/MyZukaroxPlace.json",FileAccess.WRITE);if f:f.store_string(JSON.stringify(a,"  "));f.close();lbl.text="Saved MyZukaroxPlace.json to Desktop"
func splay():
	play=true;ebar.visible=false;pbar.visible=true;plr=CharacterBody3D.new();plr.position=Vector3(0,3,0);var c:=CollisionShape3D.new();var cp:=CapsuleShape3D.new();cp.radius=0.7;cp.height=4.0;c.shape=cp;c.position=Vector3(0,2,0);plr.add_child(c)
	var m:=MeshInstance3D.new();var bm:=BoxMesh.new();bm.size=Vector3(1.6,3.6,1.0);var mt:=StandardMaterial3D.new();mt.albedo_color=Color("#1b4d96");bm.material=mt;m.mesh=bm;m.position=Vector3(0,1.8,0);plr.add_child(m);add_child(plr)
func eplay():
	play=false;if plr:plr.queue_free();plr=null;pbar.visible=false;ebar.visible=true;ucam()
func ucam():
	var f:=plr.position+Vector3(0,2.5,0) if (play and plr) else Vector3(0,1,0);var d:=14.0 if play else 26.0
	cam.position=f+Vector3(sin(yaw)*cos(pitch)*d,-sin(pitch)*d,cos(yaw)*cos(pitch)*d);cam.look_at(f)
func _unhandled_input(ev):
	if ev is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):yaw-=ev.relative.x*0.008;pitch=clamp(pitch-ev.relative.y*0.008,-1.4,-0.1);ucam()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT and not play:
		var fr:=cam.project_ray_origin(ev.position);var to:=fr+cam.project_ray_normal(ev.position)*200.0;var h:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(fr,to));if h and parts.has(h.collider):sel=h.collider;lbl.text="Selected brick"
func _physics_process(dt):
	if not play or not plr:return
	if not plr.is_on_floor():plr.velocity.y-=26.0*dt
	elif Input.is_key_pressed(KEY_SPACE):plr.velocity.y=11.0
	var d:=Vector2.ZERO
	if Input.is_key_pressed(KEY_W):d.y-=1
	if Input.is_key_pressed(KEY_S):d.y+=1
	if Input.is_key_pressed(KEY_A):d.x-=1
	if Input.is_key_pressed(KEY_D):d.x+=1
	var mv:=(Basis(Vector3.UP,yaw)*Vector3(d.x,0,d.y)).normalized();plr.velocity.x=mv.x*11.0;plr.velocity.z=mv.z*11.0;plr.move_and_slide();ucam()