extends RefCounted
# The clock centre is at x=49 on a deep plane. The landing point is measured
# on the floor in front of it, so it stays put as the camera pulls away.
const MARK=52.21
const FLOOR=1.691
const WAKE=43.29
const CONTACT=.775
const LENGTH=1.278
var time=-1.
var ended=false
var struck=false
var focus=0.
var count=0
var land=Vector3(MARK,0.,-.67)
func reset():
	time=-1.;focus=.0;ended=false;struck=false;count=0
func active():return not ended and time>=.0
func revealed(e):
	return not e.boss or ended or time>.034 or e.born>.0 or e.phase>1
func ready(e):
	return not e.boss or ended or struck or e.born>.0 or e.phase>1
func skip(e):
	ended=true;struck=true;focus=.0
	e.visible=e.alive
	e.root.position=Vector3.ZERO;e.vanishing=.0;e.fracture=.0
func tick(g,e,dt):
	if g.chapter:return e.entrance(g,self,dt)
	if ended:
		if time>=.0 and time<3.42:time+=dt
		return false
	if e.phase!=1 or not e.alive or e.state!="sleep" or e.born>.0:
		skip(e)
		return false
	if time<.0:
		if g.x<WAKE:return true
		g.gate_closed=true
		time=.0;count+=1
		g.sound("ratchet",-16.,.796,"entry")
		g.sound("bell",-12.,.73,"entry")
		g.trail.motes.burst(land+Vector3.UP*3.,1,Vector3.DOWN,44,.827,.728)
	var prev=time
	time+=dt
	var fall=smoothstep(.086,CONTACT,time)
	var rebound=smoothstep(CONTACT,.884,time)*(1.-smoothstep(.884,1.157,time))
	var fold=1.-smoothstep(.311,.884,time)
	focus=smoothstep(.0,.409,time)*(1.-smoothstep(.977,LENGTH+.42,time))
	e.position=Vector3(MARK,FLOOR+2.162*(1.-fall)-.191*rebound,-.988-1.49*(1.-fall))
	e.vanishing=1.-smoothstep(.041,.482,time)
	e.fracture=.413*fold
	e.spread=lerpf(-.947,.746,smoothstep(.212,.873,time))*(1.-smoothstep(.903,LENGTH,time))
	e.animate(g.clock,dt)
	e.root.rotation.x+=.184*fold
	e.root.rotation.y=-.423+1.368*fold
	e.mask.rotation.x+=.672*fold-.117*rebound
	e.dial.rotation.z+=fold*PI*.96
	for i in 2:
		var side=2*i-1
		var spread=e.wings[i][0]
		spread.rotation.z+=side*(.794*fold+.181*rebound)
		spread.rotation.y+=side*fold*.531
		e.gloves[i][0].rotation.z+=side*(.836*fold+.273*rebound)
	if time>=.391 and prev<.391:g.sound("wingbeat",-7.,.865,"entry")
	if time>=CONTACT and not struck:
		struck=true
		g.sound("chain",-12.,.831,"entry");g.sound("step",-9.,.694,"entry")
		g.hall.ripple(MARK,-.69)
		g.hall.gust=Vector4(MARK,.72,1.69,-1.)
		g.shake=maxf(g.shake,.038)
		g.tides.hit(g,land,"ffd69c",.611,3.109,.413)
		g.trail.rime.break_water(land,Vector3.LEFT,.0,63,g.trail.time)
		g.trail.motes.burst(land,2,Vector3.UP,58,1.13,.796)
	if time>=LENGTH:
		ended=true
		e.born=1.
		e.switch_state("seek")
		g.combat=1.
	return true
func director(g,cam,dt):
	if ended:focus=move_toward(focus,.0,2.23*dt)
	if focus<=0. or g.score.locked() or g.act=="bloom":return
	if g.chapter:
		var knight=g.enemies[-1]
		knight.rite.enter_lens(g,knight,cam,self)
		return
	var tx=clampf(49.68,g.x-5.1,g.x+6.66)
	var close=Vector3(tx,3.561+.39*(1.-smoothstep(.226,.831,time)),18.41)
	cam.position=cam.position.lerp(close,focus)
func rays(n):
	if not active():return
	var f=n.gate(time,.0,.255,.786,1.267)
	var c=land+Vector3.UP*.071
	var open=smoothstep(.0,.631,time)
	n.aureole(c,Basis(Vector3.RIGHT,PI*.5),.25+2.16*open,time*1.284,f*.455,n.softgold)
	var ripple=smoothstep(.693,1.276,time)
	if ripple>.0:n.aureole(c,Basis(Vector3.RIGHT,PI*.5),.13+3.52*ripple,-time*.78,(1.-ripple)*.384,n.milk)
	for i in 23:
		var p=n.rand01(.772*i+.271)
		var a=TAU*i/23.+.839*time
		var r=(.733+p*1.753)*open
		var v=Vector3(cos(a),0.,sin(a))
		var t=clampf((time-.313*p)*1.193,0.,1.)
		var pt=c+v*r+Vector3.UP*(4.563-4.52*t*t)
		n.falling(pt,Vector3(sin(a),-1.,-cos(a)),.079+p*.084,f*.73,n.softgold.lerp(n.wine,p*.944),a+time*3.59)
		n.bead(c+v*r,.043,n.softgold,.733*f,a)
