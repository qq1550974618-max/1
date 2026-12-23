"""Offline mix for V5.11. Source audio = 12 ElevenLabs MP3s in ./eleven.
No network, account or API key required. Run with Python, NumPy and FFmpeg.
"""
from pathlib import Path
from functools import lru_cache
import hashlib, json, math, subprocess, wave
import numpy as np

ROOT=Path(__file__).resolve().parent.parent
ORIG=ROOT/"tools"/"eleven"
OUT=ROOT/"audio"
SR=44100
BANK={}
REPORT={}
def sm(x):
    s=np.clip(x,0.,1.)
    return s*s*(3.-2.*s)
def norm(x):
    return x/(max(abs(x).max(),1.e-9))
def band(x,lo,hi):
    size=2**(len(x)+1792).bit_length()
    f=np.fft.rfftfreq(size,1/SR)
    pad=np.pad(x,(896,896))
    shape=(1.-np.exp(-(f/lo)**4))*np.exp(-(f/hi)**4)
    return np.fft.irfft(np.fft.rfft(pad,size)*shape,size)[896:896+len(x)]

def read_sources():
    for info in json.loads((ORIG/"sources.json").read_text(encoding="utf-8"))["takes"]:
        n=info["name"]; src=ORIG/(n+".mp3")
        if hashlib.sha256(src.read_bytes()).hexdigest()!=info["sha256"]:
            raise ValueError(f"Wrong take {n}")
        data=subprocess.check_output(["ffmpeg","-nostdin","-loglevel","error","-i",str(src),"-f","f32le","-ar",str(SR),"-ac","1","-"])
        BANK[n]=np.frombuffer(data,"<f4").astype(float)
    assert len(BANK)==12

@lru_cache(None)
def sample(n,v,lo,hi):
    raw=BANK[n]
    # Keep the broad rush and contact transient, soften the two narrow sleeve
    # whistles and the long box resonance of the dry hit.
    if n in ("knock2","swirl1","wind1"):
        size=2**(len(raw)+1024).bit_length()
        f=np.fft.rfftfreq(size,1/SR)
        stops={"knock2":[(620,164,.95),(1052,217,.86),(1587,110,.81)],
               "swirl1":[(640,302,.96),(1248,267,.66)],
               "wind1":[(6870,484,.86),(8912,367,.70)]}
        eq=np.ones_like(f)
        for freq,width,power in stops[n]:
            eq*=1.-power*np.exp(-.5*((f-freq)/width)**2)
        raw=np.fft.irfft(np.fft.rfft(raw,size)*eq,size)[:len(raw)]
    x=band(raw,lo/v,min(19300.,hi/v))
    return np.interp(np.arange(0.,len(x)-1,v),np.arange(len(x)),x)
