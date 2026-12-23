"""Extend the original rain spectrum without repeating its short envelope or droplets.
No imported sample assets. Input is the first chapter's own weather track.
"""
import numpy as np, wave, sys
from pathlib import Path
folder=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent.parent/'audio'
with wave.open(str(folder/'rain.wav'),'rb') as f:
    fs=f.getframerate()
    x=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2').reshape(-1,2).astype(float)/32768.
rng=np.random.default_rng(514)
n=fs*67
t=np.arange(n)/fs
# Inter-channel coherence follows the original water noise. One whole-circle FFT
# avoids a seam and avoids copying a recognisable single drip.
h=4096
s=np.fft.rfft(np.stack([x[i:i+h] for i in range(0,len(x)-h,h//2)])*np.hanning(h)[:,None],axis=1)
px=np.mean(abs(s)**2,axis=0)
corr=np.mean(s[:,:,0]*s[:,:,1].conj(),axis=0).real/np.sqrt(px[:,0]*px[:,1]+1e-12)
sample=np.linspace(0,h//2,n//2+1)
interp=lambda x: np.interp(sample,np.arange(h//2+1),x)
rho=interp(np.clip(corr,.0,.93))
hz=np.fft.rfftfreq(n,1/fs)
# Low wind off the water with a quieter diffuse high band behind the piano.
tone=(1.-np.exp(-(hz/47.)**2))/(1.+.31*(hz/6300.)**2)
a=np.fft.rfft(rng.standard_normal((n,3)),axis=0)
out=np.zeros((n,2))
for j in range(2):
    signal=(a[:,0]*np.sqrt(rho)+a[:,j+1]*np.sqrt(1.-rho))*np.sqrt(interp(px[:,j]))*tone
    env=np.ones(n)
    for k in (2,3,5,8,11,15,22):
        env+=rng.uniform(.021,.053)*np.cos(2*np.pi*t*k/67+rng.random()*6.28)
    out[:,j]=np.fft.irfft(signal,n=n)*env
out*=np.sqrt(np.mean(x*x)/np.mean(out*out))*.86
with wave.open(str(folder/'cascade.wav'),'wb') as f:
    f.setparams((2,2,fs,n,'NONE','not compressed'))
    f.writeframes(np.round(np.clip(out,-.99,.99)*32767).astype('<i2').tobytes())
