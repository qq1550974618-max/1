"""Build the shared unpitched enemy contact from the game’s archived dry takes."""
from pathlib import Path
import wave
import numpy as np
audio=Path(__file__).resolve().parents[1]/'audio'
rate=44100
t=np.arange(round(.158*rate))/rate
def layer(name,low,high,tail):
    with wave.open(str(audio/'archives'/('impact_'+name+'.wav')),'rb') as f:
        assert (f.getframerate(),f.getnchannels(),f.getsampwidth())==(rate,2,2)
        x=np.frombuffer(f.readframes(len(t)),'<i2').reshape(-1,2).mean(1)/32768.
    # Gentle band limiting around the attack, no resonator or pitch shift.
    padded=np.pad(x,512)
    freq=np.fft.rfftfreq(len(padded),1/rate)
    hipass=freq**2/(freq**2+low**2)
    lopass=1/(1+(freq/high)**4)
    y=np.fft.irfft(np.fft.rfft(padded)*hipass*lopass,n=len(padded))[512:-512]
    y*=np.exp(-(t/tail)**2)
    return y/np.sqrt(np.mean(y[t<.045]**2))
# One close tap, short edge and low body. Avoid midrange ringing on rapid hits.
y=layer("impact1",125,3200,.070)+.64*layer("pierce",790,7300,.034)+.65*layer("smash",52,370,.071)
y*=np.sin(np.pi*.5*np.minimum(t/.00048,1))**2*np.sin(np.pi*.5*np.minimum((t[-1]-t)/.046,1))**2
y=np.tanh(.59*y)
y*=.82/np.max(abs(y))
with wave.open(str(audio/'impact_dry.wav'),'wb') as out:
    out.setparams((1,2,rate,len(t),'NONE','not compressed'))
    out.writeframes(np.round(y*32767).astype('<i2').tobytes())
