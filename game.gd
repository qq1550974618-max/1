extends Node3D
const F=preload("res://scripts/forge.gd")
const Nave=preload("res://scripts/nave.gd")
const Aria=preload("res://scripts/aria.gd")
var aria=Aria.new()
var prelude=preload("res://scripts/arrival.gd").new()
var takeoff_origin=Vector3.ZERO
var sea=preload("res://scripts/tide_cast.gd").new()
var tides=preload("res://scripts/resonance.gd").new()
var air_link=preload("res://scripts/aerial.gd").new()
var relay=preload("res://scripts/relay.gd").new()
const Lise=preload("res://scripts/lise.gd")
const Choir=preload("res://scripts/choir.gd")
const Ui=preload("res://scripts/interface.gd")
const Riposte=preload("res://scripts/riposte.gd")
var riposte=Riposte.new()
var blows=preload("res://scripts/contact.gd").new()
var suite=preload("res://scripts/suite.gd").new()
# Attack rate belongs to the clip. Sweep, hit test, and wrist read the same phase.
const SOAR_PATH_SECONDS=1.418
const SOAR_RATE=1.10
const duration={"cut":.412/(1.6*.70),"rise":.508/(1.6*.70),"spin":.824/(1.5*.70),"vault":1.32,"cast":.532,"warp":.547,"rift":1.061,"soar":SOAR_PATH_SECONDS/SOAR_RATE,"pass":.746,"dash":.574,"riposte":Riposte.LENGTH,"hurt":.31,"bloom":Aria.DURATION,"lost":1.03,"filament":54./60.,"longbow":245./60.,"canticle":415./60.}
const CAST_RELEASE=duration.cast*.428
const NORMAL_DAMAGE=.90
const HIT_END=preload("res://scripts/sweep.gd").HIT_END
# J into J keeps its cadence. Other actions take priority at the last active frame.
const NEXT_J=[(1.+HIT_END.cut)*.5,(1.+HIT_END.rise)*.5,(1.+HIT_END.spin)*.5]
const STRIDE_END={"dash":.846,"pass":.725}
const HAND_BACK={"cut":HIT_END.cut,"rise":HIT_END.rise,"spin":HIT_END.spin,"vault":.790/duration.vault,"warp":.457,"rift":.584,"soar":.814,"dash":STRIDE_END.dash,"pass":STRIDE_END.pass,"riposte":Riposte.RELEASE/Riposte.LENGTH,"filament":32./54.,"longbow":.692,"canticle":.832}
const STEP_OUT={"cut":NEXT_J[0],"rise":NEXT_J[1],"spin":NEXT_J[2]}
const PASS_ENTRY=.514*.5
var dash_began=-10.
var dash_from=Vector3.ZERO
var dash_side=1
const DASH_LENGTH=2.86*1.5
const DODGE_IFRAMES=duration.dash*.89*.60
const PERFECT_DODGE_MS=200
const PASS_LENGTH=5.32
var pass_length=.0
var pass_from=.0
var first_cast=.0
const moves=["cut","rise","spin"]
var hall=Nave.new()
var threshold=preload("res://scripts/garden_gate.gd").new()
var score=preload("res://scripts/score.gd").new()
var girl=Lise.new()
var atelier=preload("res://scripts/atelier.gd").new()
var ui=Ui.new()
var post
var post_card
var controls=preload("res://scripts/bindings.gd").new()
var pad=preload("res://scripts/touch_deck.gd").new()
var records=preload("res://scripts/record_book.gd").new()
const OPENING_SECONDS=3.0
var opening:ColorRect
var opening_time=0.0
var focus_light
var pulse
var artfx=preload("res://scripts/ritual.gd").new()
var audit=false
var dream=preload("res://scripts/nocturne.gd").new()
var fight_focus=preload("res://scripts/fight_focus.gd").new()
# Attack clocks drive the boss poses, warnings, hit windows and recovery.
const BOSS_ATTACK_RATE=1.20
const CALL_RADIUS=8.18
const ASSIST_FLIGHT=5.68
const MINION_NOTICE_RADIUS=7.12
const MINION_ATTACK_RADIUS=6.28
const MINION_WAIT_SCALE=.58
const MINION_ATTACK_RATE=1.20
const MINION_PROJECTILE_RATE=1.25
const COURT_FLIER_SPEED=2.
var vault_cd=.0
var moonstep=preload("res://scripts/moonstep.gd").new()
var bells=preload("res://scripts/carillon.gd").new()
var chase=preload("res://scripts/chase.gd").new()
var fx=preload("res://scripts/dazzle.gd").new()
var trail=preload("res://scripts/sweep.gd").new()
var swirl=false
var thump=false
var kicklight
var shock=0.
var enemies=[]
var foes=[]
var waves=[]
var events=[]
var sfx={}
var ambience=[]
# This performance has its own beat grid. Neither the phase change nor
# player finishers should restart, detune, or time-stretch it.
const COURT_THEME_DB=-0.4606677 # Observatory only. Original -3.7 dB with 1.1 x 1.1 x 1.2 linear gain.
const COURT_CODA=3.0
var court_track:AudioStreamPlayer
var court_fade=-1.

var symphony=.0
var music_gain=1.
var luna_player=null
var hush=false
var cut_in=.0
var closing=false
var muted=false
var clock=0.
var wall=0.
var f=0
# Floor starts at -14. Leave room for the outer shoe before the stone ends.
const WALK_LEFT=-13.31
const WALK_RIGHT=66.72
const BOSS_RIGHT=WALK_RIGHT-.99
const ARENA_LEFT=39.18
var gate_closed=false
func walk_limit()->float:
	return ARENA_LEFT if gate_closed and not cleared else WALK_LEFT
const START_X=-11.29
const PORCH_VIEW=-4.86
const START_LEAD=PORCH_VIEW-START_X
const GARDEN_X=29.15
const PATROL=[[25.08,35.826],[9.128,13.289],[16.492,21.896],[25.08,35.826],[39.668,BOSS_RIGHT]]
const STAGE_EXIT=[36.79,14.01,22.7,36.79]
const AFTERGLOW=1.69
const LIFE=8
var x=START_X
var y=0.
var vx=0.
var vy=0.
const MEND_RATE=.05
const PERFECT_HEAL=.05
var hp:float=LIFE
var mending=false
var heal_pulse=.0
var facing=1
const ECLIPSE_COST=50.
const WHALE_COST=100.
const BOSS_YIELD=90.
const FIELD_GAIN=.24
var energy=43.

# Damage, never the number of contacts. A divided projectile and a
# single blow removing the same amount of life award the same meter.
func credit_damage(e,actual):
	if actual<=.0 or energy>=WHALE_COST:return
	var gain=FIELD_GAIN
	if e.boss:
		var pool=e.VITAL if chapter else e.BOSS_LIFE
		gain=BOSS_YIELD/(pool[0]+pool[1])
	energy=minf(WHALE_COST,energy+actual*gain)

func whale_ready():
	return energy>=WHALE_COST

var scale_time=1.
var inv=0.
var cd=0.
var spell=0.
var grounded=true
var grace=.09
var jumps=0
var landing=0.
var slow_walk=false
var ignore_held_j=false
var act=""
var elapsed=0.
var spent=false
var struck=[]
var atk_id=0
var link=0.
var chain=0
var flow=0.
var buffer={}
var cutscene=0.
var photo=false
var editing=false
var paused=false
var inspect=1.05
var selected=0
var checkpoint=START_X
var revived=false
var finished=false
var cleared=false
var win_time=0.
var camx=1.92
var camy=.0
var camz=20.4
var combat=0.
# Preserve the fighting posture alone. Camera, music and encounter state retain their release.
const GUARD_SECONDS=10.
var guard_left=.0
var lead=2.49
var shake=0.
var stop=0.
var slow=0.
var flash=0.
var red=0.
var burst=0.
var inversion=0.
var center=Vector2(.5,.5)
var message=""
var life=0.
var demo=false
var qa=false
var bench=false
var testmode=false
var tested=false
var testpoints=0
var wrong=0
var locked=false
var film=false
var foot_switches=[0,0]
var coverage={}
var contacts=0
var slide=0.
var peak=0.
var prev_feet=[Vector3.ZERO,Vector3.ZERO]
var was=[false,false]
var best=0
# A retry creates fresh actors, but does not start a new game process.
# Keep slot IDs local to their chapter. Bosses never enter this ledger.
var defeated_slots=[{},{}]
var ko=0
var countered=false
var link_dash=false
var thread_x=.0
var echo=0.
var perfects=0
const EVADE_FOCUS=.210
var evade_focus=.0

func battle_rate():
	var rate=minf(minf(.33 if slow>.0 else 1.,score.rate()),riposte.scale_time())
	if evade_focus>.0 and not score.locked() and act not in ["hurt","lost","bloom","canticle"]:
		# The initial dip is immediate, the exit eases back with zero final slope.
		rate=minf(rate,lerpf(.26,1.,smoothstep(.038,EVADE_FOCUS,EVADE_FOCUS-evade_focus)))
	return rate

var returns=0
var loose=0.
var saved_look=""

func fit_launch_window():
	if OS.has_feature("web") or OS.has_feature("mobile"):return
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_args().has("--resolution"):return
	if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_WINDOWED:return
	var room=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var units=mini(120,mini(floori(float(room.size.x-36)/16.),floori(float(room.size.y-64)/9.)))
	if units>0 and units<120:
		var fitted=Vector2i(units*16,units*9)
		DisplayServer.window_set_size(fitted)
		DisplayServer.window_set_position(room.position+(room.size-fitted)/2)

func _ready():
	fit_launch_window()
	get_tree().auto_accept_quit=false
	seed(3751)
	Engine.max_fps=120
	var limit=AudioEffectHardLimiter.new()
	limit.ceiling_db=-1.4
	AudioServer.add_bus_effect(0,limit)
	var flags=OS.get_cmdline_user_args()
	pad.setup()
	qa=flags.has("--qa")
	film=flags.has("--film")
	bench=flags.has("--bench")
	demo=qa or film or bench
	scouting=flags.has("--scout")
	add_child(hall)
	hall.setup()
	add_child(threshold)
	audit=flags.has("--trace")
	lens_test=flags.has("--depth-test")
	if flags.has("--flat"):lens=1
	add_child(trail)
	add_child(fx);add_child(chase);add_child(bells)
	add_child(artfx)
	add_child(dream)
	add_child(blows);add_child(suite)
	add_child(girl)
	girl.setup()
	sea.setup(self)
	girl.accessories()
	add_child(atelier)
	atelier.setup(girl,hall)
	add_child(fight_focus)
	fight_focus.attach(self)
	girl.ground_level=Callable(self,"height_at")
	testmode=flags.has("--verify")
	add_child(desk)
	if not (demo or testmode or scouting or lens_test):restore_look()
	inspect=1.019
	focus_light=F.lamp(self,Vector3.ZERO,Color("ffce96"),1.53,2.75)
	pulse=F.lamp(self,Vector3.ZERO,Color("60dfff"),0.,3.78)
	kicklight=F.lamp(self,Vector3.ZERO,Color("72dfff"),0.,3.83)
	var layer=CanvasLayer.new()
	add_child(layer)
	var c=ColorRect.new()
	c.size=Vector2(1920,1080)
	post=F.shader(preload("res://shaders/composite.gdshader"),{"portrait":atelier.colour.get_texture()})
	c.material=post
	post_card=c
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(c)
	ui.g=self
	ui.size=c.size
	layer.add_child(ui)
	for a in ["vesper","rain","cut","rise","spin","dash","jump","cast","hit","crash","counter","bell","step","hurt","luna","vow","requiem","cadence","eclipse","butterfly","scarlet","shatter","chain","ratchet","rewind","wingbeat"]:
		sfx[a]=load("res://audio/"+a+".wav")
	desk.preload_contacts(self)
	for cue in blows.CUES + ["lift","settle","breath","frost","thread","glass","pleat"]:
		sfx[cue]=load("res://audio/"+cue+".wav")
	for bus_name in ["Landscape","Weather","PhaseTwo"]:
		var player=AudioStreamPlayer.new()
		player.name=bus_name
		player.volume_db=-80.
		add_child(player)
		ambience.append(player)
	if flags.has("--layered-yard"):garden_depth=true
	select_level(0)
	reset()
	camz=hall.distance
	view(0.)
	girl.pose(.001,0.,1,"",0.,0.,0.,0.,0.)
	if flags.has("--quiet"):photo=true
	if flags.has("--look"):editing=true
	if flags.has("--dusk"):hall.mood=1;hall.apply_look()
	# The cover belongs only to the new game instance, never reset or travel.
	if not (demo or testmode or scouting or lens_test or editing or photo):
		opening=ColorRect.new()
		opening.mouse_filter=Control.MOUSE_FILTER_IGNORE
		opening.color=Color.BLACK
		layer.add_child(opening)
		opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	print("Tide ready ",get_viewport().size," / ",hall.distance,"  actor=live3d")

var chapter=0
# H swaps art and shading on the current scene. Camera, combat, G, wind,
# animation time and collision all stay in place, even while paused.
var prior_court=false
func set_court_edition(prior:bool):
	prior_court=prior
	if hall.court:hall.court.set_edition(prior)

func toggle_court_edition():
	if chapter!=1:return
	set_court_edition(not prior_court)
	if editing:saved_look="已预览，按 Enter 保存"
	elif not photo:notify_label("庭院场景  ·  "+("V5.21" if prior_court else "V5.22"),.82)
	ui.queue_redraw()

var garden_depth=true
func set_garden_depth(on:bool):
	garden_depth=on
	if hall.court:hall.court.grade_distance(on)
func toggle_garden_depth():
	if not chapter:return
	set_garden_depth(not garden_depth)
	if editing:saved_look="已预览，按 Enter 保存"
	elif not photo:notify_label("庭院  ·  "+("分层光影" if garden_depth else "原版"),.86)
var recovery=preload("res://scripts/fall_recovery.gd").new()
const Captain=preload("res://scripts/captain.gd")
const Retinue=preload("res://scripts/retinue.gd")
const Yard=preload("res://scripts/courtyard.gd")
const YARD_PATROL=[[-.86,6.637],[7.43,12.42],[14.87,20.47],[24.04,32.91],[39.668,BOSS_RIGHT]]
const YARD_EXIT=[8.86,13.61,22.84,36.57]
func height_at(a):return Yard.floor_y(a) if chapter else Nave.floor_y(a)
# Bind the chapter before starting audio, including the --court shortcut.
# Native sample loops cannot leave a pending finished->play callback on travel.
func start_court_music():
	if not chapter or is_instance_valid(court_track):return
	for index in [0,2]:ambience[index].stop()
	court_track=AudioStreamPlayer.new()
	court_track.name="Observatory"
	court_track.stream=sfx["observatory"]
	court_track.volume_db=COURT_THEME_DB if not muted else -80.
	add_child(court_track)
	court_fade=-1.
	court_track.play()

