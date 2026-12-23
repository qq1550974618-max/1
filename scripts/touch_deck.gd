extends RefCounted

# Pointer ownership is fixed from press to release. A charge can leave its
# button without exchanging owners with the direction stick or another spell.
const STICK=-20
const OPEN=-21
const IDLE=-22
const STICK_HOME=Vector2(193,863)
const RADIUS=135.
const PAUSE=Vector2(1822,91)
const ORDER=[KEY_J,KEY_K,KEY_SHIFT,KEY_I,KEY_U,KEY_O,KEY_Q,KEY_F,KEY_L,KEY_R,KEY_V,KEY_B]
const PLACES={
	KEY_J:[Vector2(1649,869),85.,"普攻",80],KEY_K:[Vector2(1809,958),79.,"跳跃",80],
	KEY_SHIFT:[Vector2(1809,766),79.,"闪避",85],KEY_I:[Vector2(1488,966),79.,"反制",80],
	KEY_U:[Vector2(1482,756),79.,"回旋",80],KEY_O:[Vector2(1813,588),81.,"回落",85],
	KEY_Q:[Vector2(101,451),81.,"飞刃",75],KEY_F:[Vector2(107,295),84.,"蓄弓",75],
	KEY_L:[Vector2(100,616),80.,"星芒",75],KEY_R:[Vector2(449,1003),74.,"恢复",70],
	KEY_V:[Vector2(1451,104),84.,"月蚀",85],KEY_B:[Vector2(1634,108),88.,"鲸落",85]}
const AGAIN=Rect2(681,751,558,124)
var enabled=false
var automatic=false
var mode=0
var owners={}
var stick=Vector2.ZERO
var mouse_owned=false
var walk_tap=-1

var layout={}
var editor=preload("res://scripts/layout_editor.gd").new()

func ids():return [STICK,OPEN]+ORDER
func caption(k):
	if k==STICK:return "摇杆"
	if k==OPEN:return "暂停"
	return PLACES[k][2]

func center(k):
	if layout.has(k):return layout[k][0]
	if k==STICK:return STICK_HOME
	if k==OPEN:return PAUSE
	return PLACES[k][0]

func percent(k):
	if layout.has(k):return int(layout[k][1])
	return PLACES[k][3] if PLACES.has(k) else 100

func radius(k):
	var base=RADIUS if k==STICK else 57. if k==OPEN else PLACES[k][1]
	return base*float(percent(k))*.01

func place(k,p,scale_pct):
	if not is_finite(p.x) or not is_finite(p.y):return
	layout[k]=[p,clampi(scale_pct,70,140)]
	var r=radius(k)+12.
	var pos=p.clamp(Vector2(r,r),Vector2(1920.-r,1080.-r))
	# Never leave a control hidden behind the editor toolbar.
	if pos.x<editor.BAR.end.x+r and pos.y<editor.BAR.end.y+r:
		if pos.x-editor.BAR.end.x>pos.y-editor.BAR.end.y:pos.x=editor.BAR.end.x+r
		else:pos.y=editor.BAR.end.y+r
	layout[k][0]=pos

func write(cfg):
	var data={}
	for k in layout:data[str(k)]=[center(k).x,center(k).y,percent(k)]
	cfg.set_value("controls","touch_layout",data)

func read(cfg):
	layout={}
	var data=cfg.get_value("controls","touch_layout",{})
	if not data is Dictionary:return
	for k in ids():
		var a=data.get(str(k),[])
		if a is Array and a.size()==3:place(k,Vector2(float(a[0]),float(a[1])),int(a[2]))
	if not editor.valid(self):layout={}

func setup():
	automatic=OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touch")
	apply_mode(0)

func apply_mode(p):
	mode=clampi(p,0,2)
	enabled=automatic if mode==0 else mode==1

func down(k):
	return owners.values().has(k)

func horizontal():
	return signf(stick.x) if absf(stick.x)>.305 else .0

