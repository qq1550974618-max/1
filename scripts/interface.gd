extends Control
var g
var lettering=preload("res://scripts/lettering.gd").new()
var font
var cream=Color("f8ebce")
var gilt=Color("d8ad71")
var ice=Color("9af5ff")
var danger=Color("ff6453")
var ink=Color("0b1122")
var soft=Color("becad9")
var st=0.
func _ready():
	font=SystemFont.new()
	font.font_names=["Microsoft YaHei UI","Microsoft YaHei","DengXian","SimHei","Noto Sans CJK SC"]
	font.font_weight=500
	if OS.has_feature("web") or OS.has_feature("mobile"):font=lettering.FACE
func c(a,b):return Color(a,b)
func pt(x,y):return Vector2(x,y)
func project(p):
	return g.hall.camera.unproject_position(p)*Vector2(1920,1080)/get_viewport_rect().size
func rect(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)
func line(a,b,col,w=1.):
	draw_line(a,b,col,w,true)
func text_at(p,t,sz=20,col=Color.WHITE,align=0):
	var v=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz)
	var a=p-pt(v.x*align*.5,0)
	draw_string_outline(font,a,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color(0.,.013,.05,.64*col.a))
	draw_string(font,a,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func diamond(q,r,col):
	draw_colored_polygon(PackedVector2Array([q+pt(0,-r),q+pt(.81*r,0),q+pt(0,r),q+pt(-.81*r,0)]),col)
func circ(o,r,col,w=2.):
	if r>.01:draw_arc(o,r,0.,TAU,80,col,w,true)
func star(o,r,col,a=0.):
	if r<1.05:return
	for i in 2:
		var dir=Vector2.RIGHT.rotated(a+PI*.5*i)
		var tip=dir*r*(.65 if i else 1.)
		var mid=dir.orthogonal()*r*.082
		draw_colored_polygon(PackedVector2Array([o+tip,o+mid,o-tip,o-mid]),col)
# The world ring stays under the feet. A very small in-focus pendant
# floats over it so the bank remains readable through depth of field.
func fall_marker(n):
	var k=sluice(n,.387,.452,.719,.802)
	if k<.005:return
	var p=project(g.relay.landing)
	if p.y<8. or p.y>1084. or p.x<3. or p.x>1917.:return
	var descent=smoothstep(.592,.786,n)
	var top=p-pt(.0,35.-15.*descent+2.*sin(st*14.))
	var w=10.-descent*2.
	var h=1.45*w
	var edge=c(Color("ffe9ac"),k*.96)
	var core=c(Color("c0edff"),k)
	var dark=c(Color("08182c"),k*.91)
	var quad=PackedVector2Array([top-pt(.0,h),top+pt(w,.0),top+pt(.0,h),top-pt(w,.0),top-pt(.0,h)])
	draw_colored_polygon(PackedVector2Array([quad[0],quad[1],quad[2],quad[3]]),c(ink,.79*k))
	draw_polyline(quad,dark,5.,true)
	draw_polyline(quad,edge,2.1,true)
	star(top,7.2,core,PI*.5)
	for side in [-1.,1.]:
		var spread=lerpf(49.,23.,descent)
		var a=p+pt(8.*side,-7.)
		var b=p+pt(spread*side,-9.)
		line(a,b,dark,4.4)
		line(a,b,core,1.65)
		diamond(b,4.2,dark);diamond(b,2.81,edge)
func _draw():
	if not g or not is_instance_valid(g.girl):return
	st=g.clock+g.loose
	if g.editing:g.settings.draw(g,self);return
	if g.paused:pause_page();return
	var cam=g.hall.camera
	var unit=absf(project(Vector3(g.x,g.y+1.,0)).y-project(g.girl.position).y)
	if not g.editing and not g.paused:
		if g.score.cue=="requiem":
			if not g.photo:quiet_end(g.score.at-g.score.duration*.694)
			return
		if g.score.cue!="":
			var f=sluice(g.score.phase,.0,.172,.821,.993)
			var h=f*64.
			rect(.0,0.,1920.,h,c(ink,.951))
			rect(.0,1080.-h,1920.,h,c(ink,.951))
			if not g.photo:score_title(g.score.phase)
			return
		if g.act=="bloom":
			if not g.photo:flourish(clampf(g.elapsed/g.duration["bloom"],.0,1.));g.pad.draw(g,self)
			return
		if g.finished:
			if not g.photo:quiet_end(g.score.duration*.306+g.win_time)
			return
		if g.hp<=0:
			if not g.photo:defeat();g.pad.draw(g,self)
			return
	if g.act=="soar" and not (g.photo or g.editing):fall_marker(g.elapsed/g.duration.soar)
	for e in g.enemies:
		if not e.alive or absf(e.position.x-g.camx)>13.:continue
		var center=project(e.position)
		if not g.photo and e.hp<e.maximum and not e.boss:
			var p=center+pt(-44,-unit*1.34)
			rect(p.x-1,p.y-1,90,6,c(ink,.91))
			rect(p.x,p.y,88.*e.hp/e.maximum,4.,danger)
	if not g.photo:
		if g.chapter and g.prelude.active():
			var t=g.prelude.time
			var matte=1.-smoothstep(4.483,5.056,t)
			rect(0.,.0,1920.,91.*matte,c(ink,.962))
			rect(0.,1080.-91.*matte,1920.,91.*matte,c(ink,.962))
			if t>2.159:inscription("灰烬之誓",t-2.159,872.,1.-smoothstep(4.232,4.849,t),false)
			return
		hud()
		if not g.chapter and g.prelude.time>.132 and g.prelude.time<3.23 and not g.score.locked():
			inscription("残翼司祭",g.prelude.time-.132,321.,1.-smoothstep(2.131,3.23,g.prelude.time),false)
		if g.cleared and not g.records.dismissed:
			g.records.draw_card(self,pt(960,292),g.records.result,1.)
		g.pad.draw(g,self)
var lag_hp=1.
func rule(a,b,alpha):
	line(a,b,c(cream,alpha),1.38)
func blade(x,y,length,h,col):
	if length<1.1:return
	var d=minf(length*.22,h*.52)
	draw_colored_polygon(PackedVector2Array([pt(x,y),pt(x+length-d,y),pt(x+length,y+h*.5),pt(x+length-d,y+h),pt(x,y+h),pt(x+d,y+h*.5)]),col)
func hud():
	var ratio=clampf(float(g.hp)/g.LIFE,0.,1.)
	lag_hp=move_toward(lag_hp,ratio,get_process_delta_time()*.25) if lag_hp>ratio else ratio
	var white=Color("f8fbff")
	var q=pt(93,82)
	draw_circle(q,39.,c(ink,.75))
	for i in [-1,1]:
		draw_arc(q,38.,i*PI*.5-1.31,i*PI*.5+1.31,48,c(white,.89),1.73,true)
		draw_arc(q,32.,i*PI*.5-1.37,i*PI*.5+1.37,48,c(ice,.34),1.08,true)
		diamond(q+pt(0,i*39),4.,white)
		diamond(q+pt(i*43,0),5.55,gilt)
	draw_circle(q,20.,white)
	draw_circle(q+pt(7,-5),17.9,Color("111b2b"))
	star(q+pt(10,-6),12.7,white,.25)
	for j in 3:diamond(q+pt(15-j*5,8+j*4),1.91,c(gilt,.93))
	blade(132,61,465,27,c(Color("060d17"),.86))
	blade(135,65,450*lag_hp,17,Color("cf7568"))
	blade(135,65,450*ratio,17,white)
	blade(137,66,450*ratio-8.,5.,Color.WHITE)
	if g.mending or g.heal_pulse>.0:
		var glow=maxf(g.heal_pulse/.56,.59+.24*sin(st*4.8) if g.mending else .0)
		var center=pt(135.+450.*ratio,73.5)
		var mint=Color("93fbe2")
		if ratio>.0:
			for i in 8:
				var w=minf(438.*ratio,43.)/8.
				rect(center.x-(i+1.)*w-4.,66.,w+.16,15.,c(mint,glow*(1.-i*.125)))
			star(center,10.+5.*glow,c(mint,glow),PI*.5)
			star(center,7.+4.*glow,c(white,glow),PI*.5)
	rule(pt(139,59),pt(573,59),.58)
	rule(pt(137,87),pt(594,87),.45)
	diamond(pt(601,74),4.8,white)
	diamond(pt(616,74),2.,c(white,.66))
	blade(136,94,356,9,c(ink,.86))
	blade(139,96,349.*g.energy/100.,5.,ice if g.energy<100. else cream)
	for i in 4:
		var x=143.+i*114.
		diamond(pt(x,98.5),3.73,gilt if g.eclipse_ready() else c(white,.78))
	if g.eclipse_ready() and not g.pad.enabled:
		if g.whale_ready():star(pt(491,98),10.+sin(st*5.)*3.,cream,.39*st)
		text_at(pt(511,107),g.controls.label(KEY_V)+"  月蚀"+("    /    "+g.controls.label(KEY_B)+"  鲸落圣咏" if g.whale_ready() else ""),18,cream)
	for i in (0 if g.pad.enabled else 6):
		var u=clampf(1.-[g.spell/g.relay.CAST_CD,g.vault_cd/g.moonstep.CD,g.relay.cooldown/g.relay.SOAR_CD,g.riposte.cooldown/g.riposte.CD,g.sea.cooldown[0]/g.sea.COOLDOWN[0],g.sea.cooldown[1]/g.sea.COOLDOWN[1]][i],.0,1.)
		if i==1 and g.moonstep.ready(g):u=minf(1.,g.moonstep.remaining(g)/(g.moonstep.CHAIN-g.moonstep.GATE))
		var drawing=i==5 and g.sea.id==1 and g.sea.release_start<.0 and g.sea.frame<=138.
		if drawing:u=g.sea.arch_power()
		var follow_ready=i==0 and (g.relay.armed(g) or g.relay.active())
		var a=pt(153.+i*91,135)
		draw_polyline(PackedVector2Array([a+pt(0,-13),a+pt(13,0),a+pt(0,13),a+pt(-13,0),a+pt(0,-13)]),c(cream,.58 if u==1. else .24),1.22,true)
		text_at(a+pt(0,5),"Ⅱ" if i==1 and g.moonstep.ready(g) else g.controls.label([KEY_L,KEY_U,KEY_O,KEY_I,KEY_Q,KEY_F][i],true),14,white if u>.98 or follow_ready else soft,1)
		var bar=white if i==3 and u>.98 and g.enemies[-1].can_counter() else ice
		if drawing:bar=Color("ffd991")
		line(a+pt(18,0),a+pt(64,0),c(ink,.74),4.)
		line(a+pt(18,0),a+pt(18+46*u,0),c(bar,.86),1.94)
		diamond(a+pt(64,0),3.,white if u==1. else ink)
	if not g.pad.enabled and (g.relay.armed(g) or g.relay.active()):
		var ready=g.relay.armed(g)
		var fraction=g.relay.remaining(g) if ready else 1.-g.relay.wave[2]/g.relay.FLIGHT
		var prompt=g.controls.label(KEY_L)+"   次元追斩    %.1f" % (ceilf(10.*fraction)*.1) if ready else g.controls.label(KEY_L)+"   瞬移"
		var length=182. if ready else 126.
		var tint=Color("ffe9af") if ready else Color("a0f3ff")
		var bar_origin=pt(140.,181.)
		tapers(bar_origin+pt(length*.47,-8.),length*1.26,36.,ink,.866)
		rule(bar_origin+pt(.0,9.),bar_origin+pt(length,9.),.51)
		text_at(bar_origin+pt(9.,.0),prompt,22,tint)
		line(bar_origin+pt(0.,9.),bar_origin+pt(length*fraction,9.),c(tint,.991),2.32)
		star(bar_origin+pt(length*fraction,9.),6.,tint,st*2.12)
	if g.mending:
		text_at(pt(709,141),("" if g.pad.enabled else g.controls.label(KEY_R)+"   ")+("恢复中" if ratio<1. else "生命已满"),19,Color("b2fff0"))
	elif g.air_link.aim_target(g) and not g.relay.armed(g):
		text_at(pt(709,141),("闪避追风" if g.pad.enabled else g.controls.label(KEY_SHIFT)+"   追风") if g.air_link.relays==0 else ("接续星芒" if g.pad.enabled else g.controls.label(KEY_L)+"   接续星芒"),19,ice)
	elif g.echo>.01:
		text_at(pt(709,141),"反击就绪",19,c(ice,smoothstep(.0,.28,g.echo)))
	elif g.act=="dash":text_at(pt(709,141),"普攻   蝶穿" if g.pad.enabled else g.controls.label(KEY_J)+"   蝶穿",19,ice)
	elif g.air_link.hover:
		for slot in 3:diamond(pt(622.+slot*22.,136.),5.,ice if slot<g.air_link.combo else c(cream,.27))
		text_at(pt(681,142),"空中连奏",17,cream)
	var sector=["潮  祷  之  厅","断  弦  回  廊","浮  灯  花  庭","失  时  钟  楼"][0 if g.x<9. else (1 if g.x<24.24 else (2 if g.x<38.5 else 3))]
	if g.chapter:sector=g.Yard.REGIONS[g.Yard.region(g.x)]
	if g.pad.enabled or g.pad.automatic:
		text_at(pt(960,82),sector,32,cream,1)
		for i in 5:diamond(pt(900+i*30,110),5.3,gilt if g.enemies[i].alive else ice)
	else:
		text_at(pt(1847,79),sector,25,white,2)
		rule(pt(1631,102),pt(1732,102),.38)
		for i in 5:diamond(pt(1745+i*24,102),4.28,gilt if g.enemies[i].alive else ice)
	if g.demo and not g.film and not g.qa:text_at(pt(1846,138),"演示中    F1   重玩",18,soft,2)
	if g.chain>=2 and g.flow>.0:
		text_at(pt(1807,304),str(g.chain),62,white,2)
		text_at(pt(1820,304),"连奏",21,cream)
		blade(1706,322,151.*g.flow/2.03,3.2,gilt)
	if g.air_link.accolade>.0:
		var fade=smoothstep(.0,.274,g.air_link.accolade)
		var high=g.air_link.display_count>=2
		var chime=1.-smoothstep(.0,.26,1.42-g.air_link.accolade)
		var tint=gilt if high else ice
		var y0=366.+8.*chime
		tapers(pt(1782,y0-7.),211.,39.,ink,.682*fade)
		star(pt(1723,y0-8.),6.4+4.*chime,c(tint,fade),st*1.41)
		text_at(pt(1848,y0),"空 中 双 杀" if high else "空 中 击 破",22,c(tint,fade),2)
	if g.life>.0:text_at(pt(960,167),g.message,24,c(cream,minf(1.,g.life*3.)),1)
	var boss=g.enemies[-1]
	if boss.born and boss.alive and not g.score.locked():
		boss_band(boss)


const PANEL_ROWS=["色调","视差","全屏显示"]
const PANEL_KEYS=[0,KEY_F5,KEY_F11]
const ROW_TOP=226.0
const ROW_STEP=139.0
const PAUSE_BUTTONS=[Rect2(310,839,242,68),Rect2(574,839,242,68),Rect2(838,839,242,68),Rect2(1102,839,242,68),Rect2(1366,839,242,68)]
const GATE_BUTTONS=[Rect2(670,584,270,76),Rect2(980,584,270,76)]
func click(v):
	if v.x<86. or v.x>594.:return
	var row=floori((v.y-ROW_TOP)/ROW_STEP)
	if row>=0 and row<PANEL_ROWS.size():
		g.selected=row
		if v.x>=306.:g.cycle_display(row,-1 if v.x<386. else 1)
	elif v.y>=695. and v.y<=749.:
		if v.x<=328.:g.defaults()
		elif v.x>=350.:g.save_look()
func pause_hit(v):
	for i in PAUSE_BUTTONS.size():
		if PAUSE_BUTTONS[i].has_point(v):return i
	return -1
func plaque(bounds,title,active=false,warn=false):
	var edge=Color("fbab91") if warn else gilt
	var center=bounds.get_center()
	draw_rect(bounds,c(edge,.224 if active else .066))
	draw_rect(bounds,c(edge,.83 if active else .39),false,1.6)
	if active:
		diamond(pt(bounds.position.x,center.y),6.,edge)
		diamond(pt(bounds.end.x,center.y),6.,edge)
	text_at(center+pt(0,8),title,22,cream if active else soft,1)
func accent(x0,x1,y):
	var mid=(x0+x1)*.5
	line(pt(x0,y),pt(mid-16,y),c(gilt,.42))
	line(pt(mid+16,y),pt(x1,y),c(gilt,.42))
	star(pt(mid,y),11.,gilt)
	diamond(pt(x0,y),3.,gilt)
	diamond(pt(x1,y),3.,gilt)


func screen_body():
	var values=g.display_values()
	for i in PANEL_ROWS.size():
		var cy=ROW_TOP+ROW_STEP*(i+.5)
		var active=g.selected==i
		if active:
			rect(86,cy-30,508,60,c(gilt,.115))
			diamond(pt(101,cy),5.6,gilt)
		text_at(pt(119,cy+8.),PANEL_ROWS[i],23,cream if active else soft)
		if i>0:text_at(pt(270,cy+7.),g.controls.label(PANEL_KEYS[i],true),20 if i==2 else 17,ice if i==2 else c(ice,.78),1)
		for sign1 in [-1.,1.]:
			var edge=pt(451+sign1*116,cy)
			var tint=cream if active else c(gilt,.7)
			line(edge,edge+pt(-sign1*8,-8),tint,2.)
			line(edge,edge+pt(-sign1*8,8),tint,2.)
		text_at(pt(451,cy+8.),values[i],23,gilt if active else cream,1)
	line(pt(96,675),pt(582,675),c(gilt,.31))
	plaque(Rect2(86,695,242,54),"Backspace   还原")
	plaque(Rect2(350,695,244,54),"Enter   保存",true)
	text_at(pt(340,794),g.saved_look if g.saved_look else "上下选项     左右切换     也可点击箭头",19,soft,1)
func gate_dialog():
	var box=Rect2(564,361,792,358)
	draw_rect(box.grow(8.),Color("05091566"))
	draw_rect(box,Color("0b1424f7"))
	draw_rect(box.grow(-8.),c(gilt,.61),false,1.4)
	text_at(pt(960,445),"返回第一关？" if g.chapter else "前往余烬庭院？",37,cream,1)
	accent(654.,1266.,485.)
	text_at(pt(960,541),"将从另一关起点开始，本关战斗进度会重置",23,soft,1)
	plaque(GATE_BUTTONS[0],"返回第一关" if g.chapter else "前往庭院",g.gate_button==0)
	plaque(GATE_BUTTONS[1],"取消",g.gate_button==1)

func pause_page():
	rect(0,0,1920,1080,c(ink,.72))
	if g.gate_button>=0:
		gate_dialog()
		return
	text_at(pt(960,182),"余 烬 庭 院" if g.chapter else "场景测试+boss战",49,cream,1)
	var version="V"+str(ProjectSettings.get_setting("application/config/version"))
	text_at(pt(960,238),""+" ".join(version.split("")),21,gilt,1)
	var list=[
		"A / D 或 ← →   奔跑        Alt   切换走跑        K   跳跃、二段跳",
		"J   普通攻击        Shift / 空格   化蝶闪避        闪避中按 J   蝶穿",
		"方向键 / WASD + L   八向星芒 3s，击杀刷新      再按 L 瞬移，命中后 1 秒内可追斩",
		"U   月返 · 二段回旋 %ds      O   绯月回落 %ds（← → 调整落点）" % [g.moonstep.CD,g.relay.SOAR_CD],
		"Q   星弧飞刃 6s       F   点射 / 长按蓄力 8s       V   月蚀（半条）    B   鲸落圣咏（满条）",
		"I   潜身挑击        首领亮白光时正面命中，可反制并使其瘫痪 2 秒",
		"按住 R   缓步恢复生命，松开或闪避中止",
		"F2   画面设置        %s   视差        设置中按 Insert 自定义按键"%g.controls.label(KEY_F5),
		"F1   重开本关        F12   隐藏界面        Esc   继续游戏"
	]
	if g.chapter:list[6]+="        Shift   解除击退或落地受身"
	for i in list.size():text_at(pt(960,298+i*54),list[i],25,cream,1)
	text_at(pt(960,811),"F11    "+("切回窗口" if g.is_fullscreen() else "全屏显示"),28,ice,1)
	plaque(PAUSE_BUTTONS[0],"继续游戏",g.pause_choice==0)
	plaque(PAUSE_BUTTONS[1],"画面设置",g.pause_choice==1)
	plaque(PAUSE_BUTTONS[2],"按键自定义",g.pause_choice==2)
	var dest="返回第一关" if g.chapter else "前往余烬庭院"
	var quit_game=g.exit_confirm and g.pause_choice==4
	plaque(PAUSE_BUTTONS[3],dest,g.pause_choice==3)
	var retry=OS.has_feature("web") or OS.has_feature("mobile") or g.pad.enabled
	var action=("确认重试" if quit_game else "重开本关") if retry else ("确认退出" if quit_game else "退出游戏")
	plaque(PAUSE_BUTTONS[4],action,g.pause_choice==4,quit_game)
	var tip="左右选择    Enter 确认    或直接点击"
	if quit_game:tip="重开本关会重置进度    Esc 取消" if retry else "再次确认将关闭游戏    Esc 取消"
	text_at(pt(960,951),tip,18,soft,1)
func sluice(t,a,b,c1,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c1,d,t))
func tapers(o,w,h,shade,a):
	var mid=o-pt(.0,h*.5)
	rect(mid.x-.651*w,mid.y,1.302*w,h,c(shade,a))
	for j in 36:
		var t=j/36.
		var soft_a=a*(1.-smoothstep(.0,1.,t))
		for s in [-1.,1.]:
			var dx=w*(.651+.349*t)
			var span=w*.349/36.
			rect(mid.x+dx*s-(span if s<0. else .0),mid.y,span+.25,h,c(shade,soft_a))