func end_court_music():
	if is_instance_valid(court_track) and court_fade<.0:court_fade=.0

func update_court_music(dt):
	if court_fade>=.0:
		court_fade=minf(COURT_CODA,court_fade+dt)
		if court_fade>=COURT_CODA:
			if court_track.playing:court_track.stop()
			return
	var k=clampf(court_fade/COURT_CODA,.0,1.)
	var strength=cos(.5*PI*k)
	court_track.volume_db=COURT_THEME_DB+linear_to_db(maxf(.00001,strength)) if not muted else -80.

func load_score():
	if chapter and not sfx.has("observatory"):
		var theme=load("res://audio/observatory.mp3").duplicate()
		theme.loop=true
		sfx["observatory"]=theme
	var keys=["vesper","cascade","eclipse"] if chapter else ["vesper","rain","eclipse"]
	for i in keys.size():
		var key=keys[i]
		var player=ambience[i]
		player.stop()
		player.volume_db=-80.
		if not sfx.has(key):sfx[key]=load("res://audio/"+key+".wav")
		var stream:AudioStreamWAV=sfx[key]
		if stream.loop_mode!=AudioStreamWAV.LOOP_FORWARD:
			var end=roundi(stream.get_length()*stream.mix_rate)
			stream.loop_begin=0
			stream.loop_end=end
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		player.stream=stream
		if i!=2 or chapter==1:player.play()

func select_level(index):
	chapter=index
	hall.set_chapter(chapter==1)
	if chapter:
		hall.court.set_edition(prior_court)
		hall.court.grade_distance(garden_depth)
	atelier.floor_mats=hall.waters
	for mat in hall.waters:mat.set_shader_parameter("silhouette",atelier.colour.get_texture())
func travel(index):
	demo=false
	select_level(index)
	reset()
	view(.0)
var desk=preload("res://scripts/sound_desk.gd").new()
var settings=preload("res://scripts/settings.gd").new()
var tempo=preload("res://scripts/boss_tempo.gd").new()
func sound(n,db=-7.,pitch=1.,event=""):
	if event!="":return desk.voice(self,event,n,db,pitch)
	if muted:return
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.stream=sfx[n]
	a.pitch_scale=blows.tune(n,pitch)
	a.volume_db=db-1.5
	a.finished.connect(a.queue_free)
	a.play()
	return a

func store_path():
	if OS.has_feature("web") or OS.has_feature("mobile"):return "user://SceneTest.ini"
	if testmode:return OS.get_environment("TEMP")+"/Test_Studio.ini"
	return OS.get_executable_path().get_base_dir()+"/SceneTest.ini" if OS.has_feature("template") else ProjectSettings.globalize_path("res://")+"SceneTest.ini"
const DISPLAY_OPTIONS=3
var start_hint=.0
var previous_window=DisplayServer.WINDOW_MODE_WINDOWED
func is_fullscreen():
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
func show_fullscreen(on):
	if is_fullscreen()==on or DisplayServer.get_name()=="headless":return
	if on:
		previous_window=DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(previous_window)
	start_hint=.0
var pause_choice=0
var exit_confirm=false
var gate_button=-1
func save_look():
	var cfg=ConfigFile.new()
	cfg.load(store_path())
	cfg.set_value("scene","mood",hall.mood)
	cfg.set_value("scene","garden_depth",garden_depth)
	cfg.set_value("scene","previous_terrace",prior_court)
	cfg.set_value("scene","depth",lens)
	cfg.set_value("display","fullscreen",is_fullscreen())
	# Remove only obsolete appearance keys from older settings.
	for old in ["stance","illustrated"]:
		if cfg.has_section_key("player",old):cfg.erase_section_key("player",old)
	cfg.set_value("display","touch",pad.mode)
	controls.write(cfg);pad.write(cfg)
	var ok=cfg.save(store_path())
	saved_look="已保存到游戏目录" if ok==OK else "当前目录无法写入"
func restore_look():
	var cfg=ConfigFile.new()
	if cfg.load(store_path())!=OK:
		if not OS.has_feature("web") or cfg.load("res://SceneTest.ini")!=OK:return
	pad.apply_mode(int(cfg.get_value("display","touch",0)))
	controls.read(cfg);pad.read(cfg)
	# Honor existing user volume without exposing the old mix workbench.
	var level=clampi(int(cfg.get_value("sound","master",100)),0,100)
	AudioServer.set_bus_mute(0,level==0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,level*.01)))
	if not OS.has_feature("web") and cfg.has_section_key("display","fullscreen"):show_fullscreen(bool(cfg.get_value("display","fullscreen")))
	set_garden_depth(bool(cfg.get_value("scene","garden_depth",true)))
	set_court_edition(bool(cfg.get_value("scene","previous_terrace",false)))
	lens=clampi(int(cfg.get_value("scene","depth",0)),0,lens_modes.size()-1)
	var style=int(cfg.get_value("scene","mood",Nave.DEFAULT_MOOD))
	hall.mood=style if style>=0 and style<hall.palette.size() else Nave.DEFAULT_MOOD
	hall.apply_look()
func display_values():
	return [hall.palette[hall.mood][0],lens_modes[lens],"全屏" if is_fullscreen() else "窗口"]
func cycle_display(row,step):
	match row:
		0:
			hall.mood=posmod(hall.mood+step,hall.palette.size())
			hall.apply_look()
		1:
			lens=posmod(lens+step,lens_modes.size())
			if not editing:notify_label("视差  ·  "+lens_modes[lens])
		2:show_fullscreen(not is_fullscreen())
	if editing:selected=row
	saved_look="已预览，按 Enter 保存"
func defaults():
	set_garden_depth(true)
	set_court_edition(false)
	show_fullscreen(false)
	lens=0
	hall.mood=Nave.DEFAULT_MOOD
	hall.apply_look()
	saved_look="已恢复默认，按 Enter 保存"
func pause_action(choice):
	if gate_button>=0:return
	match choice:
		0:
			paused=false
			exit_confirm=false
			buffer.clear()
		1,2:
			settings.enter(self,choice==2)
		3:
			pause_choice=3
			exit_confirm=false
			gate_button=0
			ui.queue_redraw()
		4:
			if exit_confirm and pause_choice==4:
				if OS.has_feature("web") or OS.has_feature("mobile") or pad.enabled:reset()
				else:leave()
			else:
				exit_confirm=true
				pause_choice=4

func close_gate_dialog(go):
	gate_button=-1
	pause_choice=3
	ui.queue_redraw()
	if go:travel(1-chapter)

func gate_input(e):
	# The modal owns the press. A second tap on the menu behind it is inert.
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		for i in ui.GATE_BUTTONS.size():
			if ui.GATE_BUTTONS[i].has_point(e.position):
				gate_button=i
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
					close_gate_dialog(i==0)
				else:ui.queue_redraw()
				return
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE,KEY_P,KEY_BACKSPACE:close_gate_dialog(false)
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_TAB,KEY_UP,KEY_DOWN:
				gate_button=1-gate_button
				ui.queue_redraw()
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:close_gate_dialog(gate_button==0)

func pause_focus(choice):
	if choice>=0 and choice!=pause_choice:
		pause_choice=choice
		exit_confirm=false

func reset():
	pad.clear(self)
	records.restart()
	threshold.reset(self)
	gate_closed=false
	end_mending();heal_pulse=.0
	atelier.set_departure(.0,1,girl,hall)
	settings.reset()
	slow_walk=false;ignore_held_j=false
	dash_began=-10.
	for player in get_children():
		if player is AudioStreamPlayer and not player in ambience:
			player.stop();player.queue_free()
	court_track=null;court_fade=-1.
	symphony=.0;cut_in=.0;music_gain=1.;luna_player=null
	load_score()
	link=.0;atk_id=0;grace=.0;jumps=0;pass_length=.0;pass_from=.0
	sea.reset(self)
	riposte.reset();blows.reset();suite.reset();recovery.reset(self)
	air_link.reset();aria.reset();relay.reset();tides.clear();bells.reset();score.reset();hall.weather_pull=.0;hall.weather_offset=.0;hall.rite=.0;hall.reverse=.0;hall.gust=Vector4.ZERO;hall.bounce=Vector3.ZERO
	inversion=.0;shock=.0;flash=.0;shake=.0;burst=.0;foot_reset()
	selected=0;pause_choice=0;exit_confirm=false;gate_button=-1
	hall.flock.roost()
	girl.dance.reset();girl.idle_age=.0;girl.relaxed_age=.0;moonstep.reset();trail.reprise=false;prelude.reset()
	for a in enemies:
		if a is Captain:a.oath.silence()
		if hall.court:hall.court.mounted.erase(a.mat)
		a.queue_free()
	enemies=[]
	# Keep encounter IDs stable. Moth 0 patrols above the garden.
	var encounters=[2.87,9.92,18.53,30.22,52.21] if chapter else [GARDEN_X,10.92,19.62,30.78,prelude.MARK]
	for coord in encounters:
		var e=(Captain.new() if coord>44. else Retinue.new()) if chapter else Choir.new()
		add_child(e)
		e.setup(coord,enemies.size(),coord>44.)
		e.position=Vector3(coord,height_at(coord)+((e.HEIGHT if chapter else 1.691) if e.boss else e.cruise if chapter or e.flier else 1.368),-.988 if e.boss else -.472)
		if e.boss:e.visible=false
		elif defeated_slots[chapter].has(e.stage):
			# Keep an inert slot so encounter order, stage boundaries and the final
			# boss index remain stable when the player comes back to this chapter.
			e.hp=0
			e.ward=0
			e.alive=false
			e.visible=false
			e.timer=9.
		if chapter:hall.court.bind(e.mat)
		enemies.append(e)
	coverage.clear()
	ko=0;best=0;link_dash=false;countered=false;perfects=0;evade_focus=.0;returns=0;echo=.0;thread_x=x;hall.eclipse=0.;vault_cd=0.;girl.float_height=.0;girl.dissolve=0.;girl.gesture="";girl.arm_ready=false;girl.blend_time=.0;girl.recovery_stride=false;girl.aim_pitch=.0;girl.planted=[false,false]
	y=0.;x=START_X;vy=0.;vx=0.;facing=1;act="";elapsed=0.;hp=LIFE;energy=43.;inv=0.;cd=0.;spell=0.;grounded=true;checkpoint=x
	chain=0;flow=0.;link=0.;combat=0.;guard_left=.0;stop=0.;slow=0.;finished=false;cleared=false;paused=false;editing=false;loose=0.;win_time=0.;landing=0.
	clock=0.;wall=0.;girl.motion=0.;girl.heading=.82;girl.air=0.;girl.phase=0.
	events.clear();artfx.elapsed=9.;artfx.visible=false;trail.clear_all();atelier.flush();waves.clear();buffer.clear();camx=START_X+START_LEAD;camy=0.;camz=hall.distance;lead=START_LEAD
	message="";life=0.;red=0.;girl.flash=0.
	for i in 6:hall.steps[i]=Vector3(0,0,-9.)
	girl.position=Vector3(x,y,0)

func notify_label(txt,seconds=1.8):
	message=txt;life=seconds
# R owns the upper body only. Keep the existing gait, foot locks and terrain
# sampler live, but never forward combat taps to the next cancellation window.
func begin_mending():
	if mending or not grounded or hp<=0. or recovery.state or not free_input():return
	if act=="riposte":riposte.cancel()
	act="";elapsed=.0;link=.0;link_dash=false
	ignore_held_j=controls.held(KEY_J) or pad.down(KEY_J)
	var evade=buffer.get(KEY_SHIFT,.0)
	buffer.clear()
	if evade>.0:buffer[KEY_SHIFT]=evade
	relay.reserved=false
	vx=clampf(vx,-Lise.PACE,Lise.PACE)
	mending=true
	demo=false
	coverage["mend"]=true

func end_mending():
	if not mending:return
	mending=false
	girl.dance.mending=false

func restore_life(amount):
	if hp<=0. or hp>=LIFE:return
	hp=minf(LIFE,hp+amount)
	if LIFE-hp<.00000001:hp=LIFE

func _input(e):
	route_input(e,false)