func vertical():
	return -signf(stick.y) if absf(stick.y)>.325 else .0

func clear(g):
	stick=Vector2.ZERO
	owners.clear();mouse_owned=false;walk_tap=-1
	g.sea.f_down=false;g.end_mending()
	g.ignore_held_j=g.controls.held(KEY_J)

func key(g,code,press):
	var ev=InputEventKey.new()
	ev.keycode=code;ev.pressed=press
	g.route_input(ev,true)

func live(g):
	return not (g.editing or g.paused)

func available(g,k):
	if k==KEY_V:return g.eclipse_ready()
	if k==KEY_B:return g.whale_ready()
	return true

func hit(g,p):
	if g.hp<=0.:
		if p.distance_to(center(OPEN))<radius(OPEN)+18.:return OPEN
		return KEY_F1 if g.elapsed>1.85 and AGAIN.has_point(p) else IDLE
	if g.finished or g.act=="bloom" or g.score.locked() or (g.chapter and g.prelude.active()):
		return OPEN if p.distance_to(center(OPEN))<radius(OPEN)+18. else IDLE
	var best=1.0
	var result=IDLE
	for k in ids():
		if not available(g,k):continue
		var reach=radius(k)*(1.36 if k==STICK else 1.)+(18. if k==OPEN else 12.)
		var distance=p.distance_to(center(k))/reach
		if distance<best:best=distance;result=k
	return result

func steer(p):
	stick=((p-center(STICK))/radius(STICK)).limit_length(1.)
	if stick.length()<.175:stick=Vector2.ZERO
	if stick.length()>.25:walk_tap=-1

func drop(g,id,normal=false):
	if not owners.has(id):return
	var k=owners[id]
	owners.erase(id)
	if k==STICK:
		stick=Vector2.ZERO
		if normal and walk_tap>=0 and Time.get_ticks_msec()-walk_tap<225 and live(g) and g.hp>0.:
			key(g,KEY_ALT,true)
		walk_tap=-1
	elif k>0 and not down(k):
		if not g.controls.held(k):key(g,k,false)

func capture(g,id,p):
	if owners.has(id):drop(g,id)
	var k=hit(g,p)
	if k==OPEN:
		clear(g);key(g,KEY_ESCAPE,true)
		return
	if k==KEY_F1:
		clear(g);key(g,k,true)
		return
	if k==STICK and down(k):return
	var duplicate=down(k)
	owners[id]=k
	if k==STICK:
		walk_tap=Time.get_ticks_msec()
		steer(p)
	elif k>0 and not duplicate:
		key(g,k,true)

# UI actions use a single press. Held game inputs always use native touch ids.
func input(g,e):
	if e is InputEventScreenTouch:
		if e.canceled or not e.pressed:
			drop(g,e.index,not e.canceled)
			return true
		if mode==0 and not enabled:automatic=true;enabled=true
		if not live(g):
			var click=InputEventMouseButton.new()
			click.position=e.position;click.pressed=true;click.button_index=MOUSE_BUTTON_LEFT
			g._input(click)
		elif enabled:
			capture(g,e.index,e.position)
		elif e.position.distance_to(center(OPEN))<radius(OPEN)+18.:
			key(g,KEY_ESCAPE,true)
		return true
	if e is InputEventScreenDrag:
		if owners.get(e.index,IDLE)==STICK and live(g):steer(e.position)
		return true
	if not live(g):return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed and (enabled or (automatic and e.position.distance_to(center(OPEN))<radius(OPEN)+18.)):
			mouse_owned=true;capture(g,-1,e.position);return true
		if not e.pressed and mouse_owned:
			mouse_owned=false;drop(g,-1,true);return true
	if e is InputEventMouseMotion and owners.get(-1,IDLE)==STICK:
		steer(e.position);return true
	return false

