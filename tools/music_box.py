"""Generate only the steps, jumps and victory cadence. Python 3 + NumPy only.
No sample inputs, font banks, MIDI libraries or network calls. Paths are relative
to this file. The ambient bed and the five existing score tracks are untouched.
"""
from pathlib import Path
import math
import wave
import zlib

import numpy as np

SR = 44100
TAU = math.tau
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "audio"
BANK = {}
SEED = 510

def hz(midi):
    return 440. * 2.**((midi-69)/12.)

def smooth(x):
    a = np.clip(x, 0., 1.)
    return a*a*(3.-2.*a)

def band(x, low, high):
    f = np.fft.rfftfreq(len(x), 1./SR)
    return np.fft.irfft(np.fft.rfft(x)*(1-np.exp(-(f/low)**4))*np.exp(-(f/high)**4),len(x))

def safe(x):
    return x/max(np.max(abs(x)),1.e-6)

class Voice:
    def __init__(self,name,duration=.7):
        self.name = name
        self.data = np.zeros((round(SR*duration),2))
        self.rng = np.random.default_rng(SEED+zlib.crc32(name.encode()))

    def t(self,at,length):
        return np.arange(max(0,min(len(self.data)-round(SR*at),round(SR*length)))) / SR

    def layer(self,at,x,pan=0.):
        i = round(SR*at)
        self.data[i:i+len(x)] += x[:,None]*np.sqrt([1-pan,1+pan])
        return self

    def air(self,at,gain,low,high,rise,decay,pan=0.):
        t = self.t(at,rise+decay*6.)
        grain = band(self.rng.normal(size=len(t)),low,high)
        env = smooth(t/rise)*np.exp(-np.maximum(t-rise,0)/decay)
        return self.layer(at,gain*safe(grain)*env,pan)

    def wood(self,at,gain,key=0.,pan=0.):
        # A shallow resonator under the plucked tines. Its first few modes
        # decay at different rates. There is no long kick or tuned drum.
        t = self.t(at,.22)
        body = 0.
        for f,size,fall in ((137,.53,.035),(237,.31,.026),(416,.20,.018),(752,.13,.009),(1264,.07,.004)):
            body += size*np.sin(TAU*f*2**(key/12)*t)*np.exp(-t/fall)
        self.layer(at,body*smooth(t/.0018)*gain,pan)
        return self.air(at,gain*.38,215,2070,.001,.011,pan)

    def tine(self,at,note,gain=1.,tail=.18,pan=0.,bright=.74,soft=.0):
        # Cantilever partials, sympathetic octave and short selector click.
        f = hz(note)
        t = self.t(at,tail*6.+.045)
        teeth = ((1.,1.,1.),(2.003,.162,.56),(3.016,.080,.30),(6.246,.153,.123),(8.108,.051,.102),(12.04,.019,.057))
        a = .00135+soft*.0081
        wobble = 1.+.00019*self.rng.normal()
        ring = np.zeros_like(t)
        for j,(ratio,level,decay) in enumerate(teeth):
            partial = f*ratio*wobble
            if partial>11500:continue
            phase = self.rng.uniform(-.31,.31)
            weight = level*(1. if j==0 else bright)*np.exp(-(partial/8500)**2)
            ring += weight*np.sin(TAU*partial*t+phase)*np.exp(-t/(tail*decay))
        key = ring*smooth(t/a)*(1.-.105*np.exp(-((t-.015)/.009)**2))
        self.layer(at,gain*key,pan)
        singing = .122*gain*np.sin(TAU*f*1.0031*t+.17)*np.exp(-t/(tail*1.37))*smooth(t/.013)
        self.layer(at,singing,-pan*.61)
        self.air(at,.135*gain*bright,920,5910,.00075,.0041,pan)
        return self

    def harp(self,at,notes,level=.7,spacing=.044,tail=.18,spread=.36):
        for i,n in enumerate(notes):
            self.tine(at+spacing*i,n,level*(.77**i),tail,spread*(i%2-.5)*1.9,.77, .09)
        return self

    def flare(self,at,level,notes=(86,81,89,93)):
        # Soft pitched glints distributed across the stereo image.
        for j,n in enumerate(notes):
            start = at+.023*j+self.rng.uniform(0,.014)
            self.tine(start,n,level*.76**j,.071+.015*j,(-1)**j*.47,.34,.18)
        return self

    def body(self,at,note,gain=.5,tail=.07):
        t=self.t(at,tail*7.)
        f=hz(note)
        phase=TAU*f*(t+.0037*(1.-np.exp(-t/.009)))
        wavelet=(np.sin(phase)+.27*np.sin(phase*2.002)+.087*np.sin(phase*3.003))
        return self.layer(at,gain*wavelet*smooth(t/.0021)*np.exp(-t/tail))

    def sweep(self,length,low=175,high=1850,pan=.2):
        self.air(0.,.48,low,high,length*.39,length*.193,-pan)
        self.air(.012,.233,high*.61,high*2.42,length*.42,length*.132,pan)
        self.air(.026,.463,low*.62,high*.39,length*.28,length*.189,pan)
        return self

    def finish(self,peak=.74,space=.23):
        # Short asymmetrical room reflections and a decorrelated diffuse field.
        dry=self.data
        y=dry.copy()
        for i,(ms,amp) in enumerate(((14,.34),(29,.27),(43,.17),(68,.138),(103,.105),(149,.069),(211,.041),(277,.023))):
            for c in (0,1):
                shift=round((ms+2.71*c)*SR/1000.)
                if shift<len(y):
                    y[shift:,c]+=space*amp*dry[:-shift,(c+i)%2]
        if space>.11:
            block=round(SR*.53)
            t=np.arange(block)/SR
            mono=dry.mean(axis=1)
            size=1<<(len(mono)+block-1).bit_length()
            spec=np.fft.rfft(mono,size)
            for c in (0,1):
                ir=band(self.rng.normal(size=block),180,5400)
                ir*=np.exp(-t/.092)*smooth((t-.012)/.025)
                ir*=space*.319/np.linalg.norm(ir)
                y[:,c]+=np.fft.irfft(spec*np.fft.rfft(ir,size),size)[:len(y)]
        y-=np.mean(y,axis=0)
        y=np.tanh(safe(y)*.856)
        t=np.arange(len(y))/SR
        y*=smooth(t[:,None]/.00032)*smooth(t[::-1,None]/.046)
        y=peak*safe(y)
        assert np.isfinite(y).all() and np.max(abs(y))<=.96
        BANK[self.name]=y
        with wave.open(str(OUT/(self.name+".wav")),"wb") as fp:
            fp.setparams((2,2,SR,0,"NONE","NONE"))
            fp.writeframes(np.round(y*32767).astype("<i2").tobytes())

