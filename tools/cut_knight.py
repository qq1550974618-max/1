"""Rebuild V5.15 knight-only one-shots from the supplied 24 fps take.
Usage: python tools/cut_knight.py <original.mp4> [output directory]
Only trimming and very short boundary fades. No re-pitch, layering or looping.
"""
import hashlib
import json
import subprocess
import sys
import wave
from pathlib import Path
import numpy as np

H = 'b2e78760228d8b94ef8a00480b31ba04d35b932646462af09b39416a8e97e4c7'
SR = 44100
# start, end, fade in, fade out, visible beat / transient (absolute seconds)
CUTS = {
    "stride_a": (.382, .651, .013, .052, .431),
    "stride_b": (.661, .929, .012, .023, .739),
    "shoulder": (.930, 1.377, .006, .065, .956),
    "level": (1.375, 2.103, .021, .093, 1.521),
    "fall": (2.102, 3.224, .023, .129, 2.295),
    "turn": (3.238, 3.827, .015, .087, 3.289),
    "reverse": (3.838, 4.572, .018, .089, 4.016),
    "finish": (4.573, 5.208, .019, .173, 4.712),
    "wheel": (9.531, 9.813, .017, .052, 9.655),
    "plunge": (13.232, 15.010, .019, .314, 13.316),
}
def main():
    src = Path(sys.argv[1])
    if hashlib.sha256(src.read_bytes()).hexdigest() != H:
        raise SystemExit("This edit list needs the original 15 s take.")
    dest = Path(sys.argv[2]) if len(sys.argv)>2 else Path(__file__).resolve().parents[1]/'audio'/'knight'
    dest.mkdir(parents=True, exist_ok=True)
    stream = subprocess.check_output(['ffmpeg','-nostdin','-loglevel','error','-i',str(src),'-map','0:a:0','-ar',str(SR),'-ac','2','-f','f32le','pipe:1'])
    track = np.frombuffer(stream, '<f4').reshape(-1,2)
    result = {}
    for name, (a,b,fade_in,fade_out,hit) in CUTS.items():
        sample = track[round(a*SR):round(b*SR)].astype(np.float64)
        for t,view in [(fade_in,sample),(fade_out,sample[::-1])]:
            n=round(t*SR)
            view[:n]*=np.sin(np.linspace(0,np.pi/2,n))[:,None]**2
        assert abs(sample).max() < 1
        pcm = np.rint(sample*32767).astype('<i2')
        out=dest/(name+'.wav')
        with wave.open(str(out),'wb') as wav:
            wav.setparams((2,2,SR,0,'NONE','not compressed'))
            wav.writeframes(pcm.tobytes())
        assert not pcm[[0,-1]].any()
        result[name]=dict(start=a,end=b,beat=round(hit-a,4),frames=len(sample),peak_db=round(20*np.log10(abs(sample).max()),2),sha256=hashlib.sha256(out.read_bytes()).hexdigest())
    print(json.dumps(result,ensure_ascii=False,indent=2))
if __name__ == '__main__':
    main()