func route_input(e,virtual_key):
	if closing:return
	# A new press dismisses the card. Key repeats and releases from the
	# finishing combo never count. Consume the press before touch synthesis.
	if records.presented and not (editing or paused):
		var acknowledge=(e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed)
		acknowledge=acknowledge or (e is InputEventScreenTouch and e.pressed and not e.canceled)
		acknowledge=acknowledge or (e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE])
		if acknowledge:
			records.dismiss()
			ignore_held_j=controls.held(KEY_J) or pad.down(KEY_J)
			ui.queue_redraw()
			return
	if pad.editor.input(self,e) or controls.capture(self,e):
		ui.queue_redraw()
		return
	if pad.input(self,e):return
	if e is InputEventKey and not virtual_key and not (editing or paused):
		var code=controls.action(e.keycode)
		if code==0:return
		if code!=e.keycode:
			e=e.duplicate()
			e.keycode=code
		if not e.pressed and pad.down(code):return
	if e is InputEventKey and e.keycode==KEY_R and not e.pressed:
		end_mending()
		return
	if e is InputEventKey and e.keycode==KEY_F and not e.pressed:sea.f_down=false
	if paused and gate_button>=0:
		gate_input(e)
		return
	if settings.input(self,e):return
	if paused and (e is InputEventMouseMotion or e is InputEventMouseButton):
		var choice=ui.pause_hit(e.position)
		pause_focus(choice)
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and not e.double_click:
			pause_action(choice)
		return
	if e is InputEventKey and e.keycode==KEY_J and not e.pressed:ignore_held_j=false
	if not e is InputEventKey or not e.pressed:return
	var k=e.keycode
	if paused and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_UP,KEY_DOWN,KEY_W,KEY_S,KEY_TAB,KEY_ENTER,KEY_KP_ENTER]:
		if not e.echo:
			if k in [KEY_ENTER,KEY_KP_ENTER]:pause_action(pause_choice)
			else:pause_focus(posmod(pause_choice+(-1 if k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W] else 1),ui.PAUSE_BUTTONS.size()))
		return
	if mending and not paused and not editing and k in [KEY_J,KEY_K,KEY_L,KEY_U,KEY_O,KEY_I,KEY_Q,KEY_F,KEY_B,KEY_V,KEY_ALT]:
		if k==KEY_J:ignore_held_j=true
		return
	if (score.locked() or finished or (chapter and prelude.active())) and not editing and k in [KEY_R,KEY_SPACE,KEY_J,KEY_K,KEY_SHIFT,KEY_U,KEY_I,KEY_Q,KEY_F,KEY_B,KEY_V,KEY_L,KEY_O,KEY_W,KEY_S,KEY_UP,KEY_DOWN,KEY_D,KEY_A,KEY_RIGHT,KEY_LEFT]:return
	if (score.locked() or (chapter and prelude.active())) and k==KEY_F2:return
	if k==KEY_F5:
		if not e.echo:cycle_display(1,1)
		return
	if editing and k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_S,KEY_W,KEY_ENTER,KEY_KP_ENTER,KEY_BACKSPACE]:
		if k in [KEY_UP,KEY_W]:selected=posmod(selected-1,DISPLAY_OPTIONS)
		if k in [KEY_DOWN,KEY_S]:selected=posmod(selected+1,DISPLAY_OPTIONS)
		if k in [KEY_LEFT,KEY_A]:cycle_display(selected,-1)
		if k in [KEY_RIGHT,KEY_D]:cycle_display(selected,1)
		if k in [KEY_ENTER,KEY_KP_ENTER] and not e.echo:save_look()
		if k==KEY_BACKSPACE and not e.echo:defaults()
		return
	if e.echo:return
	match k:
		KEY_F11:cycle_display(2,1)
		KEY_F1:
			if not editing:
				demo=false;photo=false;reset()
		KEY_F12:photo=not photo
		KEY_F2:
			end_mending()
			settings.enter(self)
		KEY_ESCAPE,KEY_P:
			pad.clear(self)
			end_mending()
			start_hint=.0
			if editing:editing=false
			elif paused and exit_confirm:
				exit_confirm=false;pause_choice=0
			else:
				paused=not paused;pause_choice=0;exit_confirm=false
			buffer.clear()
		KEY_R:
			if not (paused or editing):begin_mending()
		KEY_ALT:
			if not (paused or editing or finished or score.locked()):
				demo=false
				slow_walk=not slow_walk
				notify_label("步态  ·  轻步" if slow_walk else "步态  ·  奔跑",.866)
		KEY_SPACE,KEY_J,KEY_K,KEY_L,KEY_U,KEY_I,KEY_Q,KEY_F,KEY_B,KEY_V,KEY_O,KEY_SHIFT:
			if not editing and not paused:
				if k==KEY_F:sea.f_down=true
				if k==KEY_B and not whale_ready():return
				if k==KEY_V and not eclipse_ready():return
				if k==KEY_I:
					if riposte.cooldown>.22:return
					riposte.request(self,signi(int(axis())))
				demo=false
				if k==KEY_L:
					if relay.armed(self):relay.reserved=true
					elif not relay.active():air_link.prepare(self)
				var wait=.63 if k in [KEY_B,KEY_V] else .415 if k==KEY_L and act=="cast" else .21
				# A deliberate early J tap queues one beat, never a whole combo.
				if k==KEY_U and act=="vault" and moonstep.queued:
					wait=maxf(wait,moonstep.GATE-elapsed+.088)
				elif k in [KEY_SHIFT,KEY_SPACE] and act in moves:
					# Buffer before the final contact. An earlier tap won't turn a
					# deliberately held J into a dash attack on the way out.
					var window=.68 if act=="spin" and air_link.streak>0 else .243
					wait=clampf(duration[act]*HIT_END[act]-elapsed+.052,.128,window)
				elif k==KEY_J and act in moves:
					wait=maxf(wait,duration[act]*NEXT_J[moves.find(act)]-elapsed+.048)
				elif k==KEY_J and act in ["warp","rift","soar","pass","vault","riposte"]:
					wait=maxf(.21,duration[act]*HAND_BACK[act]-elapsed+.061)
				elif k in [KEY_SHIFT,KEY_K,KEY_SPACE,KEY_L,KEY_U,KEY_O,KEY_I,KEY_Q,KEY_F,KEY_B,KEY_V] and act in HAND_BACK:
					var horizon=.68 if act in ["dash","warp","rift"] or (act=="spin" and air_link.streak>0) else .29
					wait=maxf(wait,minf(horizon,duration[act]*HAND_BACK[act]-elapsed+.062))
				elif act=="cast":wait=maxf(wait,CAST_RELEASE-elapsed+.07)
				elif act=="bloom" and k!=KEY_V:wait=clampf((Aria.FINISH-elapsed)/Aria.RATE+.065,.16,.28)
				buffer[KEY_SHIFT if k==KEY_SPACE else k]=wait
		KEY_D,KEY_A,KEY_RIGHT,KEY_LEFT,KEY_UP,KEY_DOWN,KEY_W,KEY_S:
			if not editing:demo=false
func axis():
	if pad.down(pad.STICK):return pad.horizontal()
	return float(controls.held(KEY_RIGHT) or controls.held(KEY_D))-float(controls.held(KEY_LEFT) or controls.held(KEY_A))
func nearest(px):
	var found=null
	var d=1000.
	for e in enemies:
		if e.alive and prelude.ready(e) and absf(e.position.x-px)<d:d=absf(e.position.x-px);found=e
	return found

func action(a):
	if sea.id>=0:sea.end(self)
	end_mending()
	if act=="riposte" and a!="riposte":riposte.cancel()
	var setup=girl.dance.staged
	setup.air=not grounded
	setup.air_aim=.0
	var direct_u=a=="vault" and moonstep.link_now(self)
	suite.begin(self,a)
	act=a;spent=false;swirl=false;thump=false;elapsed=0.;struck=[]
	coverage[a]=true
	if a in ["warp","rift"]:
		air_link.start(a);jumps=maxi(jumps,1);grace=.0
	elif a not in moves:air_link.skill(self,a)
	if a in moves:
		link=1.04 if a!="spin" else .0

	if a=="dash":
		# L can be tapped while the buffered aerial dodge waits for the
		# final J. Transfer that one tap to the end of this actual dash.
		if not grounded and air_link.streak>0 and buffer.has(KEY_L):
			buffer[KEY_L]=maxf(buffer[KEY_L],duration.dash*HAND_BACK.dash+.056)
		cd=.46;inv=DODGE_IFRAMES;countered=false;link_dash=false;thread_x=x;trail.start_line=x
		vx=.0
		dash_began=clock;dash_from=Vector3(x,y,0.);dash_side=facing
		sound("butterfly",-6.,1.,"dash")
		sound("breath",-6.,1.21,"dash")
		hall.ripple(x)
	if a=="pass":
		link_dash=false;inv=maxf(inv,duration.pass*.535);link=.0
		pass_from=thread_x
		pass_length=maxf(.0,PASS_LENGTH-absf(x-thread_x))
		sound("thread",-6.,1.12,"pass")
	if a in sea.NAMES:sea.begin(self,sea.NAMES.find(a))
	if a=="riposte":riposte.begin(self)
	if a=="vault":
		moonstep.begin(self,direct_u)
	if a=="cast":
		air_link.take(self)
		spell=relay.CAST_CD
		first_cast=clock
		sound("frost",-3.8,1.,"cast")
	if a=="bloom":
		relay.scar_age=3.
		relay.clear_cast();relay.residual=.0;aria.start(self)
		artfx.elapsed=10.;waves.clear();trail.clear_all();atelier.flush()
		sound("bell",-13.,.785,"vow");luna_player=sound("luna",-7.)
		energy=maxf(.0,energy-ECLIPSE_COST);inv=duration["bloom"]/Aria.RATE+.114;vx=0.;vy=.0
func impact(pos,heavy=false):
	shake=maxf(shake,.092 if heavy else .044)
	flash=.081 if heavy else .031
	burst=1. if heavy else .51
	center=ui.project(pos)/Vector2(1920,1080)
	stop=maxf(stop,.075 if heavy else .036)
	hall.bounce=Vector3(pos.x,1. if heavy else .0,1.476 if heavy else .817)
	pulse.position=pos+Vector3.BACK*.42
	pulse.light_energy=7.3 if heavy else 3.7
	pulse.light_color=Color("ffa658" if heavy else "69d7ff")
	if heavy:inversion=.051;shock=.29
func emit(name1,pos,du=.4,col="ffeed0",size=1.,side=1,amt=1):
	for i in amt:
		var j=randf_range(-PI,PI)
		var m=randf_range(.6,1.4)
		var vel=Vector3(cos(j)*5.4+side*2.4,sin(j)*4.6,randf_range(-1.87,1.9))*m
		if name1 in ["drop","mist","dust"]:vel=Vector3(randf_range(-2.,2.)+side*.89,randf_range(1.,3.9),randf_range(-2.,2.))*m
		events.append([name1,pos,du,Color(col),size,side,0.,vel,j,m])
# Only direct and projectile hits from the cathedral encounter use this factor.
const CATHEDRAL_DAMAGE=1.20
func foe_damage(e,amount=1.):
	return amount*CATHEDRAL_DAMAGE if e.boss and chapter==0 else amount

func perfect_dodge_open():
	# Both ordinary attacks and the cathedral clock use this window.
	var age_us=roundi((clock-dash_began)*1_000_000.)
	return act=="dash" and inv>.0 and hp>.0 and not finished and age_us<PERFECT_DODGE_MS*1000

func hurt(dir,force=0,damage=1.):
	if inv>0. or hp<=0 or finished:
		# Reward only the start of the dodge. The remaining invulnerability still blocks damage.
		if perfect_dodge_open() and not countered:
			artfx.trigger(1,girl.position+Vector3.UP*1.07,facing)
			countered=true;perfects+=1;echo=2.34;energy=minf(WHALE_COST,energy+1.25)
			evade_focus=EVADE_FOCUS
			flash=maxf(flash,.058)
			blows.duck=maxf(blows.duck,2.1)
			var before=hp
			restore_life(LIFE*PERFECT_HEAL)
			if hp>before:heal_pulse=.56
			notify_label("瞬隙  ·  完美闪避" + ("  ·  回血" if hp>before else ""),1.06);sound("counter",-7.,1.,"evade")
			emit("ring",girl.position+Vector3.UP,.54,"c1f4ff",2.54)
		return
	if act=="vault":moonstep.interrupt(self)
	guard_left=GUARD_SECONDS
	var before_damage=hp
	hp=maxf(0.,hp-damage);inv=1.15;red=.69;flow=0.;chain=0
	if hp<.00000001:hp=.0
	records.record_loss(before_damage,hp)
	# Armour preserves the entire live I motion, including its existing
	# recovery cancel window. It never absorbs damage or a lethal hit.
	var braced=act=="riposte" and hp>.0
	sound("hurt",-7.,1.,"hurt");shake=.105;girl.flash=1.
	# Forced hits receive their impact pause from the attack that launched them.
	if force==0:stop=maxf(stop,.021 if braced else .031)
	if not braced:
		vx=dir*4.8
		action("hurt" if hp>0 else "lost")
		if force and hp>0:recovery.begin(self,force,dir)
	emit("spark",girl.position+Vector3.UP,.38,"f07161",1.,dir,18)
	if hp<=0:sound("crash",-7.,1.,"lose")