func score_title(t):
	var a=sluice(t,.476,.592,.774,.914)
	if a<.004:return
	var y=879+18.*(1.-a)
	tapers(pt(960,y-6),426.,86.,ink,.62*a)
	text_at(pt(960,y-13),"第 二 乐 章",19,c(gilt,a),1)
	text_at(pt(960,y+23),"灰 烬 之 誓" if g.chapter else "烬 羽   ·   逆 时 司 祭",32,c(cream,a),1)
	for d in [-1.,1.]:
		var start=pt(960+d*184.,y-4.)
		diamond(start,5.,c(cream,a))
		line(start,start+pt(d*124.*a,0.),c(gilt,.88*a),1.19)
		star(start+pt(d*126.*a,0.),9.*a,c(ice,.878*a))
func flourish(t):
	var elapsed=t*g.duration["bloom"]
	var fade=sluice(elapsed,.0,.531,2.886,3.296)
	t=elapsed/g.Aria.OPENING
	var h=61.*fade
	if h>1.:
		rect(0.,0.,1920.,h,c(ink,.897))
		rect(0.,1080.-h,1920.,h,c(ink,.897))
		line(pt(.0,h),pt(1920.,h),c(cream,.382*fade))
		line(pt(.0,1080.-h),pt(1920.,1080.-h),c(cream,.382*fade))
	var a=sluice(t,.097,.186,.338,.43)
	if a>.001:
		var o=pt(163.-58.*(1.-a),816.)
		tapers(o+pt(129,-11),317.,126.,ink,.604*a)
		for i in 2:
			var q=o+pt(1.,i*66.-46.)
			line(q,q+pt(252.*a,.0),c(gilt,.69*a),1.211)
			diamond(q,4.46,c(cream,a))
		text_at(o+pt(19,4),"月 蚀    静 海",40,c(cream,a))
		text_at(o+pt(19,49),"M A R E    S I L E N T I I",15,c(Color.WHITE,a))
	var k=sluice(t,.436,.487,.514,.574)
	if k>.012:
		for s in [-1.,1.]:
			var p=pt(960.+s*843.*k,540)
			for j in 5:
				var shift=pt(-s*(j*24.+64.),102.+33.*j)
				line(p+shift,p+shift+pt(s*186.,-153.),c(ice,.639*k*(1.-.167*j)),1.42)
