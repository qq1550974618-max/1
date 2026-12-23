extends RefCounted

# Values are percentages of each authored wind-up and release clock.
# Snapshot once at the start so opening settings never snaps a pose.
const NAVE=["掠影俯冲","绯羽齐射","钟鸣羽柱","焚潮","羽落","悬钟","回刻落钟"]
const YARD=preload("res://scripts/captain.gd").ACTS
const BOSSES=["残翼司祭","灰烬之誓"]
const MOVES=[NAVE,YARD]
const SCENES=["nave","courtyard"]
const MIN_RATE=50
const MAX_RATE=200
const STEP=5
var table=[[],[]]
# Only the transition into an attack can borrow time. Never scale the attack twice.
var link_strength=.5

func _init():
	for ch in 2:
		for i in MOVES[ch].size():table[ch].append([100,100])
	table[1][0]=[120,100]
	table[1][2]=[150,80]
	table[1][4]=[140,115]
	table[1][5]=[100,100]
	table[1][6]=[120,125]
	table[1][8]=[110,90]
	table[1][9]=[105,120]
	table[1][10]=[100,100]
	table[1][11]=[95,90]
	table[1][12]=[110,100]
	table[1][13]=[115,110]
	table[1][14]=[105,70]
	table[1][15]=[90,85]

func start_move(e,ch):
	var pair=table[ch][e.mode]
	e.wind_speed=pair[0]*.01
	e.swing_speed=pair[1]*.01