func strike(e,dmg,push,heavy=false,contact=null,kind=0,v5_effect=false,source="",beat_index=0,accent=false):
	if not e.alive or not prelude.ready(e) or score.locked():return
	guard_left=GUARD_SECONDS
	if contact==null:contact=e.position
	if not e.boss:alert_neighbours(e)
	if e.ward>0 and source!="counter":
		e.ward=0;emit("ring",contact,.471,"72fdff",1.652);accent=true
		if not heavy:dmg=minf(dmg,1.)
		else:emit("shard",contact,.548,"9eeeef",1.62,0,19)
	var actual=minf(e.hp,dmg)
	e.hp-=dmg
	e.hit=1.
	e.knock=push*(.24 if e.boss else 1.)
	var prior=e.state
	if source=="counter":
		riposte.accept(self,e,contact)
		e.switch_state("break")
		e.collapsed=true
		e.stun=Riposte.STUN
		e.resolve=e.stun_cap
		e.ward=0;e.staggered=true;e.strain=.0;e.touched=true
	elif source=="riposte" and not e.boss and e.hp>.0:
		# The rising palm takes precedence over minor enemies' normal two/three-hit poise.
		e.switch_state("break")
		e.poise_left=.0;e.second_bite=false;e.staggered=true
		e.resolve=e.stun_cap
		moonstep.toss(self,e,signf(push))
	else:stagger(e,heavy,dmg+(1 if heavy else 0))
	var broken=e.state=="break" and prior!="break"
	if source=="":source=act
	blows.land(self,e,contact,push,heavy,broken,source,beat_index,accent)
	chain+=1
	flow=2.03
	best=maxi(best,chain)
	if source not in ["bloom","canticle"]:credit_damage(e,actual)
	var dir=signf(push)

	var colour=["e4f8ff","f6fbff","dce6ff","e9f8ff","f1fdff"][kind]
	var silver=source in ["soar","rift"]
	var palm=source in ["pass","vault"]
	if silver:colour="f3f6ff"
	if palm:colour="b2edff"
	var grand=act=="bloom"
	var small=act=="pass" or kind==4 or (act in relay.MOVES and not heavy)
	var amp=.55 if small else .94 if heavy else .66
	if source=="vault":
		# U carries a drawn sweep and a short contact flare, no frost mesh,
		# glass shards or extra particle bursts on the return leg.
		tides.hit(self,contact,colour,.411,2.71,.49)
		emit("spark",contact,.306,"bdecff",.87,dir,14)
		emit("star",contact,.152,"f0ffff",.321,dir)
		emit("burst",contact,.27,colour,.883,dir)
		events[-1][8]=.16
	elif v5_effect:
		tides.hit(self,contact,colour if silver or palm else ["98ecff","f2faff","daedff","bcecff","efffff"][kind],.582 if heavy else .428,3.318 if heavy else 1.824,.621 if heavy else .356)
		trail.rime.break_water(contact,Vector3(dir,.19 if kind!=1 else .79,.0),height_at(contact.x),118 if heavy else 63,trail.time,false,1 if silver else 2 if palm else 0)
		trail.motes.burst(contact,4,Vector3(dir,.19,.0),33 if heavy else 19,.886,.765,.058,source=="rift")
		var color=colour if silver or palm else ["bef6ff","e8f4ff","fff3cf","dbf9ff","fdffff"][kind]
		emit("spark",contact,.396,"e6ecfa" if silver else "ffdfaa" if palm else "ffc36c",.92,dir,16 if not heavy else 26)
		emit("spark",contact,.307,color,.836,-dir,11)
		emit("star",contact,.159,"ffffff" if silver else "fff8d5",.394 if heavy else .233,dir)
		emit("burst",contact,.293,color,1.012 if heavy else .696,dir)
		events[-1][8]=[-.64,.84,-.916,1.57,.16][kind]
		emit("shard",contact,.58,"e2e9f4" if silver else "acddff" if palm else "ffda9a",1.33 if heavy else .92,dir,14 if heavy else 10)
	elif source!="counter" and not source in sea.NAMES:
		tides.hit(self,contact,colour,.335,1.921*amp,.177*amp)
		trail.rime.break_water(contact,Vector3(dir,.24 if kind!=1 else .79,.0),height_at(contact.x),35 if heavy else 18,trail.time,false,2 if palm else 0)
		trail.motes.burst(contact,4,Vector3(dir,.19,.0),10 if heavy else 6,.698,.556,.047,palm)
		emit("spark",contact,.278,colour if palm else "ffd99f",.665,dir,9 if heavy else 5)
		emit("shard",contact,.37,colour,.774,-dir,5 if heavy else 3)
		if not small:emit("star",contact,.128,"e8fbff" if palm else "fff8e3",.142 if heavy else .089,dir)
	if source=="counter":
		shake=maxf(shake,.052)
	elif grand:
		impact(contact,true)
	else:
		shake=maxf(shake,.009 if small else .024 if heavy else .013)
		hall.bounce=Vector3(contact.x,.18,.532*amp)
		pulse.position=contact+Vector3.BACK*.24
		pulse.light_energy=1.67*amp;pulse.light_color=Color(colour)

	if e.hp<=0:
		e.hp=0
		if e.boss:
			if e.phase==2:records.settle(self)
			score.request(self,e)
			return
		defeated_slots[chapter][e.stage]=true
		ko+=1
		# Any defeat refunds the shot. A defeated target must not intercept
		# the new L press with a one-second pursuit of its former position.
		spell=.0
		if relay.follow==e:relay.clear_cast()
		e.alive=false
		air_link.defeat(self,e)
		e.timer=.0
		emit("spark",e.position,.78,"ff8661",1.74,0,34)
		emit("ring",e.position,.81,"ffddb1",2.81)
		emit("shard",e.position,1.11,"f0a035",1.33,0,32)
		sound("crash",-6.,1.,"death")
		restore_life(1.)
	else:e.born=1.

func fire(origin,target,speed,owner,rate=1.,damage=1.):
	var d=(target-origin).normalized()
	waves.append([origin,d*speed*rate,0.,owner,target,rate,damage])
func use(dt,_move):
	if act=="":return 0.
	var last=clampf(elapsed/duration[act],0.,1.)
	elapsed=sea.advance_pose(elapsed,dt) if act in sea.NAMES else elapsed+dt*(Aria.RATE if act=="bloom" else 1.)
	var n=clampf(elapsed/duration[act],0.,1.)
	var step=.0
	if act in sea.NAMES:step=sea.root_move(self)
	if act=="lost":
		# Finish the recoil in the air, then let the hip contact the ground.
		if not grounded:elapsed=minf(elapsed,.18)
		if last<.522 and n>=.522 and grounded:
			hall.ripple(x-.36*facing)
			emit("drop",Vector3(x-.36*facing,y+.045,.0),.29,"bcdded",.78,-facing,11)
			shake=maxf(shake,.028)
		return .0
	if act in relay.MOVES:
		var end_n=HAND_BACK[act]
		if act=="soar":relay.steer_dive(self,_move,last,n)
		var cursor=relay.path(minf(n,end_n),act)
		if last<end_n:
			step=cursor.x-x
			y=cursor.y
			grounded=false
	elif act=="dash":
		var here=smoothstep(.127,STRIDE_END.dash,n)
		var prior=smoothstep(.127,STRIDE_END.dash,last)
		step+=facing*(here-prior)*DASH_LENGTH
		if not spent and n>=STRIDE_END.dash:
			hall.ripple(x);emit("drop",girl.position,.27,"bbddff",.54,-facing,6)
			spent=true
	elif act=="pass":
		# Preserve the two original V5 impulses across 5.32 metres.
		var travel=.866*smoothstep(.0,.467,n)+.134*smoothstep(.476,STRIDE_END.pass,n)
		var previous=.866*smoothstep(.0,.467,last)+.134*smoothstep(.476,STRIDE_END.pass,last)
		step+=facing*pass_length*(travel-previous)
		if n>=.168 and not swirl:
			swirl=true;hall.ripple(x)
			emit("drop",girl.position,.286,"dbf6ff",.74,-facing,7)
		if n>=.479 and not thump:
			sound("counter",-13.,1.212,"pass")
			thump=true;hall.ripple(x)
			emit("drop",girl.position,.261,"e1faff",.54,facing,6)
	elif act=="riposte":
		step=riposte.travel(self,elapsed,dt)
	elif act=="vault":
		step=moonstep.delta(self,dt,elapsed)
	elif act in moves:
		step+=suite.drift(self,n)
		if not swirl and n>[.353,.312,.129][moves.find(act)]:
			swirl=true
			blows.swing(self,moves.find(act))
	if n>=1.:
		if act in ["dash","pass","warp","soar","rift","vault"]:
			vx=_move*(Lise.PACE if slow_walk and grounded else Lise.SPEED)
		if act in sea.NAMES:sea.end(self)
		act=""
	return step
func resolve_choreo(dt,n):
	var base=height_at(x)
	trail.aim_lift=.0
	if air_link.hover and act in moves:
		var focus=nearest(x)
		if focus and absf(x-focus.position.x)<3.28 and absf(girl.grip.y-focus.position.y)<2.15:
			trail.aim_lift=clampf(focus.position.y-girl.grip.y,-1.61,1.34)
	var gesture_u=moonstep.K.turn_pose(n) if act=="vault" and moonstep.second else n
	var replaced=act in moves or act in sea.NAMES
	trail.sample(dt,girl.grip,"" if replaced else act,gesture_u,facing,base if base>=0. else y-1.3)
	suite.sample(self,dt,n)
	if act in sea.NAMES:
		sea.note(self,dt)
		return
	if act=="riposte":
		riposte.sweep(self)
	elif act=="vault":
		moonstep.sweep(self,elapsed)
	elif act=="pass" and trail.ready_hit:
		for e in enemies:
			if not e.alive or not prelude.ready(e) or e in struck:continue
			var span=(e.position.x-pass_from)*facing
			if span<-.59 or span>absf(x-pass_from)+.99 or absf(e.position.y-y-1.13)>1.51:continue
			var contact=e.position-Vector3(facing*.13,.021,.0)
			struck.append(e);spent=true
			var dir=signf(e.position.x-x) if absf(e.position.x-x)>.1 else facing
			var bonus=echo>.0
			if bonus:
				echo=.0;emit("ring",contact,.41,"ccf3ff",1.716)
			strike(e,6. if bonus else 3.,dir*.87,true,contact,1,false,"pass",0,bonus)
	elif act=="cast" and elapsed>=CAST_RELEASE and not spent:
		spent=true
		var e=air_link.aim_target(self)
		if not e:e=nearest(x)
		var aim=air_link.aim
		var origin=girl.grip
		var dest=origin+Vector3(facing*12.,.0,.0)
		if aim.length_squared()>.1:
			dest=origin+Vector3(aim.x,aim.y,.0)*12.
			if absf(aim.y)<.01:
				var lock=air_link.horizontal_assist(self,origin,aim.x)
				if lock!=null:dest=lock
		elif e and absf(x-e.position.x)<10.94 and (e.position.x-x)*facing>-.15:
			dest=e.position
			if (dest.x-origin.x)*facing<.18:dest.x=origin.x+.18*facing
		fire(origin,dest,15.52,0)
		relay.launch(self)
		tides.hit(self,girl.grip,"72bcff",.561,2.624,.48)
		emit("ring",girl.grip,.29,"96feff",.81)
		sound("thread",-11.5,1.29,"cast")
	elif act=="bloom":
		aria.note(self,dt*Aria.RATE)
	elif act in relay.MOVES:relay.capture(self,act,n)

func foot_reset():
	girl.planted=[false,false];was=[false,false]
func alert_neighbours(e):
	# A call is local. A responder must not relay it on entering seek.
	for ally in enemies:
		if ally==e or ally.boss or not ally.alive or ally.born>0. or ally.aid>0.:continue
		if ally.state!="sleep" or x>(YARD_EXIT if chapter else STAGE_EXIT)[ally.stage]:continue
		if Vector2(ally.position.x-e.position.x,ally.position.y-e.position.y).length()>CALL_RADIUS:continue
		if absf(ally.position.x-x)>CALL_RADIUS+MINION_NOTICE_RADIUS:continue
		ally.aid=3.4
		ally.responding=ally.flier
		ally.dir=1. if x>=ally.position.x else -1.

func stagger(e,heavy,amount):
	if not e.boss:
		if e.staggered or e.stun>0.:return
		# Count distinct resolved impacts, never damage or animation frames.
		if e.poise_left<=.0:e.resolve=e.stun_cap
		e.poise_left=1.65
		e.resolve-=1
		if e.resolve>0:
			e.knock=.0
			return
		e.poise_left=.0
		e.second_bite=false
		e.stun=.52 if e.hunting else .674
	else:
		if e.stun>.0:
			if heavy and not e.collapsed:e.stun=maxf(e.stun,.284)
			return
		e.resolve-=amount
		if e.resolve>0:return
		e.stun=1.136
	e.switch_state("break")
	e.resolve=e.stun_cap
	e.ward=0
	e.staggered=true
	emit("ring",e.position,.52,"a8faff",1.826 if e.boss else 1.167)
	if e.boss:notify_label("破势  ·  重剑中断" if chapter else "破势  ·  羽阵中断",.91)
func telegraph(e,follow=false):
	var pattern=[]
	if e.boss:
		pattern=[6,3,4,5,0,1,6,2,4,3,5] if e.phase==2 else [5,1,0,2,5,1,2,0]
	else:
		pattern=[[0,1,0],[1,0,1],[0,1,0,1],[2,1,0,2]][e.stage%4]
	e.mode=pattern[e.turn%pattern.size()]
	if e.boss:tempo.start_move(e,0)
	if e.hunting:
		# Close with a pounce. Keep the pillar and ranged patterns for a retreat.
		e.second_bite=follow
		var gap=absf(x-e.position.x)
		if follow or (gap<4.37 and e.turn%3!=2):e.mode=0
		elif e.turn%3==2 and x>=25.7:e.mode=2
		else:e.mode=1
	# Keep a distant opener threatening without stretching a body lunge past its reach.
	if not e.boss and e.mode==0 and absf(x-e.position.x)>4.37:e.mode=1
	if not follow:e.turn+=1
	e.switch_state("wind")
	e.dir=1. if x>=e.position.x else -1.
	e.goal_y=maxf(.0,height_at(x))+.867+clampf(y*.21,.0,.56)
	e.target=x
	e.touched=false
	if e.mode in [5,6]:
		coverage["tech"+str(e.mode)]=true
		bells.begin(self,e)
		return
	e.wind_time=[.718,.705,1.043,1.012,1.226][e.mode]*(.888 if e.phase==2 else 1. if e.boss else 1.027)
	e.white_wind=e.boss and e.mode in Riposte.MOVES
	if e.white_wind:
		# At 100% the counter window occupies exactly one gameplay second.
		e.wind_time=Riposte.WINDOW*BOSS_ATTACK_RATE
		sound("ivory",-5.8,1.,"white")
	e.recovery=[.681,.526,.703,.827,.782][e.mode]*(.803 if e.phase==2 else 1. if e.boss else .88)
	if e.hunting and follow:
		e.wind_time=.47
		e.recovery=.74
	e.delay=.0;e.wave_id=0
	if e.mode==2:e.target=clampf(x+vx*.148,39.14 if e.boss else 25.7,WALK_RIGHT-.60 if e.boss else 35.46)
	if e.mode==4:e.target=clampf(x+vx*.245,39.31,WALK_RIGHT-.44)
	if e.mode==0:e.threat=clampf(absf(x-e.position.x)+1.016,2.99,5.671 if e.boss else 4.737)
	if not e.white_wind:sound("counter",-14.,[.661,.812,.581,.479,.433][e.mode],"alarm" if e.boss else "foe")
	if e.boss:coverage["tech"+str(e.mode)]=true
func release_attack(e):
	var g0=e.focus(0)
	var g1=e.focus(1)
	match e.mode:
		0:
			e.switch_state("dive");e.combo=e.position.x
			sound("dash",-8.,.791,"charge" if e.boss else "foe")
			emit("ring",e.position,.32,"ff6242",1.49)
		1:
			e.switch_state("recover");sound("cast",-7.,.691,"plume" if e.boss else "foe")
			# Age a faster bolt on the same clock as its flight so the
			# range stays fixed. The fire cadence and reflected speed stay independent.
			var shot_rate=e.swing_speed if e.boss else COURT_FLIER_SPEED if chapter==1 and e.flier else 1.
			for off in e.fan_angles():
				var at=g0.lerp(g1,.5) if off==0. else g0 if off<.0 else g1
				var target=Vector3(e.target,e.goal_y+off,0.)
				fire(at,target,6.456 if e.phase==2 else 5.113 if e.boss else 4.394*MINION_PROJECTILE_RATE,1,shot_rate,foe_damage(e))
				emit("ring",at,.33,"ff6231",.534)
		2:
			e.switch_state("recover");sound("crash",-8.,.874,"column" if e.boss else "foe")
			for off in e.supports():
				var dest=e.target+off
				var level=maxf(.0,height_at(dest))
				emit("pillar",Vector3(dest,level+1.,0),.593/e.swing_speed,"ff6751",1.116)
				emit("drop",Vector3(dest,level+.05,0),.536,"ffc8aa",1.121,0,16)
				hall.ripple(dest)
				if absf(x-dest)<.567 and y-level<3.61:hurt(e.dir,0,foe_damage(e))
			shake=maxf(shake,.058)
		3:
			e.switch_state("sweep");sound("spin",-5.,.691,"sweep" if e.boss else "foe")
			e.combo=e.position.x
			emit("ring",Vector3(e.combo,.17,0.),.68,"fd6368",1.821)
			hall.bounce=Vector3(e.position.x,1.,1.131)
		4:
			e.switch_state("fall");sound("rise",-8.,.749,"dive" if e.boss else "foe")
