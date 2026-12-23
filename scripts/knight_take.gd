extends RefCounted
# The court knight is the only user of this take. Cut offsets are real seconds
# into each WAV. An accelerated boss still plays the original transients at 1x.
const CUES={
	"stride_a":[.049,3.], "stride_b":[.078,5.], "shoulder":[.026,2.],
	"level":[.146,-1.],
	"reverse":[.178,-1.], "finish":[.139,-3.5],
	"wheel":[.124,8.], "plunge":[.084,-4.],
	"vault_lift":[0.171,-1],
	"vault_cast":[0.17,-2],
	"vault_fall":[0.209,-2],
	"vault_land":[0.219,-2.5],
	"vault_free":[0.12,0],
	"vault_edge":[0.176,-1.2],
	"seize":[0.177,2],
	"threshold":[0.32,0],
	"sabatons":[0.096,0.1],
	"temper":[0.137,0.4],
	"kindle":[0.58,-1.6],
	"brand":[0.122,-2.7]
}
const LABELS={
	"knight_stride_a":"灰烬之誓 · 起步", "knight_stride_b":"灰烬之誓 · 蹬地",
	"knight_shoulder":"灰烬之誓 · 冲肩", "knight_level":"灰烬之誓 · 横扫",
	"knight_reverse":"灰烬之誓 · 反手挥剑", "knight_finish":"灰烬之誓 · 焚誓挥剑",
	"knight_wheel":"灰烬之誓 · 单圈回旋", "knight_plunge":"灰烬之誓 · 插地爆发",
	"knight_vault_lift":"灰烬之誓 · 落锋 · 腾跃",
	"knight_vault_cast":"灰烬之誓 · 离手",
	"knight_vault_fall":"灰烬之誓 · 贯地",
	"knight_vault_land":"灰烬之誓 · 落足",
	"knight_vault_free":"灰烬之誓 · 抽刃",
	"knight_vault_edge":"灰烬之誓 · 回斩",
	"knight_seize":"灰烬之誓 · 握柄",
	"knight_threshold":"灰烬之誓 · 临庭",
	"knight_sabatons":"灰烬之誓 · 踏石",
	"knight_temper":"灰烬之誓 · 甲鸣",
	"knight_kindle":"灰烬之誓 · 蓄火",
	"knight_brand":"灰烬之誓 · 焚誓"
}
var clips={}
var played={}
static func sample(key):
	return load("res://audio/knight/"+key+".wav")
func setup():
	for key in CUES:
		var clip=sample(key)
		assert(clip is AudioStreamWAV and clip.loop_mode==AudioStreamWAV.LOOP_DISABLED)
		clips[key]=clip
func begin():
	played.clear()
func once(g,key):
	if played.has(key):return
	played[key]=g.clock
	play_clip(g,g,key,clips[key])
static func play_clip(g,parent,key,clip):
	if g.muted or g.desk.master<=0:return
	var a=AudioStreamPlayer.new()
	a.stream=clip
	a.pitch_scale=1.
	a.volume_db=CUES[key][1]+linear_to_db(g.desk.master*.01)
	a.set_meta("event","knight_"+key)
	parent.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()

func on_beat(g,e,key,beat):
	# The sample's audible lead-in stays in real seconds while the pose
	# clock is retimed. Keep the transient on the blade's contact frame.
	var rate=e.wind_speed if e.state=="wind" else e.swing_speed
	if e.timer>=beat-CUES[key][0]*rate:once(g,key)
func strides(g,e,length):
	# Both sprints use the same travel curve. Invert it for footfall times.
	for f in [[.127,"stride_a"],[.509,"stride_b"]]:
		if played.has(f[1]):continue
		var a=.0;var b=1.
		for j in 14:
			var t=(a+b)*.5
			if e.drive(t,.533,.46,.437)<f[0]:a=t
			else:b=t
		on_beat(g,e,f[1],(a+b)*.5*length)

func wind(g,e):
	if e.mode==e.PLUNGE:on_beat(g,e,"wheel",.463)
	elif e.mode==e.THROW:on_beat(g,e,"vault_lift",e.wind_time)
func attack(g,e):
	var length=e.action_time
	match e.mode:
		0:on_beat(g,e,"level",e.cue_time(.447))
		2:on_beat(g,e,"reverse",e.cue_time(.382))
		4:
			strides(g,e,length)
			on_beat(g,e,"shoulder",e.cue_time(.878))
		5:on_beat(g,e,"plunge",.088*length)
		6:
			on_beat(g,e,"vault_cast",e.dive.LET_GO*length)
			on_beat(g,e,"vault_fall",e.dive.PIERCING*length)
			on_beat(g,e,"vault_land",e.dive.LAND*length)
			on_beat(g,e,"vault_free",e.dive.DRAW*length)
			on_beat(g,e,"vault_edge",.903*length)
