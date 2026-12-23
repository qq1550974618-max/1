extends Node

# Fixed V5.12 mix and live playback.
const Selection=preload("res://scripts/chosen_mix.gd")
const ARCH=preload("res://scripts/archive.gd").BANKS
const EARLY={"silk1":"pleat","silk2":"pleat","silk3":"pleat","tine1":"hit","tine2":"hit","tine3":"hit","needle":"cut","ivory":"bell","hand":"hit","resolve":"counter","unseal":"crash","feather":"hit","returning":"hit","vault_up":"hit","vault_back":"hit","drive":"hit","diving":"crash","burst_hit":"crash","settle":"step"}
const KEN={"silk1":"swish1","silk2":"swish2","silk3":"swish3","tine1":"impact1","tine2":"impact2","tine3":"impact3","needle":"thrust","ivory":"signal","hand":"impact1","resolve":"parry","unseal":"fracture","feather":"pierce","returning":"pierce","vault_up":"smash","vault_back":"smash","drive":"smash","diving":"smash","burst_hit":"smash"}
# Dry contact is chosen by hitbox and beat. Cast audio keeps its existing mix.
const CONTACT_ONLY=["palm","bolt","break","echo"]
const J_HITS=["j_cut","j_rise","j_turn","j_cut","j_finish"]
const CONTACT={
	"cut":[J_HITS[0]],"rise":[J_HITS[1]],"spin":[J_HITS[2],J_HITS[3],J_HITS[4]],
	"pass":["hit_pass"],"bolt":["hit_bolt"],"rift":["hit_slit","hit_nick","hit_through"],
	"vault":["hit_wheel"],"soar":["hit_lift","hit_foil","hit_tip","hit_ground"],
	"riposte":["hit_palm"],"swirl":["hit_dawn","hit_tide","hit_crest"],"bloom":["hit_fall"],
	"echo":["hit_echo"],"reflect":["hit_turn"],"break":["hit_guard"]
}
func contact_clip(source,index):
	var row=CONTACT.get(source,CONTACT["break"])
	return row[clampi(index,0,row.size()-1)]
func preload_contacts(g):
	for row in CONTACT.values():
		for key in row:
			if not g.sfx.has(key):g.sfx[key]=load("res://audio/"+key+".wav")
const master=Selection.MASTER
const chosen=Selection.CHOSEN
const trims=Selection.TRIMS
var clips={}
var buses={}

func clip_key(b,n):
	if n in J_HITS or n.begins_with("hit_"):return n
	if n=="airfoil":return "oath/airfoil"
	if b=="box" and n=="settle":return ARCH[b][n]
	var key=KEN.get(n,n) if b=="impact" else EARLY.get(n,n)
	return ARCH[b][key]
func pick(event):return chosen["back" if event=="up" else event]
func values(event):
	return trims.get(("back" if event=="up" else event)+"."+pick(event),[100,0,100])
func _clip(g,key):
	if key in g.sfx:return g.sfx[key]
	if not key in clips:clips[key]=load("res://audio/"+key+".wav")
	return clips[key]

# Time comes from the stream clock. A compensating short FFT on an independent
# bus restores pitch. Unity remains a dry, latency-free path.
func channel(semitones,speed):
	var ratio=pow(2.,semitones/12.)/speed
	if absf(ratio-1.)<.00001:return &"Master"
	var id="FX_%d_%d"%[semitones,roundi(speed*100.)]
	if not buses.has(id):
		AudioServer.add_bus()
		var i=AudioServer.bus_count-1
		AudioServer.set_bus_name(i,id)
		AudioServer.set_bus_send(i,&"Master")
		buses[id]=0.
	if not is_equal_approx(buses[id],ratio):
		var idx=AudioServer.get_bus_index(id)
		if AudioServer.get_bus_effect_count(idx)>0:AudioServer.remove_bus_effect(idx,0)
		if not is_equal_approx(ratio,1.):
			var shifter=AudioEffectPitchShift.new()
			shifter.fft_size=AudioEffectPitchShift.FFT_SIZE_512
			shifter.oversampling=4
			shifter.pitch_scale=ratio
			AudioServer.add_bus_effect(idx,shifter)
		buses[id]=ratio
	return StringName(id)
const SOAR_GAIN=1.30
func voice(g,event,n,db,pitch,b="",t=[]):
	if g.muted:return null
	if b=="":b=pick(event)
	if t.is_empty():t=values(event)
	if master==0 or t[0]==0:return null
	# Keep the attack's volume trim, but keep its pitch shifter off the dry transient.
	var impact=n in J_HITS or n.begins_with("hit_")
	var speed=1. if impact else t[2]/100.
	var a=AudioStreamPlayer.new()
	a.stream=_clip(g,clip_key(b,n))
	a.bus=&"Master" if impact else channel(t[1],speed)
	var gain=SOAR_GAIN if event in ["soar","fall"] else 1.
	a.volume_db=db-1.5+linear_to_db(t[0]*master*.0001*gain)
	var base=1. if impact else g.blows.tune(n,pitch)
	if not impact and b=="old":
		base={"silk1":1.25,"silk2":1.057,"silk3":.931}.get(n,base)
	a.pitch_scale=base*speed
	a.set_meta("event",event)
	g.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()
	return a
func parry(g):
	return voice(g,"parry","resolve",-3.4,1.)
# V5.10 / V5.11 used this dry clip for a normal touchdown. U and
# knockdowns share the name "settle" but retain their own release mix.
func landing(g,pitch=1.):
	return voice(g,"settle","settle",-8.,pitch,"box",[100,0,100])
func free_bus(id):
	if not buses.has(id):return
	var i=AudioServer.get_bus_index(id)
	if i>0:AudioServer.remove_bus(i)
	buses.erase(id)
func shutdown():
	for b in buses.keys():free_bus(b)
	clips.clear()
func _exit_tree():
	shutdown()
func tick(g):
	if buses.size()>6 and g.f%60==0:
		var active={}
		for a in g.get_children():
			if a is AudioStreamPlayer:active[String(a.bus)]=true
		for id in buses.keys():
			if not active.has(id):free_bus(id)
