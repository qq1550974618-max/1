"""Montage (only the three supplied takes). Non-musical, no synthesized
source and no built-in combat samples. All times are absolute source seconds.
Usage: python edit_sea.py <folder with take1.wav..take3.wav> <destination>"""
import wave, numpy as np, os, sys, pathlib, json
from pathlib import Path
src, out=map(Path,sys.argv[1:3])
out.mkdir(exist_ok=True,parents=True)
rate=44100
takes={}
for n in (1,2,3):
 with wave.open(str(src/f'take{n}.wav')) as f:
  assert f.getnchannels()==2 and f.getframerate()==rate
  takes[n]=np.frombuffer(f.readframes(f.getnframes()),'<i2').astype(float).reshape(-1,2)/32768
events={}
def piece(n,a,b,speed=1.,gain=1.,delay=0.,pan=0.,hp=64.,lp=14700.,attack=.004,tail=.053,back=False):
 assert 0<=a<b and (n!=3 or b<=12.0)
 x=takes[n][round(rate*a):round(rate*b)].copy()
 if back:x=x[::-1]
 x-=x.mean(axis=0,keepdims=True)
 s=np.arange(0,len(x)-1,speed)
 x=np.stack([np.interp(s,np.arange(len(x)),v) for v in x.T],1)
 k=2**int(np.ceil(np.log2(len(x)+256)))
 f=np.fft.rfftfreq(k,1./rate)
 eq=(f/(f+hp))**2/np.sqrt(1.+(f/lp)**6)
 x=np.fft.irfft(np.fft.rfft(x,k,axis=0)*eq[:,None],n=k,axis=0)[:len(x)]
 env=np.arange(len(x))/rate
 x*=np.sin(np.minimum(1.,np.minimum(env/attack,env[::-1]/tail))*np.pi*.5)[:,None]**2
 x*=np.array([1-pan,1+pan])*gain/max(.009,np.max(abs(x)))
 return int(delay*rate),x
def cue(key,*pieces,level=.82,decay=.11):
 y=np.zeros((max(t+len(x) for t,x in pieces)+int(rate*decay),2))
 for t,x in pieces:y[t:t+len(x)]+=x
 if decay>.07:
  for t,v in [(.028,.071),(.049,.056),(.071,.033),(.097,.024)]:
   i=int(rate*t)
   y[i:]+=v*y[:-i,::-1]
 # soft crest control, leave summing headroom for simultaneous hits
 y=np.tanh(y*1.17)/np.tanh(1.17)
 y*=min(1.86,level/max(.01,np.abs(y).max()))
 y[-220:]*=np.linspace(1,0,220)[:,None]
 start=np.where(np.max(abs(y),axis=1)>.002)[0]
 if len(start):y=y[max(0,start[0]-226):min(len(y),start[-1]+525)]
 y[:91]*=np.linspace(0,1,91)[:,None]
 y[-150:]*=np.linspace(1.,0.,150)[:,None]
 # Emit 32k stereo played directly by the 3D game.
 t=np.arange(0,len(y)-1,44100/32000)
 y=np.stack([np.interp(t,np.arange(len(y)),v) for v in y.T],1)
 pcm=np.round(np.clip(y,-.999,.999)*32767).astype('<i2')
 if key=="loose":
  # User selection on the 32 kHz master, [229 ms, 311 ms).
  # De-click only the eight samples on either side, without renormalizing.
  a,b=229*32,311*32
  pcm=np.concatenate((pcm[:a],pcm[b:]))
  left=pcm[a-8:a].astype(np.float64)
  right=pcm[a:a+8].astype(np.float64)
  ramp=(.25+.25*np.cos(np.linspace(0.,np.pi,8)))[:,None]
  step=(right[0]-left[-1])*.89
  pcm[a-8:a]=np.rint(left+ramp[::-1]*step).astype('<i2')
  pcm[a:a+8]=np.rint(right-ramp*step).astype('<i2')
  y=pcm.astype(float)/32767.
 with wave.open(str(out/(key+'.wav')),'wb') as w:
  w.setparams((2,2,32000,0,'NONE','not compressed'))
  w.writeframes(pcm.tobytes())
 events[key]=[round(len(pcm)/32000,3),round(20*np.log10(max(.000001,np.max(abs(y)))),2),round(10*np.log10(np.mean(y**2)),2)]
