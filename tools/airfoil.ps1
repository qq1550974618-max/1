param([Parameter(Mandatory=$true)][string]$Video)
# The two contiguous rotations share the original attack, stereo space and decay.
# Fit both between lift and descent. The separate landing cues stay unchanged.
& ffmpeg -nostdin -v error -y -i $Video -vn -af "atrim=start=7.365:end=8.718,asetpts=PTS-STARTPTS,highpass=f=68,atempo=1.6,afade=t=in:st=0:d=0.007,afade=t=out:st=0.728:d=0.115,volume=-2dB" -ar 44100 -ac 2 -c:a pcm_s16le "$PSScriptRoot/../audio/oath/airfoil.wav"
if($LASTEXITCODE){throw 'audio extraction failed'}