func think(e,dt):
	if not e.alive:e.timer+=dt;return
	if score.locked() or finished or hp<=0:return
	if chapter and e.boss:
		e.decide(self,dt)
		return
	var d=x-e.position.x
	var attack_dt=dt*BOSS_ATTACK_RATE if e.boss else dt
	if e.boss:
		if e.state=="wind":attack_dt*=e.wind_speed
		elif e.state in ["dive","sweep","fall"]:attack_dt*=e.swing_speed
	if not e.boss and not e.flier and e.state in ["wind","dive","recover"]:
		attack_dt=dt*MINION_ATTACK_RATE
	if e.boss and e.state=="chant":
		guard_left=GUARD_SECONDS
		bells.tick(self,e,attack_dt)
		return
	var awake=absf(d)<(7.962 if e.boss else MINION_NOTICE_RADIUS) and (absf(x-START_X)>.333 or clock>2.67 or act in moves or act in ["cast","vault","dash","pass"])
	if not e.boss:
		e.aid=maxf(.0,e.aid-dt)
		e.poise_left=maxf(.0,e.poise_left-dt)
		if e.poise_left<=.0:e.resolve=e.stun_cap
	var active=awake or e.born>0. or e.aid>.0
	var bob=sin(clock*2.61+e.stage*3.2)*.133
	var resting=maxf(.0,height_at(e.position.x))+1.267+bob+(.456 if e.boss else .0)
	if e.flier:
		var beat=clock*(1.916 if e.stage==1 else 1.597)+1.78*e.stage
		resting=maxf(.0,height_at(e.position.x))+e.cruise+.263*sin(beat)+.104*sin(2.31*beat+.32)
		if not chapter and e.stage==0 and e.state=="sleep":
			# Centre the existing moth at the upper garden lantern, independent of travel time.
			e.position.x=move_toward(e.position.x,GARDEN_X+.186*sin(.87*beat),dt*2.154)
			resting=e.cruise+.164*sin(beat)
		elif e.state=="sleep" or e.state=="seek" and absf(d)<3.029:
			var patrol=(YARD_PATROL if chapter else PATROL)[e.stage]
			var extension=ASSIST_FLIGHT if e.responding else .0
			var home=clampf(e.position.x,patrol[0]-extension,patrol[1]+extension)
			if not is_equal_approx(home,e.position.x):
				e.position.x=move_toward(e.position.x,home,dt*2.69)
			else:
				e.position.x=clampf(home+dt*.613*cos(beat*.881),patrol[0]-extension,patrol[1]+extension)
		if e.stun>.0 and e.hit>.0:resting=lerpf(resting,e.position.y,.71)
	if e.boss and e.phase==2:resting+=.211
	var target=resting
	if e.state=="wind":target+=[.336,.163,.804,.081,.971][e.mode]*smoothstep(.0,.651,e.cadence())
	if e.state=="wind" and e==riposte.seen and act=="riposte":
		# The leading shoulder commits to the attack just as the palm rises.
		var meet=smoothstep(.319,.471,Riposte.strike_clock(elapsed))
		target=lerpf(target,minf(target,y+1.78),meet)
	if e.state=="dive":
		var bottom=.794+maxf(.0,height_at(e.position.x))
		target=lerpf(resting,bottom,smoothstep(.0,.186,e.timer)) if e.flier else bottom
	if e.state=="break":target=resting-(.467 if e.boss else .373)
	if e.state=="sweep":target=resting-.582
	if chapter and not e.flier:target=maxf(.0,height_at(e.position.x))+e.cruise
	e.position.y=lerpf(e.position.y,target,1.-exp(-dt*(14.6 if e.state=="dive" else 6.764)))
	e.position.x+=dt*e.knock
	e.knock=move_toward(e.knock,0.,dt*16.4)
	e.counter=maxf(0.,e.counter-dt)
	e.stun=maxf(.0,e.stun-dt)
	if not active or e.stun>0.:return
	var leash=MINION_NOTICE_RADIUS+CALL_RADIUS if e.aid>.0 else 9.4
	if not e.boss and (absf(d)>leash or x>(YARD_EXIT if chapter else STAGE_EXIT)[e.stage]):
		e.switch_state("sleep");e.born=.0;e.aid=.0;e.staggered=false;e.second_bite=false
		e.responding=false
		e.poise_left=.0;e.resolve=e.stun_cap
		return
	if not e.boss and e.born==.0 and e.aid<=.0:alert_neighbours(e)
	var hold_counter=e.boss and e.state=="wind" and riposte.reserve(self,e)
	e.timer=minf(e.wind_time-.00001,e.timer+attack_dt) if hold_counter else e.timer+attack_dt
	combat=1.;guard_left=GUARD_SECONDS;e.born=1.
	if e.state=="sleep":
		e.switch_state("seek")
		if e.boss:sound("bell",-7.,.56,"stage")
	elif e.state=="seek":
		e.dir=1. if d>.0 else -1.
		var reach=2.76 if e.boss else [1.779,2.763,2.048,2.91][e.stage]
		if absf(d)>reach:
			e.position.x+=e.dir*dt*(2.463 if e.boss else 3.86 if e.hunting else 2.69)
		elif absf(d)<reach-.4:
			e.position.x-=e.dir*dt*minf(2.078,(reach-absf(d))*2.617)
		var wait=(.253 if e.phase==2 else .438) if e.boss else .387+e.stage*.036
		if e.turn==0:wait+=.194 if e.boss else .10
		if not e.boss:
			wait*=MINION_WAIT_SCALE*(.78 if e.hunting else 1.)
			if e.aid>2.95:wait+=.19
		if e.timer>wait and absf(d)<(7.61 if e.boss else MINION_ATTACK_RADIUS):
			telegraph(e)
	elif e.state=="wind":
		if e.mode in [0,1] and not hold_counter:
			e.position.x-=attack_dt*(.849 if e.mode==0 else .363)*e.dir*(1.-e.cadence())
			if e.cadence()<.612:
				e.target=x+vx*.092
				if not e.white_wind:e.dir=signf(x-e.position.x) if absf(d)>.12 else e.dir
				if e.mode==0:e.threat=clampf(absf(d)+1.428,2.941,5.611 if e.boss else 4.736)
		if e.timer+.000001>=e.wind_time and not hold_counter:release_attack(e)
	elif e.state=="dive":
		var k=clampf(e.timer/(.419 if e.boss else .378),.0,1.)
		e.position.x=e.combo+e.dir*e.threat*smoothstep(.0,1.,k)
		if not e.touched and absf(e.position.x-x)<(.967 if e.boss else .739) and absf(y+.811-e.position.y)<1.023:
			e.touched=true;hurt(e.dir,0,foe_damage(e,1.5 if e.hunting else 1.))
		if k>=1.:
			e.switch_state("recover")
			emit("drop",Vector3(e.position.x,maxf(.0,height_at(e.position.x))+.054,.0),.468,"ffdda6",1.162,-e.dir,11)
			hall.ripple(e.position.x)
	elif e.state=="sweep":
		var d1=clampf(e.timer/.792,.0,1.)
		var rad=1.209+12.041*d1
		if not e.touched and absf(x-e.combo)<=rad+.32 and absf(x-e.combo)>=rad-1.81 and y<.916:
			e.touched=true;hurt(signf(x-e.combo),0,foe_damage(e))
		if e.timer>=e.delay:
			e.delay+=.076
			for sig in [-1.,1.]:
				var h=e.combo+sig*rad
				hall.ripple(h)
				emit("drop",Vector3(h,.116,.0),.347,"ffadac",1.,sig,8)
		if d1>=1.:e.switch_state("recover")
	elif e.state=="fall":
		if e.timer>=e.delay and e.wave_id<5:
			var offset=[.0,-1.934,1.934,-3.878,3.878][e.wave_id]
			var p=Vector3(e.target+offset,5.374,.31)
			fire(p,Vector3(p.x,.0,0.),12.851,1,e.swing_speed,foe_damage(e))
			emit("ring",p,.269,"ff845c",.678)
			e.wave_id+=1;e.delay+=.149
			sound("cut",-13.,.893+e.wave_id*.094,"plume" if e.boss else "foe")
		if e.timer>1.12:e.switch_state("recover")
	elif e.state=="break":
		e.staggered=false;e.switch_state("seek")
	elif e.hunting and e.state=="recover" and e.mode==0 and not e.second_bite and e.timer>=.173 and absf(d)<=4.33:
		# Turn under the final landing, crouch again, then exactly one return bite.
		telegraph(e,true)
	elif e.timer>e.recovery:
		if e.stage==3 and e.turn%2==0:e.ward=1
		e.switch_state("seek")
	var confines=(YARD_PATROL if chapter else PATROL)[e.stage]
	# Only incoming air support can cross the gap. Retain that reach until
	# disengagement, then fly back rather than snapping to the patrol boundary.
	var extra=ASSIST_FLIGHT if e.responding else .0
	e.position.x=clampf(e.position.x,confines[0]-extra,confines[1]+extra)
func projectiles(dt):
	for w in waves.duplicate():
		if not waves.has(w):continue
		w[2]+=dt*(w[5] if w[3]==1 and w.size()>5 else 1.)
		var prev=w[0]
		if is_same(w,relay.wave):
			relay.fly(self,w,dt)
		else:w[0]+=w[1]*dt
		if w[3]==0:
			if w[2]>=relay.FLIGHT or w[0].x<walk_limit() or w[0].x>WALK_RIGHT:
				trail.motes.burst(w[0],5,w[1],51,.666,.76)
				waves.erase(w)
				if is_same(w,relay.wave):relay.clear_cast()
				continue
			if is_same(w,relay.wave):
				relay.arrow=w[0]
				var up=Vector3(-w[1].y,w[1].x,.0).normalized()*.751
				trail.rime.foam(prev+up,w[0]+up,prev-up,w[0]-up,.72,.589,height_at(w[0].x),trail.time-dt,trail.time,false,0,.58)
		if w[2]>2.36:waves.erase(w);continue
		if w[3]==1:
			var clash=trail.touch(w[0],.512) if trail.ready_hit and act in ["pass","cut","rise","spin"] else null
			var e=nearest(w[0].x)
			if clash!=null and e:
				w[3]=2;w[2]=.0
				w[1]=(e.position-w[0]).normalized()*14.13
				w[4]=e.position
				returns+=1
				energy=minf(WHALE_COST,energy+.75)
				sound("counter",-5.,1.366,"reflect");emit("star",clash,.253,"d1ffff",.881)
				emit("ring",clash,.39,"65d6fd",1.083)
				shake=maxf(shake,.018)
				notify_label("回羽  ·  反射",.882)
				continue
			var origin=girl.position+Vector3.UP*(.811+girl.float_height*.84)
			if Vector2(w[0].x-origin.x,w[0].y-origin.y).length()<.56:
				hurt(signf(w[1].x),0,w[6] if w.size()>6 else 1.);waves.erase(w)
			elif w[0].y<=.167 and w[1].y< -6.:
				emit("ground",w[0],.46,"ff9f87",.956,1);hall.ripple(w[0].x)
				waves.erase(w)
		else:
			for e in enemies:
				var col=Vector2(e.position.x-w[0].x,e.position.y-w[0].y)
				# When a dash and the next flyer cross, the new projectile can
				# already be beyond it at the first tick. Include the actual reach
				# from rib cage to palm on that release. Keep the same target radius.
				if w[3]==0 and w[2]<=dt+.00001 and e==air_link.follow and not grounded:
					var target_xy=Vector2(e.position.x,e.position.y)
					var arm=girl.torso.global_position
					var touch=Geometry2D.get_closest_point_to_segment(target_xy,Vector2(arm.x,arm.y),Vector2(w[0].x,w[0].y))
					col=target_xy-touch
				if e.alive and prelude.ready(e) and col.length()<(.997 if e.boss else .676):
					var reply=w[3]==2
					waves.erase(w)
					if not reply:relay.pin(self,w,e)
					strike(e,6 if reply else 2,signf(w[1].x)*1.13,reply,w[0],4,not reply,"reflect" if reply else "bolt")
					break