p=piece
# The thrown crescent runs on its own clock after it leaves the palm.
cue('unwind',p(3,2.032,2.352,.73,.54,0.,-.07),p(2,.256,.81,1.14,.24,.116,.09,908),level=.47)
cue('outward',p(1,.714,.998,1.06,.82,0.,-.16,123,12600,.006,.054),p(3,2.339,2.675,1.22,.54,.079,.17),p(3,10.55,11.38,1.31,.18,.095,.1,750),level=.64)
cue('inward',p(3,2.341,2.67,.86,.68,0.,.13),p(1,11.153,11.487,1.14,.44,.072,-.16),p(3,10.224,11.05,1.51,.22,.08,.08,1400,11800,.046,.19,True),level=.63)
cue('close',p(2,2.587,2.917,.72,.51,.03),p(1,5.176,5.315,.74,.67,.12,0,67,14400,.004,.03),level=.52)
cue('shear1',p(1,1.002,1.869,1.16,.43,.0,.06,410),p(3,3.121,3.394,1.34,.69,0.,0.,90,5400,.002,.062))
cue('shear2',p(1,3.592,3.976,1.037,.48,.0,-.05,326),p(3,4.079,4.397,1.5,.49,0.,0.,145,6600,.002,.041))
cue('shear3',p(1,6.501,7.407,.926,.93,.0,0.,96,11900,.002),p(3,3.467,3.74,1.15,.65,.008,0.,50,1853,.002,.068),p(1,4.091,5.075,1.34,.29,.016,0,827))
cue('limbs',p(1,11.135,11.45,.871,.27),p(2,6.57,7.86,1.28,.47,.102,0.,161,13000,.104,.27),level=.46)
cue('draw',p(3,10.047,11.916,1.251,.57,.0,0.,480,12230,.011,.285,True),p(2,4.437,5.294,.614,.405,.015,0.,28,2256,.094,.167),p(2,7.06,8.433,.973,.32,.064,.06,440,9608,.145,.174,True),level=.57)
cue('loose',p(1,13.041,13.334,.89,.81,0.,0,165,13620,.002,.032),p(3,2.035,2.323,1.39,.55,.011),p(2,12.358,12.951,1.23,.43,.015,0.,241,9907,.004,.19),level=.69)
cue('pierce',p(1,11.846,12.64,.782,.86,.0,0.,167,12889,.002),p(3,5.151,5.492,1.022,.66,.004,0.,61,3130,.002))
cue('echo1',p(2,.902,1.417,1.23,.489,.0,-.09,380),p(3,5.562,5.793,1.635,.5,.002,0.,102,5891,.003,.052),level=.64)
cue('echo2',p(1,13.341,14.461,1.098,.88,.0,.05,199),p(3,6.789,7.752,1.578,.52,.009,0.,142,2762,.003),level=.77)
# Sea invocation. Cut before the shouted line in take 3. The water never
# contains either the target cracks or the terminal metallic hit.
cue('summon',p(2,4.404,5.294,.793,.52,.0,0.,24,4172,.084,.143),p(3,9.91,11.965,.944,.34,.212,.04,607,12200,.026,.381),level=.486)
cue('well',p(2,5.321,8.362,1.13,.71,0.,0.,52,11493,.009,.52),p(1,.735,.987,.624,.31,.07),level=.63)
cue('rush',p(1,13.06,13.326,.738,.67),p(2,6.73,7.735,1.49,.267,.03,.1,712,12000,.031,.25),level=.47)
cue('breach',p(2,5.349,7.264,.726,.462,.0,0.,29,3143,.073,.533),p(3,10.094,11.94,.652,.22,.13,-.11,262,7611,.263,.755,True),p(2,4.5,5.322,.598,.2,1.032,.078,26,1632,.215,.154,True),level=.498)
cue('plunge',p(2,12.325,13.15,.752,.72,.02),p(2,4.437,5.268,.926,.354,0.,0.,28,2570,.097,.096),p(1,6.218,6.486,.746,.476,.304),level=.67)
cue('foam',p(2,13.759,14.975,.815,.576,.045,0.,93,11103,.065,.508),p(3,10.236,11.838,.792,.212,.24,.1,887,9441,.096,.53),level=.54)
cue('lift',p(3,3.78,4.066,.84,.49,.0,0.,87,2387,.004,.056),p(1,1.009,1.84,.795,.38,.004,0.,521),level=.56)
cue('crest',p(1,5.321,6.164,.811,.819,0.,0.,118,9453,.002),p(3,6.095,6.314,1.14,.51,.0,0.,59,3221,.002,.047),level=.64)
cue('whale',p(2,10.606,11.586,.817,.51,.0,0.,55,5696,.003),p(3,6.789,7.989,.821,.783,.0,0.,42,2908,.002),level=.81)
cue('breaker',p(2,13.504,14.966,.902,.82,.0,0.,38,9875,.006,.42),p(1,6.502,7.391,.752,.54,.015,.033,392),p(3,4.434,4.748,.71,.695,.001,0.,48,1573,.002,.087),level=.885)
(src/'sea_mix.json').write_text(json.dumps(events,indent=1))
print(len(events),round(sum(v[0] for v in events.values()),2),'sec')