# A single dial for the phase, with a delayed damage register and a
# separate break meter. All colours are in the HUD's native 1920 x 1080 space.
var engraving
var title_shadow
func prepare_engraving():
	if engraving==null:
		engraving=SystemFont.new()
		engraving.font_names=["SimSun","Songti SC","Noto Serif CJK SC","Microsoft YaHei"]
		engraving.font_weight=600
		if OS.has_feature("web") or OS.has_feature("mobile"):engraving=lettering.FACE
	if title_shadow==null:
		var field=Gradient.new()
		field.offsets=PackedFloat32Array([.0,.21,.46,.73,1.])
		field.colors=PackedColorArray([c(ink,.84),c(ink,.769),c(ink,.468),c(ink,.124),c(ink,.0)])
		title_shadow=GradientTexture2D.new()
		title_shadow.width=384;title_shadow.height=96
		title_shadow.gradient=field
		title_shadow.fill=GradientTexture2D.FILL_RADIAL
		title_shadow.fill_from=pt(.5,.5)
		title_shadow.fill_to=pt(1.,.5)
var face_id=-1
var dial_phase=0
var held_ratio=1.
var last_ratio=1.
var wound_at=-5.
var etched_at=.0
func gradient_quad(a,b,d,e,ca,cb,cd,ce):
	draw_polygon(PackedVector2Array([a,b,d,e]),PackedColorArray([ca,cb,cd,ce]))