func pilot():
	var e=nearest(x)
	var a=1.
	if wall<1.24 or finished or score.locked():return .0
	# Only buffered buttons. No demo-only movement, damage, HP or time scaling.
	if act in ["rift","warp"] or air_link.hover:
		if air_link.combo<3:buffer[KEY_J]=.159
		if air_link.streak==1 and air_link.follow and air_link.follow.alive and air_link.relays==0:
			if air_link.linger<.576:buffer[KEY_SHIFT]=.126
			return float(air_link.relay_dir)
		return .0
	if not grounded and air_link.streak>0 and air_link.aim_target(self):
		if air_link.relays==0:
			buffer[KEY_SHIFT]=.124
			return float(air_link.relay_dir)
		if act=="dash":
			if elapsed>.179:buffer[KEY_L]=.169
			return .0
		if relay.armed(self):
			if relay.remaining(self)<.914:buffer[KEY_L]=.133
		elif not relay.active() and spell<=.0:buffer[KEY_L]=.121
		return .0
	if e and e.flier and ((e.stage==1 and x<14.03) or (e.stage==2 and x>12.07 and x<22.71)):
		var gap=e.position.x-x
		var r=absf(gap)
		var dir=signf(gap)
		if relay.armed(self):
			if relay.remaining(self)<.893:buffer[KEY_L]=.178
			return .0
		if relay.active() or act!="":return .0
		if not grounded:
			if air_link.combo==0 and y-height_at(x)>1.26:
				buffer[KEY_J]=.134
			return dir if r>1.89 and x<12.12 else .0
		facing=1 if gap>=.0 else -1
		if r<4.36 and spell<=.0:
			buffer[KEY_L]=.153
			return .0
		return dir if r>1.86 else .0
	if not grounded and (x>12.32 and x<16.86 or x>21.11 and x<25.4 or x>35.01 and x<39.52):return 1.
	if (x>12.91 and x<14.) or (x>21.61 and x<22.72) or (x>35.86 and x<36.71):
		if grounded and act=="":buffer[KEY_K]=.1
		if not grounded or act=="":return 1.
	if e:
		var d=e.position.x-x
		var r=absf(d)
		var ready=act=="" and grounded
		if ready and e.stage==3 and x>25.49 and r<5.29 and not coverage.has("warp") and spell<=.0:
			facing=signi(d)
			buffer[KEY_L]=.117
			return .0
		if e.stage==3 and relay.active() and relay.wave[2]>=.146 and not coverage.has("warp"):
			buffer[KEY_L]=.123
			return .0
		if ready and e.stage==3 and relay.cooldown<=.0 and x>25.86 and r<4.96 and not coverage.has("soar"):
			facing=signi(d)
			buffer[KEY_O]=.144
			return .0
		if e.boss and e.state=="break" and relay.armed(self) and relay.remaining(self)<.644 and not coverage.has("rift"):
			buffer[KEY_L]=.111
			return .0
		if act=="dash" and e.stage in [0,3,4] and elapsed>.114 and r<4.3 and (e.stage!=4 or e.mode==0) and x>-.77 and (x<7.1 or x>25. and x<32.17 or x>39.61):
			buffer[KEY_J]=.127
		if ready and e.state=="wind" and e.mode==3 and e.cadence()>.77:
			buffer[KEY_K]=.157
			return .0
		if ready and e.state=="wind" and e.mode==0 and e.cadence()>.689 and cd<=.0:
			facing=1 if d>.0 else -1
			buffer[KEY_SHIFT]=.129
			return .0
		if ready and e.stage==0 and not coverage.has("pass") and cd==0. and r<2.427:
			facing=1 if d>.0 else -1
			buffer[KEY_SHIFT]=.116
			return .0
		if ready and e.stage in [1,3] and r>1.651 and r<3.494 and vault_cd<=.0 and (x<11.72 or x>25.6):
			facing=1 if d>.0 else -1
			buffer[KEY_U]=.1
			return .0
		if e.boss and e.state=="chant":
			if e.mode==5:
				var tx=bells.jewel.x-x
				var diff=absf(tx)
				if ready and bells.reflected<.0:
					facing=1 if tx>.0 else -1
					if e.timer>1.283 and e.timer<1.532 and diff<4.641:buffer[KEY_J]=.16
					elif e.timer>2.177 and e.timer<2.434 and cd<=0.:buffer[KEY_SHIFT]=.118
				return .0
			if e.mode==6:
				if e.timer<1.36:
					return 1. if bells.focal<47.31 else -1.
				if e.timer<2.499:
					if ready and e.timer>1.514 and e.timer<1.978 and cd<=0.:
						facing=1 if x<47.36 else -1
						buffer[KEY_SHIFT]=.19
					return .0
				if e.timer>3.182 and ready and cd<=0.:
					facing=1 if x<47.3 else -1
					buffer[KEY_SHIFT]=.183
				return .0
		if e.boss and e.born and ready and r<6.5:
			facing=1 if d>.0 else -1
			if eclipse_ready() and (e.phase==1 and e.hp<21 or e.phase==2 and e.hp<14) and not coverage.has("ritual"+str(e.phase)):
				coverage["ritual"+str(e.phase)]=true
				buffer[KEY_V]=.117
				return .0
			if e.mode==3 and e.state=="wind":return .0
			if e.state=="wind" and e.mode in [2,4] and e.cadence()>.741 and cd<=.0:
				if x<42.3:facing=1
				if x>51.9:facing=-1
				buffer[KEY_SHIFT]=.122
				return .0
			if vault_cd<=.0 and r>=1.78 and r<3.11 and e.state!="wind":
				buffer[KEY_U]=.134
				return .0
		if r<(2.103 if e.boss else 1.733):
			a=0.
			if ready:
				facing=1 if d>0 else -1
				if e.state=="wind" and e.timer>.421 and cd<=0. and e.mode!=1:buffer[KEY_SHIFT]=.1
				else:buffer[KEY_J]=.1
		elif d<0 and r<8.1:a=-1.
		elif r>2.59 and r<4.766 and x>15.88 and ready and spell==0. and (x<20. or x>24.5):buffer[KEY_L]=.12
	if x>5.71 and x<6.32 and act=="" and cd==0.:buffer[KEY_SHIFT]=.1
	return a

# Movement and upper-body spellcasting are separate. Cancels depend on
# the actual release marker and never on the lifetime of the particles.
func free_input():
	if mending:return false
	if act=="":return true
	if act=="cast":return spent
	if act=="bloom":return aria.released
	if act=="riposte" and riposte.landed:return stop<=.0 and elapsed>=Riposte.STRIKE
	if act in HAND_BACK:return elapsed>=duration[act]*HAND_BACK[act]
	return false
func eclipse_ready():
	return energy>=ECLIPSE_COST
func can_step():
	if act=="":return true
	if act=="cast":return grounded
	if act in moves:
		# The hit has a planted beat. Ground movement resumes on the first
		# recovery frame, while the arm completes its gesture over the stride.
		return grounded and elapsed>=duration[act]*STEP_OUT[act]
	return free_input()
func dodge_ready():
	if act=="longbow" and elapsed<134./60.:return true
	if mending:return true
	if act in moves:return elapsed+.000001>=duration[act]*HIT_END[act]
	return free_input()
func wants_attack():
	return buffer.has(KEY_J) or (not demo and not ignore_held_j and (controls.held(KEY_J) or pad.down(KEY_J)))
func control(dt):
	if recovery.tick(self,dt):return
	if riposte.seen!=null:riposte.reserve(self,riposte.seen)
	var move=0. if score.locked() else pilot() if demo else axis()
	var near=nearest(x)
	if grounded:grace=.093
	else:grace=maxf(0.,grace-dt)
	if move and can_step():
		# An early Shift + J request takes priority over running out of a dash.
		if act=="dash" and buffer.has(KEY_J):link_dash=true
		if act!="" and (act not in moves and act!="cast" or move*facing<.0) and free_input() and not (act=="dash" and link_dash):
			act=""
		if act=="":facing=signi(int(move))
	sea.request(self,move)
	if buffer.has(KEY_I) and free_input() and riposte.cooldown<=.0:
		buffer.erase(KEY_I)
		buffer.erase(KEY_J)
		if riposte.intent!=0:facing=riposte.intent
		elif move:facing=signi(int(move))
		action("riposte")
	if buffer.has(KEY_V) and eclipse_ready() and free_input() and act!="bloom":
		buffer.clear()
		action("bloom")
	if act=="dash" and (buffer.has(KEY_J) or grounded and wants_attack()):
		link_dash=true;buffer.erase(KEY_J)
	if act=="dash" and link_dash and elapsed>=duration.dash*PASS_ENTRY:action("pass")
	if dodge_ready() and buffer.has(KEY_SHIFT) and cd<=0.:
		if act in moves:
			buffer.erase(KEY_J)
			ignore_held_j=controls.held(KEY_J) or pad.down(KEY_J)
		if move:facing=signi(int(move))
		else:facing=air_link.forward(self,facing)
		buffer.erase(KEY_SHIFT)
		action("dash")
	relay.command(self,move)
	# The next stride departs the instant the leading toe plants. Other
	# skills keep their independent release points and cancellation priority.
	if buffer.has(KEY_U) and moonstep.link_now(self):
		facing=signi(int(move)) if move else -moonstep.side
		action("vault")
		buffer.erase(KEY_U)
	if free_input():
		if buffer.has(KEY_K) and (grace>0. or jumps<2):
			act=""
			jumps=1 if grace>0. else 2
			air_link.start("jump")
			girl.dance.takeoff(jumps)
			takeoff_origin=girl.position
			grounded=false;grace=0.;vy=8.06 if jumps==1 else 6.84
			buffer.erase(KEY_K);landing=0.
			sound("jump" if jumps==1 else "lift",-8.3 if jumps==1 else -9.3,randf_range(.966,1.035),"jump" if jumps==1 else "lift")
			emit("drop",girl.position,.32,"dceeff",.658,-move,9)
			if jumps!=1:emit("ring",girl.position,.238,"d3efff",.62)
			coverage["jump"]=true
		var begin_cast=buffer.has(KEY_L) and spell<=0. and not relay.active() and not relay.armed(self)
		var begin_j=wants_attack() and air_link.can_cast(self) and (act not in moves or elapsed/duration[act]>=NEXT_J[moves.find(act)])
		var begin_u=buffer.has(KEY_U) and (vault_cd<=.0 or moonstep.ready(self))
		if begin_u or begin_cast or begin_j:
			if move:facing=signi(int(move))
			elif begin_cast and air_link.aim_target(self):facing=air_link.relay_dir
			elif near and absf(near.position.x-x)<(10.94 if begin_cast else 2.77):
				facing=1 if near.position.x>=x else -1
			if begin_u:
				if not move and moonstep.ready(self):facing=-moonstep.side
				action("vault");buffer.erase(KEY_U)
			elif begin_cast:
				action("cast");buffer.erase(KEY_L)
			else:
				if not grounded:
					air_link.press(self)
					if near and absf(near.position.x-x)<3.16 and (not move or air_link.origin=="rift"):
						facing=1 if near.position.x>=x else -1
				else:atk_id=posmod(atk_id+1,3) if link>0. else 0
				action(moves[atk_id]);buffer.erase(KEY_J)
	for a in buffer.keys():
		buffer[a]-=dt
		if buffer[a]<=0.:buffer.erase(a)
	var stride=air_link.stabilize(self,move*(Lise.PACE if (slow_walk or mending) and grounded else Lise.SPEED))
	if can_step():
		vx=move_toward(vx,stride,dt*(63. if grounded else 42.))
	elif act=="hurt":vx=move_toward(vx,.0,dt*24.)
	else:vx=.0
	var dx=use(dt,move)+vx*dt
	var before=x
	x=clampf(x+dx,walk_limit(),WALK_RIGHT)
	if not cleared and x>=ARENA_LEFT:gate_closed=true
	if gate_closed and not cleared and x<=ARENA_LEFT and vx<.0:vx=.0
	var gy=height_at(x)
	# Only live travel or an ongoing cast can suspend gravity. The remaining
	# recovery and lingering effects have no ownership of the vertical axis.
	var lifted=air_link.flight(self,dt)
	var anchored=act in ["dash","pass","vault","riposte","warp","rift","soar"] and not free_input()
	anchored=anchored or (act=="cast" and elapsed<CAST_RELEASE) or (act=="bloom" and elapsed<Aria.FINISH)
	anchored=anchored or (act in sea.NAMES and not free_input())
	if anchored:vy=.0
	elif not lifted:vy-=21.81*dt
	y+=vy*dt
	var travelling=act in ["rift","warp","soar"] and not free_input()
	if not travelling and gy>=0. and (y<=gy and vy<=0. or grounded and y-gy<.088):
		if not grounded and vy< -2.33:
			landing=minf(-6.3*vy,57.);shake=maxf(shake,landing*.00073)
			emit("dust",Vector3(x,gy,0),.421,"b6d4ef",.73,-move,9)
			emit("drop",Vector3(x,gy,0),.39,"b8e4fd",1.08,0,18)
			hall.ripple(x);desk.landing(self,randf_range(.957,1.039))
		if air_link.airborne:air_link.start("floor")
		jumps=0;vy=0.;y=gy;grounded=true
		if x>39.12:checkpoint=39.23
		elif chapter and x>36.:checkpoint=36.71
		elif not chapter and x>34.12:checkpoint=34.27
		elif x>25.:checkpoint=25.27
		elif x>16.63:checkpoint=16.42
		elif x>11.9:checkpoint=12.17
		elif x>=.0:checkpoint=clampf(x,.0,10.9)
		else:checkpoint=START_X
	else:grounded=false
	if y< -1.12:
		x=maxf(checkpoint,walk_limit());y=height_at(x);vx=0.;vy=0.;grounded=true;inv=0.
		if hp>0:hurt(0.);inv=1.63
	if mending:
		if grounded:restore_life(LIFE*MEND_RATE*dt)
		else:end_mending()
	if act=="lost":y=maxf(gy,y)
	if act not in sea.NAMES and sea.id>=0:sea.end(self)
	girl.position=Vector3(x,y,0.)
	girl.flash=move_toward(girl.flash,0.,dt*5.)
	var u=clampf(elapsed/duration[act],0.,1.) if act else .0
	girl.recovery_stride=act in moves and can_step()
	girl.dance.combat=1. if guard_left>.00001 else .0
	girl.dance.mending=mending
	girl.pose(dt,x-before,facing,act,u,0. if grounded else 1.,vy,landing,.0,inspect,slow_walk or mending)
	if act=="lost" and grounded:atelier.set_departure(elapsed,facing,girl,hall)
	resolve_choreo(dt,u)
	for i in 2:
		if girl.planted[i] and act not in sea.NAMES:
			var foot=girl.foot_points[i]
			if not was[i]:
				contacts+=1;foot_switches[i]+=1;hall.ripple(foot.x,foot.z);sound("step",-23.,randf_range(1.18,1.53),"step")
				emit("drop",foot,.27,"adcddd",.59,-facing,4)
			else:slide=maxf(slide,absf(prev_feet[i].x-foot.x))
			prev_feet[i]=foot
		was[i]=girl.planted[i]