def steps():
    # Low, dampened contacts and a few discrete water drops for the existing wet floor.
    for name,weight,brightness,t0,peak in [("jump",.463,1370,.008,.294),("lift",.204,2090,.012,.249),
                                          ("settle",.693,1460,.004,.359),("step",.504,1960,.0,.493)]:
        c=Voice(name,.387).wood(t0,weight,2.2 if name!="settle" else -.5)
        c.air(0.,.295,160,brightness,.009,.042,.05).air(.011,.169,910,5290,.011,.029,-.12)
        for j in range(6):
            start=c.rng.uniform(.011,.079)
            t=c.t(start,.069)
            freq=c.rng.uniform(729,2310)
            x=np.sin(TAU*freq*t*(1.+3.28*t))*np.exp(-t/.008)*smooth(t/.001)
            c.layer(start,x*.036,(-1)**j*.26)
        if name in ("lift","jump"):c.air(.024,.24,379,brightness,.044,.06,.141)
        c.finish(peak,.21)

def cadence():
    # Retain the nine pitches, their timing and rests in the existing victory phrase.
    a=Voice("cadence",9.16)
    for start,n,level,tail,pan in [(.31,50,.43,.94,-.14),(.43,57,.285,.83,-.075),
             (.92,65,.47,.82,.06),(1.76,64,.32,.68,.07),(2.54,60,.27,.62,-.033),
             (3.77,55,.31,1.12,-.09),(3.95,58,.232,1.01,-.024),(4.17,62,.386,1.03,.049),(4.61,69,.21,.99,.119)]:
        a.tine(start,n,level,tail,pan,.36,.86).tine(start+.018,n+12,.16*level,tail*.72,-pan,.34,.8)
        a.wood(start,.071*level)
    a.finish(.365,.69)

if __name__=="__main__":
    OUT.mkdir(exist_ok=True)
    steps()
    cadence()
    print("Synthesized",len(BANK),"cues from oscillators and seeded noise")