func symbol(u,o,keycode,col,s):
	u.draw_set_transform(o,.0,Vector2(s,s))
	match keycode:
		KEY_J:
			for d in [-1.,1.]:
				u.draw_arc(Vector2(-8*d,10*d),32.,-2.87 if d>0 else .27,-.26 if d>0 else 2.87,28,col,5.,true)
			u.star(Vector2(9,-8),13.,col,.22)
		KEY_K:
			for j in 2:
				var a=Vector2(0,-23+j*23)
				for d in [-1.,1.]:u.line(a+Vector2(d*26,21),a,col,5.)
		KEY_SHIFT:
			for j in range(3):
				var a=Vector2(-16+j*23,0.)
				for d in [-1.,1.]:u.line(a+Vector2(-19.,21.*d),a,u.c(col,col.a*(.49+.255*j)),5.)
		KEY_I:
			u.draw_polyline(PackedVector2Array([Vector2(0,-32),Vector2(27,-20),Vector2(22,10),Vector2(0,32),Vector2(-22,10),Vector2(-27,-20),Vector2(0,-32)]),col,3.6,true)
			u.star(Vector2(.0,-3.),20.,col,.0)
		KEY_U:
			for j in 2:
				var angle=j*PI-.15
				u.draw_arc(Vector2.ZERO,27.,angle,angle+2.44,25,col,4.,true)
				u.diamond(Vector2.RIGHT.rotated(angle)*27.,8.,col)
			u.diamond(Vector2.ZERO,10.,col)
		KEY_O:
			for d in [-1.,1.]:
				u.line(Vector2(.0,19.),Vector2(24*d,-7.),col,4.)
				u.line(Vector2(20*d,-3.),Vector2(11*d,-28.),col,3.)
			u.line(Vector2(0,-34),Vector2(0,18),col,3.5)
			u.draw_arc(Vector2(0,12),26.,.29,PI-.29,25,col,3.,true)
		KEY_Q:
			for i in 3:
				var a=TAU*i/3.
				u.draw_arc(Vector2.RIGHT.rotated(a)*12.,22.,a+.23,a+1.81,19,col,3.9,true)
				u.diamond(Vector2.RIGHT.rotated(a+.26)*32.,6.,col)
			u.star(Vector2.ZERO,12.,col,.51)
		KEY_F:
			u.draw_arc(Vector2(-18.,18.),42.,-1.92,.35,28,col,4.,true)
			u.line(Vector2(-32.,-22.),Vector2(21.,32.),col,2.6)
			u.line(Vector2(-25.,25.),Vector2(28.,-28.),col,3.2)
			u.line(Vector2(28.,-28.),Vector2(11.,-27.),col,4.)
			u.line(Vector2(28.,-28.),Vector2(27.,-11.),col,4.)
		KEY_L:
			u.star(Vector2.ZERO,31.,col,.68)
			u.draw_arc(Vector2.ZERO,26.,2.,4.74,28,col,2.3,true)
			u.diamond(Vector2(26.,-22.),6.,col)
		KEY_R:
			u.line(Vector2(-23,0),Vector2(23,0),col,9.)
			u.line(Vector2(0,-23),Vector2(0,23),col,9.)
		KEY_V:
			u.lettering.crescent(u,Vector2.ZERO,29.,col)
		KEY_B:
			for d in [-1.,1.]:
				u.draw_arc(Vector2(34*d,20),34.,PI if d>0 else -1.57,PI+1.57 if d>0 else 0.,24,col,4.8,true)
				u.line(Vector2(34*d,-14),Vector2(0,0),col,3.)
			u.star(Vector2(0,-16),11.,col,.11)
	u.draw_set_transform(Vector2.ZERO,.0,Vector2.ONE)

