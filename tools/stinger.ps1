param(
    [string]$Theme = "night",
    [int]$Scale = 6,
    [int]$Fps = 30
)

$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$Name = "arash-stinger-$Theme"
$outDir = "$root\assets\stinger"
$srcDir = "$root\sources"
$frames = "$root\work\frames\$Name"
$check = "$root\work\check"
New-Item -ItemType Directory -Force $outDir, $srcDir, $frames, $check | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\$Name.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render sprite theme=$Theme"
$sprite = "$srcDir\$Name.aseprite"
Remove-Item $sprite -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "theme=$Theme", "--script-param", "name=$Name", "--script-param", "`"out=$srcDir`"", "--script", "`"$PSScriptRoot\stinger.lua`"")
"script exit=$code"
if (-not (Test-Path $sprite)) { "sprite not produced, stopping"; exit 1 }

"== png frames x$Scale"
Remove-Item "$frames\*.png" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "`"$sprite`"", "--scale", "$Scale", "--save-as", "`"$frames\f.png`"")
$count = (Get-ChildItem "$frames\*.png").Count
"frames exit=$code count=$count"

"== webm with alpha (OBS stinger)"
$webm = "$outDir\$Name.webm"
ffmpeg -y -loglevel error -framerate $Fps -start_number 1 -i "$frames\f%d.png" -c:v libvpx-vp9 -pix_fmt yuva420p -b:v 0 -crf 18 -auto-alt-ref 0 -row-mt 1 $webm
"webm exit=$LASTEXITCODE"

"== mov ProRes 4444 with alpha (Premiere)"
$mov = "$outDir\$Name.mov"
ffmpeg -y -loglevel error -framerate $Fps -start_number 1 -i "$frames\f%d.png" -c:v prores_ks -profile:v 4444 -pix_fmt yuva444p10le -vendor apl0 $mov
"mov exit=$LASTEXITCODE"

# demo: last second of the night intro, cut to the day intro, stinger laid over the cut at its transition point
"== demo mp4"
$a = "$root\assets\intros\arash-street-night-landscape.mp4"
$b = "$root\assets\intros\arash-street-day-landscape.mp4"
$demo = "$outDir\$Name-demo.mp4"
$point = [math]::Round(14 / $Fps, 3)
$start = [math]::Round(1.0 - $point, 3)
ffmpeg -y -loglevel error -sseof -1.0 -i $a -t 2.0 -i $b -framerate $Fps -start_number 1 -i "$frames\f%d.png" -filter_complex "[0:v]setpts=PTS-STARTPTS[a];[1:v]setpts=PTS-STARTPTS[b];[a][b]concat=n=2:v=1:a=0[base];[2:v]setpts=PTS-STARTPTS+$start/TB[st];[base][st]overlay=eof_action=pass:format=auto,format=yuv420p[out]" -map "[out]" -r $Fps -c:v libx264 -crf 16 -preset slow -movflags +faststart $demo
"demo exit=$LASTEXITCODE"

"== check frames"
Remove-Item "$check\$Name-*.png" -Force -ErrorAction SilentlyContinue
foreach ($fr in @(4, 9, 14, 18, 26, 31)) {
    $idx = $fr - 1
    Ase @("-b", "`"$sprite`"", "--frame-range", "$idx,$idx", "--scale", "2", "--save-as", "`"$check\$Name-f$fr.png`"") | Out-Null
}
Get-ChildItem "$check\$Name-*.png" | Select-Object -ExpandProperty FullName

"== outputs"
Get-ChildItem $webm, $mov, $demo, $sprite | Select-Object FullName, Length
ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,pix_fmt,nb_frames -of csv=p=0 $webm
