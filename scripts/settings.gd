extends RefCounted

var from_pause=false
var direct_keys=false
var hover=Vector2(-200.,-200.)
var keys=false
const KEY_OPEN=Rect2(336,108,206,65)
const BACK=Rect2(1512,94,212,103)
const PANEL=Rect2(151,64,1618,952)
func reset():
	keys=false
	from_pause=false;direct_keys=false

func enter(g,open_keys=false):
	from_pause=g.paused
	direct_keys=open_keys and from_pause
	g.pad.clear(g)
	keys=false
	g.paused=false;g.editing=true
	g.start_hint=.0;g.buffer.clear();g.pause_choice=0;g.exit_confirm=false
	g.girl.position=Vector3(g.x,g.y,.0)
	if open_keys:key_dialog(g,true)
func close(g,back=false):
	g.editing=false
	g.buffer.clear();g.paused=back and from_pause
	g.pause_choice=(2 if direct_keys else 1) if g.paused else 0
	g.ignore_held_j=g.controls.held(KEY_J) or g.pad.down(KEY_J)
	keys=false
	from_pause=false;direct_keys=false
func key_dialog(g,on):
	if not on and direct_keys:
		close(g,true)
		return
	keys=on
	g.controls.begin()
	hover=Vector2(-200.,-200.)
	g.ui.queue_redraw()

func mouse(g,e):
	hover=e.position
	if e is InputEventMouseMotion or not e.pressed:return
	if keys:
		if e.button_index==MOUSE_BUTTON_LEFT:
			if BACK.has_point(hover):key_dialog(g,false)
			else:g.controls.mouse(g,hover)
		return
	if e.button_index==MOUSE_BUTTON_LEFT and KEY_OPEN.has_point(hover):
		key_dialog(g,true)
		return
	var s=-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		g.cycle_display(g.selected,-s)
		return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if Rect2(606,104,131,75).has_point(hover):close(g,true);return
	g.ui.click(hover)
func input(g,e):
	if not g.editing:return false
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		mouse(g,e);return true
	if not e is InputEventKey or not e.pressed:return false
	var k=e.keycode
	var v=int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W])
	var h=int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A])
	var accept=k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	if keys:
		if k in [KEY_ESCAPE,KEY_P,KEY_F2] and not e.echo:key_dialog(g,false)
		elif not (accept and e.echo):g.controls.nav(g,k,h,v,accept)
		return true
	if k==KEY_INSERT:
		if not e.echo:key_dialog(g,true)
		return true
	if k in [KEY_F2,KEY_P,KEY_ESCAPE]:
		if not e.echo:
			close(g,k!=KEY_F2)
		return true
	# The game handles the three picture rows and their shortcuts.
	return k not in [KEY_F11,KEY_F5,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_ENTER,KEY_KP_ENTER,KEY_BACKSPACE]
func draw(g,u):
	if g.pad.editor.active:g.pad.editor.draw(g,u);return
	if keys:
		u.rect(0,0,1920,1080,u.c(u.ink,.59))
		u.draw_rect(PANEL,Color("0a1221ed"))
		u.draw_rect(PANEL.grow(-8.),u.c(u.gilt,.58),false,1.6)
		u.text_at(Vector2(246,161),"按键自定义",36,u.cream)
		u.plaque(BACK,"返回",BACK.has_point(hover))
		u.accent(222.,1698.,219.)
		g.controls.draw(g,u,hover)
		return
	var box=Rect2(54,82,716,751)
	u.draw_rect(box.grow(7.),Color("080c1544"))
	u.draw_rect(box,Color("0b1321f7"))
	u.draw_rect(box.grow(-7.),u.c(u.gilt,.54),false,1.)
	u.text_at(Vector2(102,152),"画面设置",31,u.cream)
	u.plaque(KEY_OPEN,"按键自定义",KEY_OPEN.has_point(hover))
	u.text_at(Vector2(724,147),"F2    收起",20,u.soft,2)
	u.accent(93.,730.,196.)
	u.screen_body()