func action_state(g,k):
	match k:
		KEY_F:
			if g.sea.id==1 and g.sea.release_start<.0 and g.sea.frame<=138.:return -clampf(g.sea.arch_power(),.002,1.)
			return g.sea.cooldown[1]/g.sea.COOLDOWN[1]
		KEY_Q:return g.sea.cooldown[0]/g.sea.COOLDOWN[0]
		KEY_U:return .0 if g.moonstep.ready(g) else g.vault_cd/g.moonstep.CD
		KEY_O:return g.relay.cooldown/g.relay.SOAR_CD
		KEY_I:return g.riposte.cooldown/g.riposte.CD
		KEY_L:return .0 if g.relay.armed(g) or g.relay.active() else g.spell/g.relay.CAST_CD
	return .0

# Single frosted-white family. Cooldowns and hold progress change area
# and opacity, keeping the action labels legible across both chapters.
func glass(u,pos,r,pressed,a=1.):
	u.draw_circle(pos,r+1.5,Color(.012,.02,.04,.19*a),true,-1.,true)
	u.draw_circle(pos,r,Color(1.,1.,1.,(.32 if pressed else .105)*a),true,-1.,true)
	u.circ(pos,r,Color(1.,1.,1.,(.91 if pressed else .53)*a),2.65 if pressed else 2.1)

func draw_key(u,g,k,edit=false):
	var pos=center(k)
	var r=radius(k)
	var title=caption(k)
	var state=.0 if edit else action_state(g,k)
	var use=not edit and down(k)
	var alpha=.45 if state>.001 else .98 if use else .86
	glass(u,pos,r,use,.74 if state>.001 else 1.)
	if absf(state)>.001:
		var fraction=clampf(-state if state<.0 else 1.-state,0.,1.)
		u.draw_arc(pos,r-4.,-PI*.5,TAU*fraction-PI*.5,48,Color(1.,1.,1.,.96),5.2,true)
	if k in [KEY_V,KEY_B] and not edit:
		u.circ(pos,r+6.,Color(1.,1.,1.,.31+.14*sin(5.*g.clock)),1.8)
	var middle=pos-Vector2(.0,r*.20)
	symbol(u,middle+Vector2(.0,2.),k,Color(.02,.025,.055,.29),r/83.)
	symbol(u,middle,k,Color(1.,1.,1.,alpha),r/83.)
	var size=clampi(roundi(r*.362),23,43)
	u.text_at(pos+Vector2(0.,r*.63),title,size,Color(1.,1.,1.,minf(1.,alpha+.08)),1)

func pause_button(u):
	var p=center(OPEN)
	var r=radius(OPEN)
	glass(u,p,r,false)
	for d in [-1.,1.]:
		u.line(p+Vector2(d*r*.18,-r*.31),p+Vector2(d*r*.18,r*.31),Color(1.,1.,1.,.91),r*.099)

func draw_stick(g,u):
	var origin=center(STICK)
	var r=radius(STICK)
	glass(u,origin,r,false)
	for j in range(8):
		var vec=Vector2.RIGHT.rotated(j*TAU/8.)
		u.diamond(origin+vec*(r*.842),r*(.069 if j%2==0 else .045),Color(1.,1.,1.,.85 if vec.dot(stick)>.64 else .44))
	var nub=origin+stick*(r*.59)
	glass(u,nub,r*.405,down(STICK))
	if g.slow_walk:u.circ(nub,r*.342,Color(1.,1.,1.,.46),1.6)

func preview(g,u):
	pause_button(u)
	draw_stick(g,u)
	for k in ORDER:draw_key(u,g,k,true)

func draw(g,u):
	if g.photo:return
	if enabled or automatic:pause_button(u)
	if not enabled:return
	if g.hp<=0.:
		if g.elapsed>1.85:u.plaque(AGAIN,"重新挑战",true)
		return
	if g.finished or g.act=="bloom" or g.score.locked() or (g.chapter and g.prelude.active()):return
	draw_stick(g,u)
	for k in ORDER:
		if available(g,k):draw_key(u,g,k)