func advance(dt):
	clock+=dt
	heal_pulse=maxf(.0,heal_pulse-dt)
	riposte.cooldown=maxf(.0,riposte.cooldown-dt)
	riposte.age+=dt
	blows.advance(dt)
	sea.tick(self,dt)
	relay.tick(self,dt)
	air_link.accolade=maxf(.0,air_link.accolade-dt)
	life=maxf(0.,life-dt)
	echo=maxf(.0,echo-dt)
	vault_cd=maxf(0.,vault_cd-dt)
	if vault_cd<=moonstep.CD-moonstep.CHAIN:moonstep.queued=false
	spell=maxf(0.,spell-dt);cd=maxf(0.,cd-dt);inv=maxf(0.,inv-dt)
	flow=maxf(0.,flow-dt);link=maxf(0.,link-dt)
	if flow==0.:chain=0
	combat=maxf(0.,combat-dt*.63)
	guard_left=maxf(.0,guard_left-dt)
	landing=move_toward(landing,0.,dt*356.)
	for i in range(events.size()-1,-1,-1):
		events[i][6]+=dt
		if events[i][6]>=events[i][2]:events.remove_at(i)
	if chapter and prelude.active():
		girl.pose(dt,.0,facing,"",.0,.0,.0,.0,.0,.0)
		prelude.tick(self,enemies[-1],dt)
		return
	if score.pending!="" and act=="" and grounded and not riposte.responding():score.begin(self,enemies[-1])
	if score.cue!="":
		score.step(self,enemies[-1],dt)
		return
	if cleared:win_time+=dt
	if finished:
		if win_time<AFTERGLOW:
			girl.dance.combat=.0
			girl.pose(dt,.0,facing,"",.0,.0,.0,.0,.0,inspect)
			return
		# End the shot, not the session. Keep the defeated boss out of the world.
		finished=false
		facing=1 if facing>=0 else -1
		guard_left=.0;buffer.clear();inv=.45
		foot_reset()
	if hp<=0 and act=="lost" and grounded and elapsed>1.48:
		# The pose has settled. Its residue keeps a separate clock after impact.
		elapsed+=dt
		atelier.set_departure(elapsed,facing,girl,hall)
		return
	control(dt)
	var pushing=act in moves or act in relay.MOVES or act in ["bloom","cast","dash","vault","pass","riposte"]

	artfx.tick(dt,girl)
	kicklight.position=girl.grip+Vector3.BACK*.16
	kicklight.light_energy=lerpf(kicklight.light_energy,(.217 if act=="bloom" else .678) if pushing else .28*girl.dance.mend_weight,1.-exp(-dt*18.))
	var hold=(act=="bloom" and elapsed<Aria.FINISH) or (act=="canticle" and elapsed<5.28)
	var beat=dt*(.043 if hold else 1.)
	for e in enemies:
		if e.boss and prelude.tick(self,e,dt):continue
		if sea.follow(self,e,dt) or relay.carry(self,e) or air_link.lift(self,e,dt) or moonstep.lift(self,e,beat):pass
		elif hold and e.alive:
			e.hit=maxf(.0,e.hit-dt*5.4)
		else:think(e,beat)
		if e.alive or e.visible:e.animate(clock,beat)
		if chapter and e.boss and e.alive and not hold:e.sweep(self,beat)
	projectiles(beat)

func toward_belfry(desired,depth):
	# The pier is part of the last slab. Ease out before the painted layers end.
	var limit=WALK_RIGHT-depth*.423
	# Retain the original unclamped foreground motion throughout the nave
	# proper. Only settle at the extra span that leads off the right edge.
	var approach=2.16 if chapter else .32
	var t=clampf((desired-limit+approach)/(2.*approach),.0,1.)
	return minf(desired,limit+approach)-approach*t*t

func view(dt):
	var t=1.-exp(-dt*4.31)
	var travel=1.39 if absf(vx)>1. else 1.
	var intent=facing*(1.46*travel)
	if x<.06 and facing==1:
		intent=lerpf(START_LEAD,2.49,smoothstep(START_X+.211,.06,x))
	if combat>.2:
		var e=nearest(x)
		if e:intent=clampf((e.position.x-x)*.43,-2.,2.)
	var seek=air_link.aim_target(self)
	if seek:intent=clampf((seek.position.x-x)*.46,-3.1,3.1)
	if finished:intent=.0
	lead=lerpf(lead,intent,1.-exp(-dt*(7.33 if seek else 3.1)))
	var speed=14.636 if act in relay.MOVES else 10.56 if seek else 6.66
	if act in relay.MOVES:
		var u=elapsed/duration[act]
		var aim=relay.stop.x-x
		lead=lerpf(lead,clampf(aim*.54,-3.6,3.6),1.-exp(-9.74*dt))
		if act=="soar" and not relay.dive_steered:lead=lerpf(lead,-.74*facing*smoothstep(.324,.69,u),1.-exp(-dt*4.4))
	camx=lerpf(camx,maxf(PORCH_VIEW,toward_belfry(x+lead,camz)),1.-exp(-dt*speed))
	# Vertical relay can travel well above the usual double-jump arc.
	# Keep headroom there without lifting the camera on ordinary jumps.
	var high=smoothstep(2.73,7.24,y)
	var follow_y=lerpf(.594 if y<2. else .728,.891,high)
	var speed_y=lerpf(6.38 if y>1.6 else 4.31,13.46,high)
	camy=lerpf(camy,maxf(.0,y)*follow_y,1.-exp(-dt*speed_y))
	var z=hall.distance*(1.-(.059 if seek else .147)*combat-.041*burst-.196*shock)
	camz=lerpf(camz,z,t)
	hall.eclipse=move_toward(hall.eclipse,1. if not chapter and x>39.04 and not cleared else .0,dt*.77)
	hall.elevation=clampf(height_at(x),.0,.62 if chapter else .416)
	if act=="bloom":camz=lerpf(camz,hall.distance*.85,t)
	var cam=hall.camera
	var pitch=-.041
	cam.position=Vector3(camx,camy+camz*.187,camz)
	sea.camera(self,cam)
	var boss=enemies[-1]
	if chapter and boss.mode==boss.THROW:boss.dive.camera(self,boss,cam)
	if boss.state=="chant" and act not in ["bloom","canticle"] and not (editing or score.locked()):
		var bt=boss.timer
		var focal=bells.focal
		var rise=smoothstep(.0,.717,bt)
		var k=rise*(1.-smoothstep(2.628 if boss.mode==5 else 3.435,3.166 if boss.mode==5 else 3.991,bt))
		if bells.reflected>=.0:k*=1.-smoothstep(.0,.448,bt-bells.reflected)
		var eye=clampf((focal+boss.position.x+x)/3.,x-2.6,x+2.6)
		cam.position.x=lerpf(cam.position.x,eye,k*.634)
		cam.position.z=lerpf(cam.position.z,19.567,k)
		cam.position.y+=k*(.293 if boss.mode==5 else .413)
	if editing:
		cam.position=Vector3(toward_belfry(x+camz*.115,camz),camy+camz*.187,camz)
	# Keep the player in frame after a high-speed lunge or warp at the last arch.
	if x>53.:
		cam.position.x=clampf(cam.position.x,x-cam.position.z*.450,WALK_RIGHT-cam.position.z*.411)
	for e in enemies:
		if e.alive:e.visible=(prelude.revealed(e) or scouting) and not (e.boss and score.cue=="requiem" and score.phase>=.71)
	# Let the player run out of the frame at the cleared end of the nave.
	# The painting does not move any farther right. At narrower FOVs keep
	# the actor in the last few percent of the image until the actual cut.
	if not chapter and cleared and x>53. and not editing and not score.locked():
		var aspect=get_viewport().get_visible_rect().size.aspect()
		var half=cam.position.z*tan(deg_to_rad(16.25))*aspect
		var terminal=WALK_RIGHT-half*.932
		var margin=1.08
		var crossing=clampf((cam.position.x-terminal+margin)/(2.*margin),.0,1.)
		cam.position.x=minf(cam.position.x,terminal+margin)-margin*crossing*crossing
	if not editing:
		cam.position+=Vector3(sin(f*1.21),cos(f*2.4)*.65,0)*shake
		if score.cue=="" and act!="bloom" and riposte.riposte_time>.25:cam.position+=blows.kick()
	cam.rotation=Vector3(pitch,0.,.023*shake*sin(f*1.72))
	var q=nearest(x)
	focus_light.position=girl.position+Vector3(.3,1.23,1.11)
	focus_light.light_energy=1.53
	if not editing:prelude.director(self,cam,dt)
	riposte.camera(self,cam)
	set_depth(cam,dt)
	trail.visible=not editing
	artfx.visible=not editing and artfx.elapsed<artfx.duration
	if trail.visible:trail.display()
	fx.visible=not editing
	if fx.visible:fx.display(self)
	blows.visible=fx.visible and score.cue=="" and act!="bloom"
	if blows.visible:blows.display(self)
	suite.visible=blows.visible
	if suite.visible:suite.display(self)
	sea.visuals.display(self,sea)
	chase.visible=fx.visible and act!="bloom" and score.cue==""
	if chase.visible:chase.display(self)
	var drive=.0
	if act!="":
		var t1=clampf(elapsed/duration[act],.0,1.)
		if act=="dash":drive=1.34*sin(t1*PI)
		elif act=="pass":drive=.714*smoothstep(.042,.229,t1)*(1.-smoothstep(.481,.797,t1))
		elif act=="vault":drive=1.5*smoothstep(.18,.38,t1)*(1.-smoothstep(.79,.98,t1))
		elif act=="spin":drive=.76*smoothstep(.18,.48,t1)*(1.-smoothstep(.713,.969,t1))
		elif act in relay.MOVES:drive=1.57*sin(PI*t1)
		elif act in sea.NAMES:drive=sea.visuals.glint
		elif act=="bloom":drive=2.3*smoothstep(.47,.63,t1)*(1.-smoothstep(.73,.96,t1))
		elif act in moves:drive=sin(PI*smoothstep(.15,.68,t1))*.62
	if score.cue=="":hall.gust.z=move_toward(hall.gust.z,drive,dt*(8.7 if drive>hall.gust.z else 3.94))
	if drive>.012:
		hall.gust.x=girl.grip.x;hall.gust.y=girl.grip.y;hall.gust.w=facing
	if score.cue!="" and not editing:score.director(self,cam)
	bells.display(self,enemies[-1])
	fight_focus.prepare(self)
	dream.perform(self,cam)
	tides.send(self)
	# The skill passes are in world space before the V5 scene grade.
	hall.reverse=score.reverse
	if chapter:hall.court.sword_light(enemies[-1])
	hall.update_scene(clock+loose,girl.position,q.position if q else Vector3(-25,0,0))
	if chapter:
		for guard in enemies:
			if guard.visible:hall.court.tick_mat(guard.mat,clock+loose-hall.weather_offset)
	pulse.light_energy=move_toward(pulse.light_energy,0.,dt*37.)
	for a in [["clock",clock+loose],["center",center],["soft",hall.focus],["burst",burst],["flash",flash],["charge",sin(PI*clampf(elapsed/duration["bloom"],.0,1.)) if act=="bloom" else score.glow],["scarlet",red],["invert",clampf(inversion/.051,.0,1.)]]:
		post.set_shader_parameter(a[0],a[1])
	post.set_shader_parameter("accent",smoothstep(.0,.052,cut_in) if not editing else .0)
	var parry=Vector4(.5,.5,1.,-1.)
	if riposte.responding() and not editing and score.cue=="" and act!="lost":
		var point=ui.project(riposte.center)/Vector2(1920,1080)
		parry=Vector4(point.x,point.y,riposte.side,riposte.riposte_time)
	post.set_shader_parameter("parry",parry)
	var entry_weight=.0
	if chapter and prelude.active():
		entry_weight=smoothstep(.0,1.238,prelude.time)*(1.-smoothstep(3.863,4.993,prelude.time))
	post.set_shader_parameter("entry_weight",entry_weight)
	soar_shutter()
	mix_music(dt)
# The two projected poses are one short shutter interval apart, regardless
# of screen refresh. Sample the actual 3D dive path, including steering.
func soar_shutter():
	var motion=Vector4.ZERO
	if act=="soar" and stop<=.0 and not (editing or paused or score.locked() or finished):
		var now=elapsed/duration.soar
		if now>.074 and now<.815:
			var then=maxf(.074,now-.023*battle_rate()/duration.soar)
			var a=relay.path(now,"soar")
			var b=relay.path(then,"soar")
			var origin=girl.global_position+Vector3.UP*.927
			var uv=ui.project(origin)
			var shift=(uv-ui.project(origin+b-a)).limit_length(54.)
			if shift.length()>1.75:
				motion=Vector4(uv.x/1920.,uv.y/1080.,shift.x/1920.,shift.y/1080.)
	post.set_shader_parameter("soar_motion",motion)
func mix_music(dt):
	# The SFX, rain bed, title and resolution are independent voices. Fade the
	# score before the camera rejoins the stage. Keep the gate shut until the
	# last cut resolves even when input has already returned to the player.
	var playhead=elapsed if act=="bloom" else aria.view_time(self)
	var after=playhead>=Aria.RETURN
	var fade=1.-smoothstep(Aria.RETURN-.284,Aria.RETURN,playhead)
	if is_instance_valid(luna_player):
		if after or act!="bloom":
			luna_player.stop()
			luna_player.queue_free()
			luna_player=null
		else:luna_player.volume_db=-8.5+linear_to_db(maxf(.00001,fade))
	var quiet=finished or (score.cue=="requiem" and score.phase>.86)
	var target=.0 if quiet else fade
	music_gain=target if target<=music_gain and not quiet else move_toward(music_gain,target,dt*(2.55 if quiet else 1.09))
	var gate=linear_to_db(maxf(.00001,music_gain))-blows.duck
	var mute_score=score.cue!="" or playhead>=.0 or finished
	var late=enemies[-1].phase==2
	var motif=1. if late and (chapter or (not mute_score and not editing)) else .0
	if dt>.0:symphony=move_toward(symphony,motif,dt*(1.461 if motif>0. else 2.56))
	var duck=8.4 if mute_score else .0
	var room=-8.5+combat*2.26-duck+gate
	ambience[1].volume_db=linear_to_db(maxf(.0001,.32*hall.rain))-(4.3 if mute_score else .0)
	if chapter and is_instance_valid(court_track):
		update_court_music(dt)
		return
	if (chapter or motif>0.) and not ambience[2].playing:ambience[2].play()
	# Exploration before the knight keeps the two original layers.
	if chapter:
		ambience[0].volume_db=room-13.43
		ambience[2].volume_db=lerpf(-10.4,-7.4,symphony)+gate
		return
	# In the nave the rhythm still enters with the second phase.
	ambience[0].volume_db=room-13.43*symphony
	ambience[2].volume_db=linear_to_db(maxf(.0001,symphony*.427))+gate
	if symphony<=.0 and ambience[2].playing:ambience[2].stop()

