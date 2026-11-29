extends Node3D
var sock:=WebSocketPeer.new()
var url:="ws://localhost:3000"
var room:="classic-crossroads"
var pname:="Builder_"+str(randi()%900+100)
var conn:=false
var plr:CharacterBody3D
var rem:={}
var piv:Node3D
var yaw:=0.0
var pitch:=-0.35
var clog:RichTextLabel
var cinp:LineEdit
var st:Label
var tm:=0.0
func _ready():
	for a in OS.get_cmdline_args():
		if a.begins_with("zukarox://") and a.find("?")!=-1:
			for pr in a.substr(a.find("?")+1).split("&"):
				var kv=pr.split("=");if kv.size()==2:
					if kv[0]=="mapId":room=kv[1].uri_decode()
					elif kv[0]=="token":pname="Player"+kv[1].substr(0,5)
					elif kv[0]=="server":url=kv[1].uri_decode().replace("https://","wss://").replace("http://","ws://")
	var env:=WorldEnvironment.new();var e:=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=Color(0.53,0.81,0.98);env.environment=e;add_child(env)
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-50,35,0);add_child(sun)
	brick(Vector3(0,-0.5,0),Vector3(80,1,80),Color("#2e7d32"));brick(Vector3(0,0.25,0),Vector3(8,0.5,8),Color("#ffffff"));brick(Vector3(8,1.5,-6),Vector3(6,3,6),Color("#0d2c61"))
	plr=CharacterBody3D.new();plr.position=Vector3(0,2,0);var c:=CollisionShape3D.new();var cp:=CapsuleShape3D.new();cp.radius=0.7;cp.height=4.0;c.shape=cp;c.position=Vector3(0,2,0);plr.add_child(c);plr.add_child(rig(Color("#1b4d96"),pname));add_child(plr)
	piv=Node3D.new();piv.position=Vector3(0,3,0);plr.add_child(piv);var cm:=Camera3D.new();cm.position=Vector3(0,2.5,12);cm.look_at(Vector3(0,1.5,0));piv.add_child(cm)
	ui();sock.connect_to_url(url)
func brick(p:Vector3,s:Vector3,c:Color):
	var b:=StaticBody3D.new();var m:=MeshInstance3D.new();var bm:=BoxMesh.new();bm.size=s;var mt:=StandardMaterial3D.new();mt.albedo_color=c;bm.material=mt;m.mesh=bm;b.add_child(m);var cs:=CollisionShape3D.new();var bs:=BoxShape3D.new();bs.size=s;cs.shape=bs;b.add_child(cs);b.position=p;add_child(b)
func rig(tc:Color,tg:String)->Node3D:
	var rg:=Node3D.new();var mt:=StandardMaterial3D.new();mt.albedo_color=tc;var tr:=MeshInstance3D.new();var tb:=BoxMesh.new();tb.size=Vector3(1.6,2.0,0.9);tb.material=mt;tr.mesh=tb;tr.position=Vector3(0,2.2,0);rg.add_child(tr)
	var mh:=StandardMaterial3D.new();mh.albedo_color=Color(0.98,0.8,0.08);var hd:=MeshInstance3D.new();var hb:=BoxMesh.new();hb.size=Vector3(1,1,1);hb.material=mh;hd.mesh=hb;hd.position=Vector3(0,3.8,0);rg.add_child(hd)
	var lb:=Label3D.new();lb.text=tg;lb.position=Vector3(0,4.8,0);lb.billboard=BaseMaterial3D.BILLBOARD_ENABLED;rg.add_child(lb);return rg
func ui():
	var cv:=CanvasLayer.new();add_child(cv);var tp:=PanelContainer.new();var sb:=StyleBoxFlat.new();sb.bg_color=Color(0.05,0.17,0.38,0.9);tp.add_theme_stylebox_override("panel",sb);tp.set_anchors_preset(Control.PRESET_TOP_WIDE);cv.add_child(tp)
	var hb:=HBoxContainer.new();tp.add_child(hb);st=Label.new();st.text=" ZUKAROX CLIENT | Place: "+room;st.size_flags_horizontal=Control.SIZE_EXPAND_FILL;hb.add_child(st)
	var qb:=Button.new();qb.text="Leave (ESC)";qb.pressed.connect(func():get_tree().quit());hb.add_child(qb)
	var cb:=VBoxContainer.new();cb.position=Vector2(12,42);cb.custom_minimum_size=Vector2(340,180);cv.add_child(cb);clog=RichTextLabel.new();clog.size_flags_vertical=Control.SIZE_EXPAND_FILL;clog.text="Welcome to Zukarox!\n";cb.add_child(clog)
	cinp=LineEdit.new();cinp.placeholder_text="Chat...";cinp.text_submitted.connect(func(mg:String):cinp.release_focus();if mg.strip_edges()!="":cinp.text="";clog.text+=pname+": "+mg+"\n";if conn:sock.send_text(JSON.stringify({"type":"chat","room":room,"name":pname,"text":mg})));cb.add_child(cinp)
func _unhandled_input(ev):
	if ev is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):yaw-=ev.relative.x*0.007;pitch=clamp(pitch-ev.relative.y*0.007,-1.1,0.3);piv.rotation=Vector3(pitch,yaw,0)
	elif ev is InputEventKey and ev.pressed and ev.keycode==KEY_ESCAPE:get_tree().quit()
func _physics_process(dt):
	sock.poll()
	if sock.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if not conn:conn=true;st.text=" ZUKAROX CLIENT | Online | Place: "+room;sock.send_text(JSON.stringify({"type":"join","room":room,"name":pname}))
		while sock.get_available_packet_count()>0:
			var d=JSON.parse_string(sock.get_packet().get_string_from_utf8())
			if typeof(d)==TYPE_DICTIONARY:
				var pid:=str(d.get("id",""))
				if d.get("type")=="state":
					if not rem.has(pid):var x:=rig(Color("#ffffff"),d.get("name","Player"));add_child(x);rem[pid]=x
					var p:Array=d.get("pos",[0,0,0]);rem[pid].position=Vector3(p[0],p[1],p[2])
				elif d.get("type")=="chat":clog.text+=d.get("name","Player")+": "+d.get("text","")+"\n"
				elif d.get("type")=="leave":if rem.has(pid):rem[pid].queue_free();rem.erase(pid)
		tm+=dt;if tm>=0.05:tm=0.0;sock.send_text(JSON.stringify({"type":"move","room":room,"pos":[plr.position.x,plr.position.y,plr.position.z]}))
	if cinp.has_focus():return
	if not plr.is_on_floor():plr.velocity.y-=28.0*dt
	elif Input.is_key_pressed(KEY_SPACE):plr.velocity.y=11.5
	var d:=Vector2.ZERO
	if Input.is_key_pressed(KEY_W):d.y-=1
	if Input.is_key_pressed(KEY_S):d.y+=1
	if Input.is_key_pressed(KEY_A):d.x-=1
	if Input.is_key_pressed(KEY_D):d.x+=1
	var mv:=(Basis(Vector3.UP,yaw)*Vector3(d.x,0,d.y)).normalized();plr.velocity.x=mv.x*11.0;plr.velocity.z=mv.z*11.0;plr.move_and_slide()