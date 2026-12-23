"""Original one-shots for the courtyard from two user-supplied takes.
python cut_ashes.py [armour .mp4 or stereo 44.1k .wav] [cast .mp4 or stereo .wav].
Only the entrance and the transformation layer sounds. Attack clips are cuts.
"""
from pathlib import Path
import subprocess,sys,wave
import numpy as np
S=44100
def decode(path):
    audio=subprocess.check_output(['ffmpeg','-nostdin','-loglevel','error','-i',path,'-map','0:a:0','-ac','2','-ar',str(S),'-f','s16le','pipe:1'])
    return np.frombuffer(audio,dtype='<i2').astype(float).reshape(-1,2)/32768

A,B=map(decode,sys.argv[1:3])
dst=Path(__file__).resolve().parents[1]/'audio'/'knight'
def take(a,start,end,peak,tail=.075,ramp=.009):
    x=a[round(start*S):round(end*S)].copy()
    t=np.arange(len(x))/S
    x*=np.sin(np.minimum(t/ramp,1)*np.pi*.5)[:,None]**2
    x*=np.sin(np.minimum(t[::-1]/tail,1)*np.pi*.5)[:,None]**2
    return x*(peak/np.max(np.abs(x)))
def cue(name,*parts):
    out=np.zeros((max(round(at*S)+len(x) for at,x in parts),2))
    for at,x in parts:out[round(at*S):round(at*S)+len(x)]+=x
    peak=np.max(np.abs(out))
    assert peak<.88
    with wave.open(str(dst/(name+'.wav')),'wb') as w:
        w.setparams((2,2,S,0,'NONE','NONE'))
        w.writeframes(np.rint(out*32767).astype('<i2').tobytes())
# Natural transients. Retain different onsets, no per-play pitch changes.
for k,x in {
 'vault_lift':take(B,1.576,2.026,.191,.107),
 'vault_cast':take(B,2.012,2.962,.231,.329,.041),
 'vault_fall':take(B,4.584,5.736,.454,.469,.037),
 'vault_land':take(B,8.069,8.793,.192,.139),
 'vault_free':take(A,10.201,10.569,.174,.062),
 'vault_edge':take(B,13.184,14.121,.377,.222),
 'seize':take(A,6.791,7.227,.092),
 'pounce':take(A,.593,.986,.198),
 'fissure':take(A,13.448,14.857,.502,.46),
 'reap':take(A,7.325,8.115,.39,.18),
 'lift':take(B,12.394,13.122,.348,.256,.043)
 }.items():cue(k,(0,x))
# Keyed to the planted greaves, the rising guard and ignition.
cue('threshold',(0,take(A,1.35,1.88,.081,.124,.167)),(.253,take(B,2.133,2.878,.139,.197,.141)))
cue('sabatons',(0,take(A,5.628,6.522,.367,.17)),(.045,take(B,5.272,7.391,.127,.784,.099)))
cue('temper',(0,take(A,11.679,13.431,.229,.298)),(.104,take(A,6.823,7.21,.062)))
cue('kindle',(0,take(B,5.462,7.589,.162,.486,.29)[::-1]),(.714,take(A,10.552,11.034,.083,.085)))
cue('brand',(0,take(A,2.598,4.72,.452,.531)),(.084,take(B,11.406,12.315,.172,.38)),(.317,take(A,11.743,13.385,.143,.288)))