class Mix:
    def __init__(self,label,d):
        self.label=label
        self.x=np.zeros((round(d*SR),2))
        self.used=[]
    def add(self,n,level=1.,v=1.,at=0.,pan=0.,lo=65,hi=7600,trim=0.,duration=None,
            attack=.00065,tail=None,rev=False,arc=0.):
        src=sample(n,v,lo,hi)
        if rev:src=src[::-1]
        s=round(SR*trim/v); a=round(at*SR)
        sz=min(len(src)-s,len(self.x)-a,round((duration or 15)*SR))
        if sz<=0:raise ValueError((self.label,n))
        t=np.arange(sz)/SR
        fade=min(sz/SR*.45,.064 if duration else .028)
        env=sm(t/attack)*sm((t[-1]-t)/fade)
        if tail:env*=np.exp(-t/tail)
        piece=norm(src[s:s+sz]*env)
        # Keep transients percussive, control the average energy of long rings.
        rms=np.sqrt(np.mean(piece[:int(.05*SR)]**2))
        comp=np.clip((.23/(rms+.001))**.52,.59,1.18)
        angle=(1.+np.clip(pan+arc*sm(t/max(.001,.72*t[-1])),-1.,1.))*math.pi*.25
        self.x[a:a+sz]+=np.stack((np.cos(angle),np.sin(angle)),axis=1)*(piece*level*comp)[:,None]
        self.used.append(n)
        return self
    def note(self,midi,amp,at=.0,pan=.0,tail=.115,variant=2,rev=False,span=None):
        # Measure the generated tines at 1314 Hz and 1173 Hz. Both arrived
        # about an octave above the target, so tune them independently.
        pitch=440.*2.**((midi-69)/12)
        v=pitch/(1314. if variant==1 else 1173.)
        dur=span or min(.69,4.8*tail)
        return self.add("tine"+str(variant),amp,v,at,pan,max(42.,.45*pitch),4800,
                        duration=dur,attack=.0021,tail=tail,rev=rev,trim=.01 if rev else 0.)
    def rush(self,n,gain,v,d,at=.0,pan=.0,focus=.32,hi=6490,lo=204):
        # Overlap short stretches of the actual rush. Overlap and pitch drift
        # differ on the left and right, so a fast dodge passes through the pan.
        count=min(round(d*SR),len(self.x)-round(at*SR))
        if count<=0:raise ValueError(n)
        ix=round(at*SR)
        size=round(.038*SR)
        win=np.hanning(size)
        rng=np.random.default_rng(sum(ord(c)*(i+139) for i,c in enumerate(self.label+n)))
        pos=np.arange(count)/count
        in_time=sm(pos/focus)
        env=in_time*np.exp(-np.maximum(0.,pos-focus)*3.9)*sm((1.-pos)/.32)
        src=BANK[n]
        dst=np.zeros((count+size,2))
        idx=np.arange(len(src))
        for a in range(0,count,size//5):
            u=a/count
            rate=v*(1.18-.49*u)*rng.uniform(.85,1.11)
            start=rng.uniform(.031,.237)*SR
            grain=np.interp(start+rate*np.arange(size),idx,src)
            grain=(grain-np.mean(grain))*win
            grain=grain/(np.mean(grain**2)+1.e-10)**.5
            r=np.clip(pan*(2.*u-1.)+rng.uniform(-.44,.44),-.94,.94)
            if rng.uniform()<.5:grain=-grain
            dst[a:a+size]+=grain[:,None]*np.sqrt([1.-r,1.+r])
        dst=dst[:count]
        for k in range(2):dst[:,k]=band(dst[:,k],lo,hi)
        self.x[ix:ix+count]+=gain*norm(dst*env[:,None])
        self.used.append(n)
        return self
    def body(self,gain,rate=1.,at=0.,length=.102):
        self.add("knock2",gain*.43,rate,at,.0,85,3800,tail=length*.41,duration=.109)
        self.add("knock1",gain*.22,rate*1.47,at+.002,.012,124,2920,tail=length*.6,duration=.151)
        self.add("split1",gain*.85,.86*rate,at,.0,61,345,tail=length*.847,duration=.193)
        self.add("split2",gain*.439,.97*rate,at+.004,.0,72,269,trim=.076,tail=length*.76,duration=.184)
        return self
    def grit(self,amp,v,pan=0.,at=0.,wide=False):
        return self.add("split2" if wide else "split1",amp,v,at,pan,270,6200,
                        trim=.073 if wide else .0,duration=.334 if wide else .201,tail=.092 if wide else .068)
    def ring(self,amp,rate,at=0.,pan=0.,d=.32,variant=1):
        return self.add("parry"+str(variant),amp,rate,at,pan,380,5700,tail=d*.39,duration=d)
    def end(self,peak=.7,drive=1.62,room=.04):
        # Early reflections stay behind the dry attack. No infinite reverb.
        x=norm(self.x)
        if room:
            dry=x.copy()
            for dt,g in [(.017,.73),(.028,-.39),(.059,.42),(.086,.22)]:
                offset=round(SR*dt)
                x[offset:]+=room*g*dry[:-offset,::-1]
        x=np.tanh(drive*x)
        x=norm(x)*peak
        n=round(.019*SR)
        x[-n:]*=sm(np.linspace(1.,0.,n))[:,None]
        x[0]=x[-1]=0.
        assert np.isfinite(x).all() and abs(x).max()<.992 and np.sum(x**2)>1.
        with wave.open(str(OUT/(self.label+".wav")),"wb") as f:
            f.setparams((2,2,SR,0,"NONE","not compressed"))
            f.writeframes(np.rint(x*32767.).astype("<i2").tobytes())
        REPORT[self.label]={"seconds":round(len(x)/SR,4),"takes":sorted(set(self.used))}

def attacks():
    # The swish belongs to the gesture, the thock and tine to hit confirmation.
    for j,(key,pitch,spd,pan) in enumerate([("tine1",74,1.19,-.12),("tine2",77,1.06,.14),("tine3",81,.815,.0)]):
        air=Mix("silk"+str(j+1),.24+.035*j)
        air.rush("wind2",.72,[.469,.574,.348][j],.159+.026*j,pan=.448*(-1)**j,focus=.246)
        air.rush("swirl2",.44,spd,.186+.026*j,pan=-.39,focus=.238,hi=2827)
        air.add("swirl1",.093,[1.39,1.28,.997][j],pan=pan-.16,trim=.019,arc=.28,hi=3750)
        air.add("swirl2",.21,spd*1.19,.0,.17,268,3830,trim=.004,tail=.052+.018*j,arc=-.25)
        air.add("wind2",.25,[.51,.622,.407][j],.002,pan,1060,6120,duration=.164,tail=.063)
        air.add("wind1",.251,.292+.062*j,.008,-pan,590,3510,duration=.14,tail=.058)
        air.add("wind2",.234,.452,.007,-pan,293,2160,trim=.095,duration=.171,tail=.081)
        air.end([.326,.361,.416][j],1.32)
        cut=Mix(key,[.434,.487,.666][j]).body(1.,spd,length=[.049,.061,.088][j])
        cut.grit([.615,.64,.77][j],[1.21,1.01,.84][j],pan,.004,j==1)
        cut.note(pitch,[.418,.467,.489][j],.012,pan,[.091,.113,.151][j],1+j%2)
        cut.ring(.278+.03*j,[.713,.841,.964][j],.004,-pan,.109+.021*j,2)
        if j==2:
            cut.add("split2",.37,.802,.013,.08,53,1590,trim=.072,tail=.058,duration=.28)
            cut.note(62,.324,.011,-.085,.128)
        cut.rush("split2",.388 if j<2 else .542,spd*.792,.174 if j<2 else .232,.0,pan,.115 if j<2 else .074,2627,318)
        cut.rush("wind2",.315 if j<2 else .464,spd*.433,.234,.004,-pan,.15,5730,564)
        cut.end([.675,.704,.8][j],1.824,.097)
    for name,key,main,body,pitch,pan in [
        ("feather",81,.37,.61,1.32,.12),("returning",77,.43,.8,1.09,-.12),
        ("vault_up",74,.31,1.,.94,-.07),("vault_back",81,.34,1.,.79,.1),
        ("diving",62,.36,1.13,.7,.0),("drive",77,.27,.95,.915,-.1),
        ("hand",74,.19,.91,1.105,.04),("burst_hit",69,.26,1.06,.654,.0)]:
        heavy=name in ("diving","vault_back","burst_hit")
        fast=name in ("feather","returning","hand")
        k=Mix(name,.77 if heavy else .423 if fast else .562)
        k.body(body,pitch,length=.094 if heavy else .05).grit(.714 if heavy else .451,pitch,pan,.002,heavy or name=="returning")
        k.note(key,main*1.29,.009,pan,.145 if heavy else .098,1 if pan>0 else 2)
        if not fast:
            k.add("split1",.372,pitch*.756,.013,-pan,54,860,tail=.11,duration=.35)
            k.ring(.233 if heavy else .176,.481 if heavy else .645,.005,-pan,.241 if heavy else .128)
        if name.startswith("vault") or name=="drive":
            k.add("wind2",.377,.43 if heavy else .61,.007,pan-.147,495,5310,trim=.01,tail=.106,arc=.301)
            if name=="vault_up":
                k.note(81,.227,.063,.173,.132).note(86,.112,.095,-.133,.124)
                k.add("wind1",.22,.399,.038,-.155,790,5631,trim=.033,tail=.097,arc=.375)
            if name=="vault_back":
                k.add("split1",.381,.649,.052,-.17,731,6235,trim=.054,tail=.087,arc=.241)
                k.note(69,.283,.034,.091,.126,1)
        if name=="returning" or name=="feather":
            k.ring(.265,.91 if name=="feather" else .775,.001,-pan,.107,2)
        if name=="diving":
            k.note(74,.158,.039,.11,.126)
            k.add("split1",.224,.85,.077,.21,1400,7700,trim=.097,duration=.219)
        if heavy:
            k.rush("split2",.662,pitch*.886,.36,.0,-.118,.069,562,67)
            k.rush("wind2",.468,.353,.34,.007,.319,.108,3998,523)
        if name=="vault_up":
            k.rush("wind1",.514,.366,.283,.0,.446,.19,5793,681)
        if name in ("drive","returning","feather"):
            k.rush("wind2",.526,.52,.21,.002,.43,.128,6221,735)
        k.end(.795 if heavy else .655 if fast else .725,2.01,.091 if heavy else .056)

    k=Mix("unseal",.718)
    k.add("split2",.846,.91,pan=-.115,trim=.066,lo=80,hi=6900,tail=.22,arc=.32)
    k.add("split1",.652,1.06,pan=.127,lo=70,hi=7860,tail=.151,arc=-.36)
    k.body(.53,.76).ring(.31,.645,.031,-.052,.341,2)
    k.note(81,.134,.014,.18,.109).note(74,.159,.061,-.122,.14)
    k.end(.753,1.56,.131)
    k=Mix("needle",.242)
    k.rush("wind2",.559,.71,.194,.0,.39,.24,6150,782)
    k.add("swirl1",.17,1.29,trim=.039,pan=-.148,arc=.31)
    k.add("wind2",.68,.71,trim=.021,lo=758,hi=6140,tail=.062).end(.43,1.35)
    # Two clean notes are reserved for the 1 s tell. Save the guard clang for success.
    k=Mix("ivory",.675)
    k.note(81,.75,.0,-.069,.139,2).note(86,.615,.097,.08,.171,1)
    k.add("knock1",.19,1.32,.0,.0,168,1700,tail=.039)
    k.end(.532,1.42,.148)
    k=Mix("resolve",1.25)
    k.body(1.06,.86).grit(.34,1.075,-.041)
    k.rush("split2",.642,.822,.304,.0,.156,.079,1151,68)
    k.rush("wind2",.38,.341,.51,.013,-.559,.13,5681,1321)
    k.ring(.973,.957,0.,.0,.74).ring(.669,.482,.005,.0,.587,2)
    k.note(74,.504,.029,-.207,.195).note(81,.461,.076,.159,.223,1)
    k.note(86,.3,.135,-.102,.247)
    k.add("wind2",.182,.361,.055,-.216,1400,5880,tail=.149,arc=.492)
    k.end(.868,1.916,.229)

def motion():
    for name,d,rate,level,pan,bright in [
        ("cut",.208,1.483,.398,-.148,.62),("dash",.36,.878,.445,.135,.58),
        ("breath",.236,1.217,.295,-.06,.19),("rise",.412,.907,.443,.17,.45),
        ("spin",.415,.776,.409,-.13,.475),("pleat",.358,.987,.397,.145,.322),
        ("wingbeat",.485,.644,.387,-.107,.15)]:
        k=Mix(name,d)
        if name=="pleat":
            # Double cloth snap grows outward from a light, narrow anacrusis.
            k.rush("swirl2",.62,1.20,.267,.0,-.62,.244,3050,152)
            k.rush("wind2",.679,.42,.263,.037,.46,.177,4800,495)
            k.add("swirl1",.142,1.22,.0,.04,340,3300,trim=.018)
        elif name=="spin":
            k.rush("wind2",.676,.451,.341,.0,-.54,.224,5130,420)
            k.rush("swirl2",.534,.984,.298,.051,.41,.246,2341,148)
            k.rush("wind1",.289,.37,.231,.087,.1,.258,4250,658)
        elif name=="wingbeat":
            k.rush("swirl2",.728,.86,.316,.0,-.382,.34,1410,79)
            k.rush("swirl2",.379,.787,.271,.073,.281,.4,2041,89)
            k.rush("wind1",.211,.242,.347,.0,.16,.193,3690,366)
        elif name=="rise":
            k.rush("wind2",.661,.374,.374,.0,.244,.311,4827,432)
            k.rush("swirl2",.668,.682,.341,.013,-.324,.261,1978,118)
            k.add("split2",.46,.772,.0,.017,72,242,trim=.066,tail=.111,attack=.02)
            k.add("wind1",.259,.47,.044,.185,675,3743,trim=.038,attack=.021,tail=.089)
        else:
            k.rush("wind2",bright,.45*rate,d*.93,.0,-.437,.259,5620,536)
            k.rush("swirl2",.683,rate*.876,d*.91,.003,.392,.195,1890,121)
            k.add("swirl1",.26 if name=="cut" else .082,rate*.89,pan=-pan,lo=211,hi=4300,trim=.017,arc=pan*2.7)
            if name=="dash":
                k.rush("split2",.632,.695,.309,.0,.211,.164,645,66)
        k.end(level*.921,1.328,.044)
    for name,keys,space,rate,peak in [
        ("thread",[81],.023,1.24,.365),("frost",[77,81],.061,.787,.398),
        ("butterfly",[77,81,86],.048,.902,.393),("cast",[74,81],.075,1.015,.436),
        ("glass",[86,81,77],.032,1.21,.435),("shatter",[81,77,74,69],.048,.753,.525),
        ("scarlet",[74,77,81,86],.045,.869,.421)]:
        k=Mix(name,.615 if name=="thread" else .824)
        clean=name in ("cast","thread","butterfly")
        k.add("wind2",.524,.498*rate,.0,-.17,450,5570,tail=.089,arc=.34)
        k.add("swirl1",.065,1.11*rate,.0,.07,189,3450,trim=.027,arc=-.185)
        k.rush("wind2",.55,.55*rate,.315,.0,.41,.131,5570,651)
        k.rush("swirl2",.363,.939*rate,.245,.0,-.4,.143,2160,293)
        k.add("swirl2",.15,1.05*rate,.0,.091,261,2480,trim=.021,tail=.117,arc=-.174)
        if name in ("thread","frost"):
            k.add("wind1",.262,.317*rate,.012,.103,344,3863,trim=.039,tail=.121,arc=-.216)
            k.add("wind2",.236,.309*rate,.048,-.143,680,5100,trim=.047,tail=.155,arc=.235)
        if not clean:
            k.add("split1",.515 if name=="shatter" else .319,1.1*rate,.007,.14,470,6380,trim=.031,tail=.109)
            k.add("wind1",.221,.414*rate,.012,-.09,327,4270,tail=.094,arc=.26)
        for j,n in enumerate(keys):
            k.note(n,(.35 if clean else .224)*.788**j,.021+j*space,(-1)**j*.2,.116 if clean else .078,2-j%2)
        k.end(peak,1.423,.148)

def tower():
    k=Mix("counter",.555)
    k.ring(.254,.73,0.,.02,.217,2).note(81,.517,.006,.09,.145)
    k.note(69,.192,.021,-.074,.12,1).end(.426,1.33,.094)
    k=Mix("bell",2.21)
    k.ring(.36,.32,.0,.08,1.29).ring(.38,.16,.006,-.067,1.72,2)
    k.note(62,.58,.006,.065,.44,2,span=2.).note(50,.467,.013,-.09,.539,1,span=2.19)
    k.note(74,.215,.047,.17,.331,2,span=1.51).end(.469,1.52,.214)
    k=Mix("crash",.723)
    k.body(.851,.632).grit(.58,.72,.156,.002,True)
    k.add("split1",.69,.625,.006,-.15,52,4560,tail=.198)
    k.ring(.23,.323,.009,.12,.376).end(.552,1.81,.088)
    k=Mix("hit",.324).body(.992,1.062,length=.053).grit(.245,1.069)
    k.end(.547,1.93)
    k=Mix("hurt",.478).body(.908,.688,length=.072)
    k.add("split1",.54,.814,pan=-.048,hi=3310,tail=.065)
    k.add("swirl2",.37,.864,.013,.079,179,3150,tail=.072)
    k.note(65,.172,.013,.052,.086,1).end(.65,2.04)
    k=Mix("ratchet",.383)
    for i,s in enumerate([1.28,.96,1.13]):
        k.add("knock1",.61**i,s,.037*i,.103*(-1)**i,396,5310,tail=.014,duration=.049)
        k.ring(.33*.52**i,.773*s,.005+.037*i,-.102*(-1)**i,.053,2)
    k.end(.45,1.61,.087)
    k=Mix("chain",1.765)
    for i,n in enumerate([50,62,69,74,81,74,69,62,50]):
        at=.09*i+.009*i*i
        k.note(n,.444,at,.054*(i-4),.081,1+i%2)
        k.ring(.228,.31+i*.046,at,.029*(4-i),.118,2)
        k.add("knock1",.33,.94+.041*i,at,lo=311,hi=4390,duration=.12,tail=.026)
    k.end(.39,1.34,.087)
    k=Mix("rewind",3.55)
    for i,n in enumerate([74,69,62,81,77,74]):
        at=.315*i+.034*i*i
        k.note(n,.51,at,.148*(-1)**i,.142,1+i%2)
        k.add("wind2",.232,.33+.035*i,at,pan=-.18,lo=513,hi=4314,tail=.138,arc=.36)
        k.ring(.248,.31+i*.069,at,.09*(-1)**i,.436)
    k.x=k.x[::-1,:].copy()
    k.end(.404,1.341,.143)

if __name__=="__main__":
    read_sources()
    OUT.mkdir(exist_ok=True)
    attacks()
    motion()
    tower()
    assert len(REPORT)==40 and set(BANK)=={n for item in REPORT.values() for n in item["takes"]}
    (ORIG/"cues.json").write_text(json.dumps(REPORT,indent=2,sort_keys=True)+"\n",encoding="utf-8")
    print("Mixed",len(REPORT),"game cues from",len(BANK),"ElevenLabs takes.")

