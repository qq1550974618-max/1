extends RefCounted
# Gameplay always receives the original action codes. Translate physical keys
# at one boundary. Touch, combo chains and menu navigation remain independent.
const ACTIONS=[
	KEY_A, KEY_D, KEY_ALT, KEY_W, KEY_S, KEY_K,
	KEY_J,KEY_SHIFT,KEY_R,KEY_I,KEY_U,KEY_O,
	KEY_L,KEY_Q,KEY_F,KEY_V,KEY_B,KEY_F1,
	KEY_LEFT, KEY_RIGHT, KEY_SPACE,KEY_UP, KEY_DOWN,KEY_P,
	KEY_F5,KEY_F11,KEY_F12]
const NAMES=[
	"左移","右移","切换走跑","向上瞄准","向下瞄准","跳跃",
	"普攻","闪避","恢复","反制","回旋","回落",
	"星芒","飞刃","蓄弓","月蚀","鲸落","重试",
	"左移 · 副键","右移 · 副键","闪避 · 副键","向上 · 副键","向下 · 副键","暂停",
	"视差","全屏","隐藏界面"]
const RESET=Rect2(221,865,252,105)
const MORE=Rect2(497,865,245,105)
const LAYOUT=Rect2(1268,865,427,105)
const CANCEL=Rect2(774,620,372,110)
const LIMIT=18
var binds={}
var keys={}
var first=0
var row=0
var listening=-1
var note=""

func _init():defaults()

func defaults():
	binds.clear();keys.clear()
	for k in ACTIONS:binds[k]=k;keys[k]=k

func valid(k):
	return k>0 and k!=KEY_UNKNOWN and k<=KEY_CODE_MASK and k not in [KEY_ESCAPE,KEY_TAB,KEY_F2,KEY_META,KEY_CAPSLOCK,KEY_SCROLLLOCK,KEY_NUMLOCK]

func read(cfg):
	defaults()
	var data=cfg.get_value("controls","keyboard",{})
	if not data is Dictionary:return
	var active={}
	for code in ACTIONS:
		var k=int(data.get(str(code),code))
		if not valid(k) or active.has(k):return
		active[k]=code
	keys=active
	for k in keys:binds[keys[k]]=k

func write(cfg):
	var data={}
	for k in ACTIONS:
		if binds[k]!=k:data[str(k)]=binds[k]
	cfg.set_value("controls","keyboard",data)

func held(code):return Input.is_key_pressed(binds.get(code,code))
func action(k):return keys.get(k,0 if binds.has(k) else k)

func label(code,compact=false):
	var k=binds.get(code,code)
	match k:
		KEY_LEFT:return "←"
		KEY_RIGHT:return "→"
		KEY_UP:return "↑"
		KEY_DOWN:return "↓"
		KEY_SPACE:return "空格"
		KEY_ENTER:return "回车"
		KEY_KP_ENTER:return "数字回车"
		KEY_ESCAPE:return "Esc"
		KEY_SHIFT:return "⇧" if compact else "Shift"
		KEY_BACKSPACE:return "退格"
	var name=OS.get_keycode_string(k)
	if name.is_empty():name=str(k)
	return name.left(3) if compact else name

func tip(word):
	# Substitute once so J and I can even be swapped with each other.
	return word.replace("Shift / 空格","{dodge}").replace("Shift","{shift}").replace("J  ","{strike}  ").replace("I  ","{block}  ").replace("{dodge}",label(KEY_SHIFT)+" / "+label(KEY_SPACE)).replace("{shift}",label(KEY_SHIFT)).replace("{strike}",label(KEY_J)).replace("{block}",label(KEY_I))

func bind(code,k):
	if not valid(k):return false
	var old=binds[code]
	var other=keys.get(k,0)
	if old==k:note="按键未变";return true
	keys.erase(old)
	if other:
		binds[other]=old;keys[old]=other
	binds[code]=k;keys[k]=code
	note="已交换两个按键" if other else "已保存按键"
	return true

func begin():
	note="";row=0;first=0;listening=-1

func cell(i):
	return Rect2(222+(i%3)*501,250+floori(i/3.)*98,475,87)

func count():return mini(ACTIONS.size()-first,LIMIT)
func switch_page():
	first=0 if first else LIMIT
	row=0;note=""

func start(g,i):
	if i<count():
		row=i;listening=first+i;note=""
	elif i==LIMIT:
		defaults();g.save_look();note="键盘已恢复默认"
	elif i==LIMIT+1:switch_page()
	else:g.pad.editor.begin(g)

func mouse(g,p):
	for i in count():
		if cell(i).has_point(p):start(g,i);return
	if RESET.has_point(p):start(g,LIMIT)
	elif MORE.has_point(p):start(g,LIMIT+1)
	elif LAYOUT.has_point(p):start(g,LIMIT+2)

func nav(g,k,h,v,accept):
	if k in [KEY_PAGEUP,KEY_PAGEDOWN]:switch_page();return
	if accept:start(g,row);return
	if h:
		var n=row-row%3+posmod(row%3+h,3)
		if n<count() or n>=LIMIT:row=n
	if v:
		var n=row
		for j in 7:
			n=posmod(n+v*3,LIMIT+3)
			if n<count() or n>=LIMIT:row=n;break

func capture(g,e):
	if listening<0:return false
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.pressed and CANCEL.has_point(e.position):listening=-1;note=""
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:note="";listening=-1
		elif bind(ACTIONS[listening],e.keycode):
			listening=-1;g.save_look()
		else:note="此键保留给系统或菜单，请换一个键"
	return true

func draw(g,u,hover):
	for i in count():
		var r=cell(i)
		var n=first+i
		var active=i==row or r.has_point(hover)
		u.draw_rect(r,u.c(u.gilt,.128 if active else .026))
		u.draw_rect(r,u.c(u.gilt,.83 if active else .22),false,1.45)
		var v=label(ACTIONS[n])
		u.text_at(r.position+Vector2(28,56),NAMES[n],31,u.cream)
		u.text_at(r.end-Vector2(27,31),v,clampi(165/maxi(1,v.length()),17,33),u.ice,2)
	u.plaque(RESET,"恢复键盘",row==LIMIT or RESET.has_point(hover))
	u.plaque(MORE,"常用按键" if first else "更多按键",row==LIMIT+1 or MORE.has_point(hover))
	u.plaque(LAYOUT,"触屏布局和大小",row==LIMIT+2 or LAYOUT.has_point(hover))
	u.text_at(Vector2(1000,930),note if note else "选择动作后按新键",28,u.soft,1)
	if listening>=0:
		u.rect(0,0,1920,1080,u.c(u.ink,.81))
		u.draw_rect(Rect2(418,314,1084,456),Color("0d192b"))
		u.draw_rect(Rect2(426,322,1068,440),u.c(u.gilt,.54),false,1.5)
		u.text_at(Vector2(960,430),NAMES[listening]+"    ·    "+label(ACTIONS[listening]),45,u.cream,1)
		u.text_at(Vector2(960,513),"请按新键",38,u.ice,1)
		u.text_at(Vector2(960,572),note if note else "已占用的按键会互换，Esc 取消",29,u.soft,1)
		u.plaque(CANCEL,"取消",true)