func edge_flare(o,v,r,tint):
	var n=pt(-v.y,v.x).normalized()*r
	draw_polygon(PackedVector2Array([o-n,o+v,o+n,o]),PackedColorArray([c(tint,.0),c(tint,.0),c(tint,.0),tint]))
func dial_leaf(o,tip,arch,n,tint,strength):
	var p=o
	var q=o
	for i in range(1,15):
		var u=i/14.
		var y=sin(PI*u)
		var a=o+tip*u+pt(.0,arch*y)
		var b=a+pt(.0,n*pow(maxf(.0,y),1.7))
		var h=strength*(1.-u*.78)
		gradient_quad(p,a,b,q,c(tint,.61*h),c(tint,.67*h),c(tint,.11*h),c(tint,.18*h))
		line(p,a,c(tint,.88*strength),1.08)
		p=a;q=b
func wing_end(o,s,metal,stone,hot):
	for i in 2:
		var side=2*i-1
		dial_leaf(o+pt(17.*s,side*4.),pt(s*67.,side*24.),-side*5.31,side*7.81,metal,.876)
		dial_leaf(o+pt(19.*s,side*3.),pt(s*49.,side*9.),-side*2.67,side*4.3,metal,.697)
		dial_leaf(o+pt(12.*s,side*15.),pt(34.*s,side*11.),side*1.83,-side*2.16,metal,.714)
		diamond(o+pt(51.*s,side*27.),1.86,c(metal,.901))
	edge_flare(o+pt(19.*s,.0),pt(97.*s,.0),2.03,c(metal,.932))
	line(o+pt(18.*s,.0),o+pt(82.*s,.0),c(metal,.714))
	star(o+pt(42.*s,.0),6.65,c(hot,.951))
	diamond(o+pt(88.*s,.0),2.57,metal)
	draw_circle(o,23.6,Color("0f1625"),true,-1.,true)
	circ(o,22.,c(metal,.494),1.33)
	circ(o,19.05,metal,1.17)
	for j in 4:
		draw_arc(o,25.5,j*PI*.5+.273,(j+1)*PI*.5-.273,18,c(metal,.767),1.17,true)
		diamond(o+Vector2.UP.rotated(j*PI*.5)*25.,3.07,metal)
	diamond(o,19.,metal)
	diamond(o,16.62,Color("141825"))
	diamond(o,13.26,stone)
	var a=o+pt(0,-11.)
	var b=o-pt(9,0)
	var d=o+pt(0,11.)
	var e=o+pt(9,0)
	gradient_quad(a,b,d,e,hot,c(stone,.44),Color("211933"),stone)
	star(o,8.93,hot,0.)
	star(o,5.12,Color.WHITE,.57)
