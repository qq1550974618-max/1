param([Parameter(Mandatory=$true)][string]$Source,[string]$Python='python',[switch]$StrideOnly)
$ErrorActionPreference='Stop'
$to=Join-Path $PSScriptRoot '../audio/oath'
New-Item -ItemType Directory -Path $to -Force | Out-Null
function Get-OathSample([int]$vol,[string]$key,[double]$start,[double]$finish,[double]$tail){
  $a=$start/60.; $duration=($finish-$start)/60.; $at=$duration-$tail
  $clip=if($key -like '10_*'){$sword}else{"$Source/V${vol}mix.wav"}
  & ffmpeg -hide_banner -loglevel error -y -i $clip -af "atrim=start=${a}:end=$($finish/60.),asetpts=PTS-STARTPTS,afade=t=in:st=0:d=0.004,afade=t=out:st=${at}:d=$tail" -ar 44100 -ac 2 -c:a pcm_s16le "$to/$key.wav"
  if($LASTEXITCODE){throw $key}
}
$sword=Join-Path $env:TEMP 'sword-without-boots519.wav'
& $Python "$PSScriptRoot/steel-without-footfalls.py" $Source $sword
if($LASTEXITCODE){throw 'dragsword score'}
Get-OathSample 3 '10_raise' 74 117 .008
Get-OathSample 3 '10_cut' 117 186 .085
if($StrideOnly){return}
Get-OathSample 2 '8_raise' 0 48 .008
Get-OathSample 2 '8_cut' 48 123 .011
Get-OathSample 2 '15_raise' 123 154 .008
Get-OathSample 2 '15_cut' 154 212 .088
Get-OathSample 2 '9_raise' 235 267 .008
Get-OathSample 2 '9_cut' 267 480 .085
Get-OathSample 3 '11_raise' 182 199 .008
Get-OathSample 3 '11_cut' 199 300 .085
Get-OathSample 3 '12_raise' 300 339 .008
Get-OathSample 3 '12_cut' 339 489 .085
Get-OathSample 3 '13_raise' 510 546 .008
Get-OathSample 3 '13_cut' 546 720 .085
Get-OathSample 3 '14_raise' 720 840 .008
Get-OathSample 3 '14_cut' 840 930 .085
Get-OathSample 3 'reverse' 1230 1305 .13
