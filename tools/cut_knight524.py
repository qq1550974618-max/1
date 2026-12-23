"""Extract from the user-selected (1) take. The reserve is kept outside res://."""
import sys,json,hashlib,subprocess,wave
from pathlib import Path
import numpy as np
RATE=44100
sha='F89A6C389623D43281EB3D104C2E75F54CDF3D869AE406A3F8859E442B3D2CBC'
src,out=map(Path,sys.argv[1:])
assert hashlib.sha256(src.read_bytes()).hexdigest().upper()==sha
samples=np.frombuffer(subprocess.check_output(["ffmpeg","-nostdin","-loglevel","error","-i",str(src),"-map","0:a:0","-ar","44100","-ac","2","-f","f32le","-"]),'<f4').reshape((-1,2))
target=Path(__file__).resolve().parents[1]/'audio'
out.mkdir(exist_ok=True,parents=True)
backup=out/'备用'
backup.mkdir(exist_ok=True)
log=[]
def save(path,r):
    with wave.open(str(path),"wb") as w:
        w.setparams((2,2,RATE,0,"NONE","PCM"))
        w.writeframes(np.rint(r*32767).clip(-32767,32767).astype('<i2').tobytes())
def cut(name,left,right,release,game=False):
    x=samples[round(left*RATE):round(right*RATE)].astype(float)
    # Preserve the identity of each real impact, including stereo. No pitch
    # shifting, extra attack overlays, or playback of a preceding swing.
    t=np.arange(len(x))/RATE
    a=.003 if game else .009
    x*=np.sin(np.minimum(t/a,1)*np.pi/2)[:,None]**2
    x*=np.sin(np.minimum((t[-1]-t)/release,1)*np.pi/2)[:,None]**2
    peak=abs(x).max()
    rms=np.mean(x[:int(.08*RATE)]**2)**.5
    gain=min(.86/peak,.210/rms) if game else min(2.,.84/peak)
    x*=gain
    path=(target if game else backup)/(name+".wav")
    save(path,x)
    if game:save(out/(name+".wav"),x)
    log.append(dict(file=path.name,start=left,end=right,fade_ms=round(release*1000),gain_db=round(float(20*np.log10(gain)),2),use='普攻命中' if game else '仅备用',sha256=hashlib.sha256(path.read_bytes()).hexdigest()))
    print(name,round(left,3),round(right,3),round(float(abs(x).max()),2),round(float(20*np.log10(gain*rms)),1))
    return x
hits=[cut('j_cut',3.867,4.068,.065,True),
      cut('j_rise',4.279,4.478,.059,True),
      cut('j_turn',4.565,4.734,.055,True),
      cut('j_finish',4.949,5.174,.070,True)]
cut('01-掠地冲刺',2.457,3.046,.086)
cut('02-折返突进',3.066,3.329,.037)
cut('03-腾空下劈',7.181,8.174,.125)
cut('04-重剑砸地',10.181,11.516,.174)
cut('05-插剑入地',12.672,13.182,.092)
cut('06-金属交锋',3.332,3.580,.054)
cut('07-重剑劈地',1.43,2.39,.112)
mix=np.zeros((RATE*3,2))
for j,h in enumerate(hits):
    k=round((.08+.71*j)*RATE)
    mix[k:k+len(h)]=h
save(out/'单次命中-四段原声.wav',mix)
meta={'source':src.name,'source_sha256':sha,'sample_rate':RATE,'channels':2,'order':['j_cut','j_rise','j_turn','j_cut','j_finish'],'cuts':log}
(out/'音效切点.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding='utf8')