func boss_band(b):
	var late=b.phase==2
	var tint=Color("ecbca5" if late else "dcbf88")
	var gem=Color("da3957" if late else "4c9fca")
	var light=Color("fff9ed" if late else "f9fcff")
	var glass=Color("ffc4b2" if late else "b9e3f6")
	var shade=Color("141224" if late else "0b1626")
	var fire=Color("fe804c" if late else "e4926b")
	var k=clampf(b.hp*1./b.maximum,.0,1.)
	var z=clampf(b.resolve*1./b.stun_cap,.0,1.)
	if b.stun>.0:z=clampf(b.stun/(g.riposte.STUN if b.collapsed else 1.136),.0,1.)
	if face_id!=b.get_instance_id() or dial_phase!=b.phase or g.wall<etched_at:
		face_id=b.get_instance_id();dial_phase=b.phase;last_ratio=k;held_ratio=k;wound_at=-5.;etched_at=g.wall
	if k<last_ratio-.0001:
		held_ratio=maxf(held_ratio,last_ratio)
		wound_at=g.wall
	var delta=clampf(g.wall-etched_at,.0,.062)
	var age=g.wall-wound_at
	etched_at=g.wall;last_ratio=k
	if age>.172:held_ratio=move_toward(held_ratio,k,delta*(.181+2.25*(held_ratio-k)))
	held_ratio=maxf(k,held_ratio)
	var ember=1.-smoothstep(.014,.491,age)
	
	for s in [-1,1]:
		var o=pt(960,1001)
		var u=pt(777*s,0)
		var v=pt(0,114)
		var a=Color("060f21")
		gradient_quad(o-v,o+u-v,o+u,o,c(a,.0),c(a,.0),c(a,.0),c(a,.814))
		gradient_quad(o,o+u,o+u+v,o+v,c(a,.814),c(a,.0),c(a,.0),c(a,.54))
	prepare_engraving()
	var title="逆时司祭" if late else "残翼司祭"
	if g.chapter:title="灰烬之誓"
	var show_name=1. if g.prelude.time<.0 or late else smoothstep(2.79,3.37,g.prelude.time-float(g.chapter))
	for j in 4:
		var o=pt(960.+(j-1.5)*39.-15.,956.)
		var a=title.substr(j,1)
		draw_string_outline(engraving,o,a,HORIZONTAL_ALIGNMENT_LEFT,-1,30,5,c(ink,.814*show_name))
		draw_string(engraving,o,a,HORIZONTAL_ALIGNMENT_LEFT,-1,30,c(light,show_name))
	for s in [-1,1]:
		var o=pt(960.+s*106.,945.)
		edge_flare(o,pt(187.*s,0.),1.63,tint)
		dial_leaf(o+pt(17.*s,2.),pt(67.*s,-8.),-.21,-3.01,tint,.817)
		dial_leaf(o+pt(29.*s,3.),pt(48.*s,4.),.71,2.34,tint,.619)
		star(o,6.51,tint)
		diamond(o+pt(11.*s,0.),2.16,glass)
		diamond(o+pt(97.*s,-8.),1.92,tint)
	var w=708. if g.pad.enabled else 876.
	var x=960.-w*.5
	var y=984.
	var front=x+w*k
	# Enamel, bevel, two-part moonlight fill and a narrow warm hit tail.
	rect(x-2,y-12,w+4,24,c(Color("060b14"),.94))
	rect(x,y-7,w,14,c(Color("283344"),.876))
	for side in [-1,1]:
		var v=y+side*10.5
		line(pt(x,v),pt(x+w,v),c(tint,.695),1.14)
		for j in [-1,1]:
			var h=pt(960.+j*(w*.5-25.),v)
			line(h,h+pt(-j*71.,0),tint,1.33)
			line(h,h+pt(24.*j,side*5.),c(tint,.811),1.32)
	if (held_ratio-k)*w>.125:
		var end=x+held_ratio*w
		gradient_quad(pt(front,y-7),pt(end,y-7),pt(end,y+7),pt(front,y+7),fire,fire,Color("71304a"),gem)
	if k>.0:
		var pale=glass.lerp(light,.78)
		var dark=Color("c56869" if late else "739eba")
		gradient_quad(pt(x,y-7),pt(front,y-7),pt(front,y+1),pt(x,y+1),pale,light,glass,glass.lerp(light,.65))
		gradient_quad(pt(x,y+1),pt(front,y+1),pt(front,y+7),pt(x,y+7),glass.lerp(light,.65),glass,dark.lerp(light,.12),glass)
		line(pt(x,y-5),pt(front,y-5),light,1.41)
		if k<.992:
			for side in [-1,1]:
				edge_flare(pt(front,y),pt(-45.-31.*ember,side*3.),6.,c(light,.733))
			line(pt(front,y-7),pt(front,y+7),Color.WHITE,2.02)
			for d in [14.,9.,4.]:
				star(pt(front,y),d*(.51+ember),c(light,.31+.57*ember))
	for i in [1,2,3]:
		var xx=x+i*w*.25
		for side in [-1,1]:
			var m=pt(xx,y+side*10.)
			draw_colored_polygon(PackedVector2Array([m-pt(3.,0),m+pt(3.,0),m-pt(0,side*5.2)]),tint)
			diamond(m-pt(.0,side*2.57),1.7,shade)
	
	var base=y+17.
	var op=ice if b.stun>.0 else tint
	rect(x+36,base-1,w-72,6,c(ink,.947))
	line(pt(x+36.,base+2),pt(x+w-36,base+2),c(glass,.176),2.43)
	if z>.001:
		var end=x+36.+z*(w-72.)
		gradient_quad(pt(x+36.,base),pt(end,base),pt(end,base+4),pt(x+36.,base+4),op,light,op,c(op,.61))
		star(pt(end,base+2.),5.,op)
	for s in [-1.,1.]:
		var x1=960.+s*(w*.5-32.)
		diamond(pt(x1,base+2.),3.3,c(op,.754))
		var o=pt(960.+s*(w*.5+16.),y)
		wing_end(o,s,tint,gem,light)
		if s<0:
			draw_circle(o,16.88,shade,true,-1.,true)
			var letters="II" if late else "I"
			var wide=engraving.get_string_size(letters,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
			draw_string(engraving,o+pt(-.5*wide,8.),letters,HORIZONTAL_ALIGNMENT_LEFT,-1,22,light)
		else:
			var av=st*(-.533 if late else .263)
			for j in 12:
				var a=av+j*TAU/12.
				var d1=pt(cos(a),sin(a))
				line(o+d1*16.12,o+d1*18.41,c(tint,.805),1.17)
	var word="J  挥击反射羽弹   ·   Shift  化蝶避袭"
	if b.collapsed and b.stun>.0:word="断奏   ·   反制成功，趁隙追击"
	elif b.stun>.0:word="破势   ·   趁隙追击"
	elif g.chapter:word=b.advice(g)
	elif b.can_counter() and g.riposte.cooldown<=.0:word="白光   ·   面向司祭    I  断奏     /     Shift  化蝶闪避"
	elif b.state=="chant":
		if b.mode==5:
			word="悬钟   ·   J  击回钟摆    /    跳跃越过" if g.bells.reflected<.0 else "逆钟   ·   钟芯即将破裂"
		elif b.timer<1.371:word="回刻   ·   移动，引开三道残像"
		elif b.timer<2.651:word="逆时   ·   残像倒序引爆"
		else:word="落钟   ·   Shift  化蝶闪避    →    J  反击"
	elif b.state in ["wind","sweep","fall","dive"]:
		word=["掠影   ·   Shift  化蝶穿过俯冲","绯羽   ·   J  挥返","钟鸣   ·   横移避开羽柱","焚潮   ·   跳起越过波峰","羽落   ·   闪避落羽"][b.mode]
	if g.pad.enabled:word=word.replace("Shift / 空格","闪避").replace("Shift","闪避").replace("J  ","普攻  ").replace("I  ","反制  ").replace("闪避  化蝶闪避","化蝶闪避")
	else:word=g.controls.tip(word)
	text_at(pt(960,1046),word,23 if g.pad.enabled else 20,ice if b.stun>.0 else c(light,.894),1)
# Arrival and farewell share the same unboxed lettering. The line unfolds
# first. A short stagger keeps four glyphs legible throughout the fade.
func inscription(title,age,center_y,alpha,large):
	if alpha<=.001:return
	var ink_white=Color("fffefb")
	var sz=65 if large else 52
	var spacing=sz*(1.66-.22*smoothstep(.0,1.46,age))
	var y=roundf(center_y+12.*(1.-smoothstep(.0,1.327,age)))
	var a=smoothstep(.0,.794,age)*alpha
	prepare_engraving()
	var span=1192. if large else 992.
	draw_texture_rect(title_shadow,Rect2(960.-span*.5,y-.35*sz-span*.122,span,span*.244),false,c(Color.WHITE,a*.844))
	var reach=(248. if large else 196.)*smoothstep(.0,1.036,age)
	var offset=sz*1.93
	if reach>1.:
		for d in [-1.,1.]:
			var p=pt(960.+d*offset,y-.37*sz)
			var tip=p+pt(reach*d,0.)
			line(p,tip,c(ink,.38*a),3.2)
			line(p,tip,c(ink_white,.817*a),1.31)
			star(p,7.65*a,c(ink_white,.921*a))
			for j in [0.,1.]:
				var dot=p if j==.0 else tip
				diamond(dot,5.4-j*2.,c(ink,.36*a))
				diamond(dot,4.4-j*1.76,c(ink_white,.89*a))
			line(tip+pt(d*11.,.0),tip+pt(d*29.,.0),c(ink_white,.42*a),1.)
	for i in title.length():
		var h=smoothstep(.0,1.067,age-.076*i)
		if h<=.001:continue
		var base=pt(roundf(960.+(i-(title.length()-1.)*.5)*spacing-sz*.5),roundf(y+(1.-h)*5.))
		var letter=title.substr(i,1)
		draw_string_outline(engraving,base+pt(0.,2.),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,9,c(ink,h*alpha*.18))
		draw_string_outline(engraving,base,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,c(ink,h*alpha*.55))
		draw_string(engraving,base,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c(ink_white,h*alpha))
func quiet_end(age):
	var fade=1.-smoothstep(.59,g.AFTERGLOW,g.win_time)
	var strength=smoothstep(.0,1.269,age)*fade
	rect(0.,0.,1920.,1080.,c(ink,.285*strength))
	inscription("余烬归尘" if g.chapter else "钟声渐歇",age,322.,fade,true)
	var reveal=smoothstep(.48,1.15,age)
	g.records.draw_card(self,pt(960,292.+277.*fade+(1.-reveal)*19.),g.records.result,reveal)
func celebration(o,a,p):
	var k=1.-pow(1.-p,4.)
	var r=48.*(.81+.19*k)
	draw_circle(o,r*1.139,c(ink,.845*a))
	for s in [-1.,1.]:
		for j in 6:
			var d=j/5.
			var tail=o+pt(s*(34.+8.*d),-8.+34.*d)
			var tip=o+pt(s*(47.+(132.-69.*d)*k),(-54.+94.*d)*k)
			var lobe=tail.lerp(tip,.533)+pt(s*21.,12.1-d*9.)
			draw_colored_polygon(PackedVector2Array([tail,lobe,tip,tail.lerp(tip,.682)-pt(2.*s,3.3)]),c(gilt,(.87-.115*j)*a))
			line(tail,tip,c(cream,.91*a),1.112)
		line(o+pt(s*202.,.0),o+pt(s*(206.+257.*k),.0),c(gilt,.691*a),1.18)
		diamond(o+pt(s*201.,0.),5.,c(cream,a))
		star(o+pt(s*(206.+257.*k),0.),9.91,c(ice,a))
	circ(o,r,c(gilt,a),1.62)
	circ(o,r-5.,c(cream,.324*a),1.)
	for i in 24:
		var ray=Vector2.RIGHT.rotated(i*TAU/24.+.155*st)
		line(o+ray*(r+3.),o+ray*(r+(11. if i%3==0 else 6.)),c(cream,.761*a),1.13)
	draw_circle(o,r*.604,c(cream,a))
	draw_circle(o+pt(11.,-6.),r*.536,c(ink,a))
	star(o+pt(10.,-5.),13.,c(ice,a),.241)
	for d in [-1.,1.]:
		var pos=o+pt(0.,d*(r+11.))
		diamond(pos,7.94,c(cream,a));diamond(pos,3.4,c(gilt,a))
func defeat():
	var t=maxf(.0,g.elapsed-1.81)
	var a=smoothstep(.0,.429,t)
	if a<=.015:return
	var open1=smoothstep(.013,.818,t)
	var s=smoothstep(.21,.71,t)
	var y=415.+36.*(1.-s)-13.*sin(s*PI)
	var tint=Color("f7ba9e")
	rect(.0,.0,1920.,1080.,c(ink,.211*a))
	tapers(pt(960,y+11.),682.,342.,ink,.827*a)
	tapers(pt(960,y+14.),782.,289.,ink,.276*a)
	celebration(pt(960,y-153.),a,open1)
	for d in [-1.,1.]:
		line(pt(960.+d*423.*open1,y-72.),pt(960.+d*453.*open1,y+116.),c(gilt,.39*s),1.1)
		diamond(pt(960.+d*423.*open1,y-71.),4.8,c(tint,s))
		diamond(pt(960.+d*453.*open1,y+116.),4.8,c(tint,s))
	var title="潮  声  渐  远"
	text_at(pt(960,y-48.),"E C H O",18,c(gilt,s),1)
	text_at(pt(960,y+26.),title,62,c(tint,s),1)
	var k=smoothstep(.426,.897,t)
	for d in [-1.,1.]:
		line(pt(960.+d*21.,y+59.),pt(960.+d*382.*k,y+59.),c(gilt,.712*k),1.24)
	star(pt(960.,y+59.),10.8,c(tint,k))
	var stat=g.records.stat_values({"seconds":g.records.seconds,"counters":g.riposte.count,"perfect":g.perfects})
	for i in stat.size():
		var fade=smoothstep(.39+.09*i,.74+.09*i,t)
		var o=pt(960.+(i-1.)*243.,y+116.+(1.-fade)*17.)
		text_at(o,stat[i],31,c(Color.WHITE,fade),1)
		text_at(o+pt(.0,36.),["用时","反制","完美闪避"][i],23,c(soft,fade),1)
	if g.pad.enabled:return
	var show=smoothstep(.764,1.21,t)
	var p=pt(960,y+223.)
	tapers(p-pt(.0,8.),358.,52.,ink,.84*show)
	text_at(p,g.controls.label(KEY_F1)+"   重新挑战         Esc   暂停菜单",21,c(tint,show),1)
