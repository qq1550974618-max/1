extends RefCounted
# The layout stays in the same 1920x1080 design space as the HUD.
# The draft can be undone without affecting keyboard bindings or global settings.
const HOME=Rect2(34,26,214,96)
const ALL=Rect2(266,26,137,96)
const SMALL=Rect2(423,26,106,96)
const BIG=Rect2(810,26,106,96)
const CANCEL=Rect2(938,26,158,96)
const APPLY=Rect2(1114,26,159,96)
const BAR=Rect2(14,8,1279,132)
const POINTER_NONE=-900
var active=false
var selected=0
var finger=POINTER_NONE
var grab=Vector2.ZERO
var saved={}
var hint=""

func begin(g):
	g.pad.clear(g)
	saved=g.pad.layout.duplicate(true)
	active=true;finger=POINTER_NONE;selected=0;hint=""
	g.ui.queue_redraw()

func finish(g,save):
	if save:g.save_look()
	else:g.pad.layout=saved.duplicate(true)
	saved={};finger=POINTER_NONE;active=false
	g.pad.clear(g)
	g.controls.note="触屏布局已保存" if save else "未修改触屏布局"
	g.ui.queue_redraw()

func fits(pad,k):
	var c=pad.center(k)
	var r=pad.radius(k)
	# Preserve a clear touch target even at large scales.
	for other in pad.ids():
		if other==k:continue
		if c.distance_to(pad.center(other))<.80*(r+pad.radius(other)):return false
	return true

func valid(pad):
	for k in pad.ids():
		if not fits(pad,k):return false
	return true

func size_change(pad,n):
	var changed=false
	for k in pad.ids():
		if selected and selected!=k:continue
		var now=pad.percent(k)
		var want=clampi(now+n,70,140)
		if want!=now:
			pad.place(k,pad.center(k),want)
			changed=true
	hint="" if changed else "可调整的大小范围为 70% 到 140%"

func press(g,id,p):
	if finger!=POINTER_NONE:return
	var pad=g.pad
	hint=""
	if APPLY.has_point(p):
		if valid(pad):finish(g,true)
		else:hint="有按键重叠，请将标记的按键稍微移开"
		return
	if CANCEL.has_point(p):finish(g,false);return
	if HOME.has_point(p):pad.layout={};selected=0;return
	if ALL.has_point(p):selected=0;return
	if SMALL.has_point(p):size_change(pad,-5);return
	if BIG.has_point(p):size_change(pad,5);return
	if BAR.has_point(p):return
	var best=1.28
	for k in pad.ids():
		var d=p.distance_to(pad.center(k))/pad.radius(k)
		if d<best:best=d;selected=k
	if best==1.28:selected=0;return
	grab=pad.center(selected)-p
	finger=id

func drag(pad,id,p):
	if id!=finger or selected==0:return
	pad.place(selected,p+grab,pad.percent(selected))

func input(g,e):
	if not active:return false
	if e is InputEventScreenTouch:
		if e.pressed and not e.canceled:press(g,e.index,e.position)
		elif finger==e.index:finger=POINTER_NONE
	elif e is InputEventScreenDrag:drag(g.pad,e.index,e.position)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:press(g,-1,e.position)
		elif finger==-1:finger=POINTER_NONE
	elif e is InputEventMouseMotion:drag(g.pad,-1,e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE,KEY_F2:finish(g,false)
			KEY_ENTER,KEY_KP_ENTER:press(g,-1,APPLY.get_center())
			KEY_MINUS,KEY_KP_SUBTRACT:size_change(g.pad,-5)
			KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:size_change(g.pad,5)
			KEY_BACKSPACE:g.pad.layout={};selected=0
	g.ui.queue_redraw()
	return true

func draw(g,u):
	var pad=g.pad
	u.rect(0,0,1920,1080,u.c(u.ink,.46))
	pad.preview(g,u)
	for k in pad.ids():
		var ok=fits(pad,k)
		if k==selected or not ok:
			var c=pad.center(k)
			var r=pad.radius(k)+9.
			var col=u.cream if ok else Color("ff9075")
			u.circ(c,r,col,4.)
			for v in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:u.diamond(c+v*r,7.,col)
	u.draw_rect(BAR,u.c(u.ink,.95))
	u.plaque(HOME,"恢复默认")
	u.plaque(ALL,"全部",not selected)
	u.plaque(SMALL,"－");u.plaque(BIG,"＋")
	u.plaque(CANCEL,"取消");u.plaque(APPLY,"完成",true)
	var label="全部"
	var val=pad.percent(pad.STICK)
	if selected!=0:val=pad.percent(selected);label=pad.caption(selected)
	else:
		for k in pad.ids():
			if pad.percent(k)!=val:val=0;break
	u.text_at(Vector2(671,86),label+"   "+(str(val)+"%" if val else "混合"),31,u.cream,1)
	if finger==POINTER_NONE:
		u.tapers(Vector2(960,342),513.,64.,u.ink,.77)
		u.text_at(Vector2(960,353),hint if hint else "拖动调整位置，选中按键后用 － / ＋ 调整大小",32,u.cream,1)