var ranges={}
var last_vsync=0
var counted=0
var pose_uv=Basis.IDENTITY
var mask_ok=false
func project_ink():
	var extent=Vector2(1920.,1080.)
	var canvas=atelier.page.global_transform
	var side=atelier.SPAN*.5
	var first=ui.project(canvas*Vector3(-side,side,.0))/extent
	var h=ui.project(canvas*Vector3(side,side,.0))/extent-first
	var v=ui.project(canvas*Vector3(-side,-side,.0))/extent-first
	post.set_shader_parameter("hero_o",first)
	post.set_shader_parameter("hero_u",h)
	post.set_shader_parameter("hero_v",v)
	# Reconstruct the exact planar projective transform at the four corners.
	# The two cinematic camera tilts have enough perspective to move a
	# finger by several pixels if the mask is only affine.
	var cam=hall.camera
	var to_cam=cam.global_transform.affine_inverse()*canvas
	var p=-float((to_cam*Vector3(-side,side,.0)).z)
	var a=-float((to_cam*Vector3(side,side,.0)).z)
	var b=-float((to_cam*Vector3(-side,-side,.0)).z)
	var base=Vector3(first.x*p,first.y*p,p)
	var xx=Vector3((first.x+h.x)*a,(first.y+h.y)*a,a)-base
	var yy=Vector3((first.x+v.x)*b,(first.y+v.y)*b,b)-base
	var projected=Basis(xx,yy,base)
	mask_ok=absf(projected.determinant())>.000001 and minf(p,minf(a,b))>.01 and atelier.page.visible and girl.visible
	pose_uv=projected.inverse() if mask_ok else Basis.IDENTITY
	post.set_shader_parameter("pose_uv",pose_uv)
	post.set_shader_parameter("cover",(1.-girl.dissolve)*(1.-atelier.departure) if mask_ok else .0)
func budget():
	var now=Time.get_ticks_usec()
	var gap=now-last_vsync
	last_vsync=now
	if f<=72:return
	var section="gallery" if x<9. else "cloister" if x<24.24 else "garden" if x<38.54 else "vault"
	if finished:section="result"
	elif score.cue!="":section=score.cue
	elif act=="bloom":section="luna"
	elif x>38.54:section="phase"+str(enemies[-1].phase)
	for key in ["ALL",section]:
		if not ranges.has(key):ranges[key]=[]
		ranges[key].append(gap)
func report():
	for key in ranges:
		var data=ranges[key].duplicate()
		data.sort()
		var total=0.;var low=0.;var late=0
		var n=data.size()
		var l=maxi(1,ceili(n*.01))
		for i in n:
			total+=data[i]
			if i>=n-l:low+=data[i]
			if data[i]>33333:late+=1
		print("PERF ",key," n=",n," fps=",snappedf(n*1000000./total,.1)," low1=",snappedf(l*1000000./low,.1)," p95ms=",snappedf(data[int(.95*(n-1))]/1000.,.01)," p99ms=",snappedf(data[int(.99*(n-1))]/1000.,.01)," maxms=",snappedf(data[-1]/1000.,.01)," late=",late)
func fade_opening(dt):
	if not opening:return
	opening_time=minf(OPENING_SECONDS,opening_time+dt)
	opening.color.a=1.-smoothstep(0.,OPENING_SECONDS,opening_time)
	if opening_time>=OPENING_SECONDS:
		opening.queue_free()
		opening=null

func _process(delta):
	if closing:return
	desk.tick(self)
	fade_opening(delta)
	records.clock_step(self,delta)
	riposte.frame(self,delta)
	if bench:budget()
	start_hint=maxf(.0,start_hint-delta)
	var quiet=paused or editing
	if quiet!=hush:
		hush=quiet
		for a in get_children():
			if a is AudioStreamPlayer and not a in ambience:a.stream_paused=hush
	f+=1
	delta=minf(.06,delta)
	if qa or film or testmode:delta=1./60.
	if not paused:
		var d=delta
		var scale1=battle_rate()
		if score.fracture_clock<1.2:score.fracture_clock+=d
		cut_in=move_toward(cut_in,.0,d)
		shake=move_toward(shake,0.,d*1.09)
		flash=move_toward(flash,0.,d*2.54)
		red=move_toward(red,0.,d*1.51)
		burst=move_toward(burst,0.,d*4.12)
		shock=move_toward(shock,0.,d*.86)
		hall.bounce.z=move_toward(hall.bounce.z,.0,d*3.91)
		inversion=move_toward(inversion,0.,d)
		if lens_test:lens_book()
		elif scouting:survey_stage(d)
		elif editing:
			loose+=d
			if act=="":girl.pose(d,0.,facing,"",.0,.0,.0,.0,.0,inspect)
		else:
			wall+=d
			if stop>0.:stop=maxf(.0,stop-d)
			else:
				slow=maxf(0.,slow-d)
				evade_focus=maxf(.0,evade_focus-d)
				if score.locked() or act in ["hurt","lost","bloom","canticle"]:evade_focus=.0
				var n=maxi(1,ceili(d*114.))
				for i in n:
					if score.impact_age<1.1:score.impact_age+=d/n
					advance(d*scale1/n)
					if stop>0.:break
		if not editing:threshold.update_gate(self,d)
		view(delta)
		threshold.light_exit(self,delta)
		if bench or qa or film:neck_survey()
	atelier.follow(girl,hall.camera,hall)
	project_ink()
	fight_focus.sync(self)
	if not paused and not editing and stop<=0.:
		atelier.ghost(delta*battle_rate(),act,trail.fraction)
	ui.queue_redraw()
	if qa or film:checks()
	if testmode:verify_controls()
	if bench and ((cleared and win_time>1.4) or wall>142.):
		report()
		print("Test coverage ",coverage," best ",best," foe ",ko)
		print("Tide realtime ",finished," world time ",wall," steps ",foot_switches," foot error ",slide," frames ",f)
		leave()
func checks():
	if f in [32,155,265,490,820,1044,1220] or (f%60==0 and qa):
		print("Tide ",f," x ",snapped(x,.01)," y ",snapped(y,.01)," ",act," hp ",hp," fallen ",ko," boss ",enemies[-1].hp,"  ",energy)
	if qa:
		if f%100==0 and f>1099:shot("record"+str(f))
		if f in [32,83,125,154,172,188,208,226,235,245,251,265,309,490,668,820,1044,1220,804,811,842,914,938,969,175,187]:shot("play"+str(f))
		if act=="spin" and not coverage.has("shot") and elapsed>.155 and inversion<=0:
			shot("spin");coverage["shot"]=true
		if cleared and win_time>2.42 or f>=9130:
			print("Tide end ",finished," ",coverage," best ",best," steps ",contacts," per side ",foot_switches," slip ",slide)
			shot("end");leave()
	if film and (cleared and win_time>3.6 or f>=9910):
		print("Performance coverage ",coverage," best ",best," steps ",foot_switches," drift ",slide)
		print("Movie exit ",f," cleared ",finished," bosses ",ko," drift ",slide)
		leave()
func shot(n):
	get_viewport().get_texture().get_image().save_png(OS.get_environment("TEMP")+"/"+n+".png")

func keypress(key):
	var a=InputEventKey.new()
	a.keycode=key
	a.pressed=true
	_input(a)
	if key==KEY_F:sea.f_down=false
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not closing:
		pad.editor.finger=pad.editor.POINTER_NONE;controls.listening=-1
		pad.clear(self)
		buffer.clear()
		if pad.automatic and not (editing or paused or demo or testmode or film or scouting or photo):
			paused=true;exit_confirm=false;pause_choice=3 if gate_button>=0 else 0
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and sea:sea.f_down=false
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mending:end_mending()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():leave()
func release_audio():
	desk.shutdown()
	for n in get_children():
		if n is AudioStreamPlayer:
			n.stop();n.stream=null
	ambience.clear()
	sfx.clear()
func leave():
	if closing:return
	print("Tide neck yaw ",max_yaw," pitch ",max_pitch," opposed ",bad_neck)
	closing=true
	release_audio()
	var settle=Time.get_ticks_msec()+270
	while Time.get_ticks_msec()<settle:await get_tree().process_frame
	get_tree().quit()

func prove(v,label):
	testpoints+=1
	if not v:
		print("ALERT ",label)
		wrong+=1
func input_hold(key,d):
	var a=InputEventKey.new()
	a.keycode=key
	a.pressed=d
	Input.parse_input_event(a)
func verify_controls():
	match f:
		8:
			prove(hp==LIFE and not enemies[0].born,"peace")
			var loc=hall.camera.unproject_position(girl.position)/hall.camera.get_viewport().get_visible_rect().size
			prove(absf(loc.x-285./1440.)<.009,"porch framing")
			prove(enemies[0].flier and absf(enemies[0].position.x-GARDEN_X)<.214 and absf(enemies[0].position.y-4.81)<.196,"garden spawn")
			prove(display_values().size()==DISPLAY_OPTIONS and girl.LOOK_BACK==Vector3(.963,.697,.334),"fixed profile and three settings")
			prove(atelier.page.layers==2 and hall.camera.cull_mask==3 and not atelier.colour.disable_3d and atelier.distance_map.world_3d==get_viewport().world_3d and atelier.paint.get_shader_parameter("relief")!=null and atelier.eye[0].cull_mask==4,"live depth and colour")
			keypress(KEY_F2);keypress(KEY_DOWN);keypress(KEY_RIGHT)
			prove(editing and selected==1 and lens==1,"parallax setting")
			keypress(KEY_DOWN)
			prove(selected==2 and lens==1,"fullscreen row")
			save_look();defaults();restore_look()
			prove(lens==1,"display readback")
			defaults();keypress(KEY_F2)
		12:
			prove(girl.heads.portrait!=null and girl.silk.size()==2,"single silver attire")
			prove(hall.mood==Nave.DEFAULT_MOOD and hall.palette.size()==3,"sunset and three available palettes")
			cycle_display(0,1);save_look()
			cycle_display(0,1)
			prove(hall.mood==0,"palette wraps after emerald")
			restore_look()
			prove(hall.mood==2,"saved palette")
			defaults()
			prove(hall.mood==1,"restore sunset")
			prove(atelier.distance_map.size==Vector2i(1024,1024) and atelier.colour.size==Vector2i(1536,1536),"live high resolution passes")

		21:
			keypress(KEY_F1);keypress(KEY_K)
		36:
			prove(y>1. and jumps==1,"air")
			keypress(KEY_K)
		39:prove(jumps==2 and vy>0.,"double jump")
		44:keypress(KEY_F1);keypress(KEY_SPACE)
		49:
			hurt(1)
			prove(hp==LIFE and countered,"evade")
			keypress(KEY_F1)
			hurt(1)
			prove(hp==LIFE-1 and act=="hurt","damage")
			keypress(KEY_F1)
			x=14.67;y=-1.;vy=-6.;grounded=false
		54:
			prove(hp==LIFE-1 and abs(x-checkpoint)<.1,"water")
			keypress(KEY_F1)
			keypress(KEY_ESCAPE)
			prove(paused,"pause")
			keypress(KEY_ESCAPE)
			keypress(KEY_F12)
			prove(photo,"hide")
			contacts=0;foot_switches=[0,0];slide=0.
			keypress(KEY_ALT)
			input_hold(KEY_D,true)
		82:
			prove(absf(x-START_X-.539)<.121 and slow_walk,"walk")
			keypress(KEY_ALT)
		104:
			prove(x>START_X+1.89 and not slow_walk and vx>4.,"default run")
			input_hold(KEY_D,false)
			input_hold(KEY_A,true)
		135:
			prove(x<START_X+.57 and vx<-.1,"reverse")
			prove(slide<.001,"planted foot maintained on speed and direction change")
			input_hold(KEY_A,false)
			keypress(KEY_F2);var place1=girl.position
			keypress(KEY_F5)
			prove(editing and selected==1 and girl.position==place1 and lens==1,"parallax in F2")
			keypress(KEY_ENTER);defaults();restore_look()
			prove(lens==1,"depth saved")
			defaults();keypress(KEY_F2)
			prove(lens==0 and not editing,"return camera")
		142:
			prove(hall.windmats.size()==4 and hall.petals.get_node("Roses").multimesh.mesh is ArrayMesh,"curved petals")
			print("Tide TEST ",testpoints," failed ",wrong," steps ",foot_switches," drift ",slide)
			leave()
var scouting=false
var max_yaw=0.
var max_pitch=0.
var bad_neck=0
func neck_survey():
	var axis1=girl.torso.global_basis.orthonormalized()
	var axis2=girl.cranium.global_basis.orthonormalized()
	var rel=(axis1.inverse()*axis2).get_euler()
	max_yaw=maxf(max_yaw,absf(rad_to_deg(rel.y)))
	max_pitch=maxf(max_pitch,absf(rad_to_deg(rel.x)))
	if axis1.z.dot(axis2.z)<=0.:bad_neck+=1
func survey_stage(dt):
	var views=[-.57,7.15,12.54,17.76,26.87,33.,39.32,46.41,51.68,3.1,28.68,45.17]
	var n=floori((f-1)/14.)
	if n==views.size():
		leave();return
	photo=true
	x=views[n]
	y=maxf(.0,height_at(x))
	lead=1.72
	camx=x+lead
	camy=y*.55
	clock+=dt
	camz=hall.distance if n<9 else 8.13
	girl.position=Vector3(x,y,0)
	girl.pose(dt,.0,1,"",0.,0.,0.,0.,0.)
	hall.eclipse=1. if x>42. else .0
	for e in enemies:
		e.animate(clock,dt)
	if f%14==0:shot("deck"+str(n))

var lens=0
var zoom_ratio=1.
var lens_test=false
const lens_modes=["标准","浅视差","深视差"]
const ratios=[1.,1.91,.744]
func set_depth(cam,dt):
	var adjust=ratios[lens]
	zoom_ratio=lerpf(zoom_ratio,adjust,1.-exp(-6.76*dt)) if dt>.0 else adjust
	var z=zoom_ratio
	cam.position.z*=z
	cam.fov=rad_to_deg(2.*atan(tan(deg_to_rad(16.25))/z))
	cam.rotation.x=atan(tan(cam.rotation.x)/z)
func lens_book():
	var preset=floori((f-1)/12.)
	if preset>11:leave();return
	var district=floori(preset/3.)
	var m=preset%3
	lens=m
	zoom_ratio=ratios[m]
	var pos=[-.57,13.26,26.27,45.76][district]
	x=pos;y=maxf(.0,height_at(x));camx=pos+1.66;camy=y*.26
	girl.position=Vector3(x,y,0.)
	clock=4.64
	photo=true
	camz=20.4
	hall.eclipse=float(district==3)
	girl.pose(.0001,.0,1,"",.0,.0,.0,.0,.0)
	if f%12==9:shot("depth"+str(preset))
