"""Contact one-shots for Vesper Tide. Recut only from the chosen take."""
import sys, wave, json, hashlib, subprocess
from pathlib import Path
import numpy as np
src,review=map(Path,sys.argv[1:])
RATE=44100
digest=hashlib.sha256(src.read_bytes()).hexdigest()
if digest.lower()!='f89a6c389623d43281eb3d104c2e75f54cdf3d869ae406a3f8859e442b3d2cbc':
    raise ValueError("Expected the (1) take of the knight")
audio=Path(__file__).resolve().parents[1]/'audio'
review.mkdir(exist_ok=True,parents=True)
samples=np.frombuffer(subprocess.check_output(['ffmpeg','-nostdin','-loglevel','error','-i',str(src),'-map','0:a:0','-ar','44100','-ac','2','-f','f32le','-']),'<f4').reshape(-1,2)
def save(path,x):
    with wave.open(str(path),'wb') as w:
        w.setparams((2,2,RATE,0,'NONE','PCM'))
        w.writeframes(np.rint(x*32767).clip(-32767,32767).astype('<i2').tobytes())
def n(t):return round(t*RATE)
cuts=[]
def hit(key,role,left,right,release,target=.18,attack=.002,extra=None):
    x=samples[n(left):n(right)].astype('float64')
    t=np.arange(len(x))/RATE
    # Independent tail envelopes keep short successive hits from playing
    # the next cut or the sustained note of the sword. No pitch shift.
    ramp=lambda v: np.sin(np.clip(v,0.,1.)*np.pi*.5)**2
    x*= (ramp(t/attack)*ramp((t[-1]-t)/release))[:,None]
    if extra:
        a,b,delay,ratio=extra
        y=samples[n(a):n(b)].astype('float64')
        u=np.arange(len(y))/RATE
        y*= (ramp(u/.003)*ramp((u[-1]-u)/.042))[:,None]
        y*=ratio*np.max(abs(x))/np.max(abs(y))
        x[n(delay):n(delay)+len(y)]+=y
    rms=lambda x: np.mean(x**2)**.5
    gain=min(.86/abs(x).max(),target/rms(x[:n(.077)]))
    x*=gain
    dest=audio/('hit_'+key+'.wav')
    save(dest,x)
    cuts.append({'file':dest.name,'role':role,'range':[left,right],'layer':extra,'fade_ms':round(release*1000),'gain_db':round(20*np.log10(gain),2),'peak_db':round(20*np.log10(np.max(abs(x))),2),'rms_db':round(20*np.log10(rms(x)),2),'sha256':hashlib.sha256(dest.read_bytes()).hexdigest()})
    return x
rush=hit('pass','冲刺穿身',5.684,6.062,.109,.21)
bolt=hit('bolt','L 星芒',.369,.579,.074,.147,extra=(6.302,6.423,.008,.59))
slit=hit('slit','L 追击第一切',3.597,3.702,.033,.148)
nick=hit('nick','L 追击第二切',4.159,4.276,.043,.148)
through=hit('through','L 追击破开',5.286,5.531,.084,.198)
spin=hit('wheel','U 双段回旋',1.455,1.779,.104,.175,extra=(3.336,3.54,.009,.54))
lift=hit('lift','O 起挑',.304,.458,.062,.146)
foil=hit('foil','O 旋刃',4.867,4.949,.033,.136,extra=(6.30,6.362,.002,.43))
tip=hit('tip','O 压刃',3.611,3.814,.082,.163)
ground=hit('ground','O 落地命中',7.305,7.861,.219,.183)
palm=hit('palm','I 挑掌',1.781,2.142,.161,.214)
first=hit('dawn','V 第一弧',3.103,3.317,.068,.159,extra=(3.876,4.001,.012,.52))
second=hit('tide','V 第二弧',2.534,2.876,.098,.184,extra=(4.283,4.406,.004,.58))
third=hit('crest','V 第三弧',9.362,9.816,.163,.186,extra=(5.313,5.51,.014,.63))
last=hit('fall','V 终击',10.253,11.247,.46,.188)
clash=hit('turn','反弹',3.335,3.513,.081,.132)
guard=hit('guard','破防',12.694,12.994,.115,.179)
rip=hit('echo','闪避反攻',6.299,6.464,.086,.123)
(review/'命中切点.json').write_text(json.dumps(dict(source=src.name,sha256=digest,sample_rate=RATE,cuts=cuts),ensure_ascii=False,indent=2),encoding='utf8')
def sequence(cues):
    buf=np.zeros((n(max(t+len(clip)/RATE for t,clip in cues)+.12),2))
    for t,clip in cues:buf[n(t):n(t)+len(clip)]+=clip
    return buf
s=sequence([(.06,rush),(.65,bolt),(1.14,slit),(1.248,nick),(1.385,through),(1.945,spin),(2.34,spin),(2.93,lift),(3.15,foil),(3.37,tip),(3.66,ground),(4.54,palm),(5.18,first),(5.69,second),(6.2,third),(6.82,last)])
save(review/'分招命中试听.wav',s)
save(review/'反弹破防反攻.wav',sequence([(.1,clash),(.7,guard),(1.4,rip)]))
print('wrote',len(cuts),'stereo cues',len(s)/RATE,'s',max(np.max(abs(s)),0))
