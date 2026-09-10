param(
    [string]$Design = "city",
    [string]$Orient = "landscape",
    [string]$Title = "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG",
    [string]$Name = "",
    [int]$Scale = 0,
    [string]$Script = ""
)

$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
if (-not $Script) { $Script = Join-Path $PSScriptRoot "intro.lua" }
if (-not $Name) { $Name = "arash-intro-$Design-$Orient" }
if ($Scale -eq 0) { if ($Orient -eq "landscape") { $Scale = 6 } else { $Scale = 4 } }
$Title = $Title -replace '"', ''
if ($Title.Trim() -eq "") { $Title = "none" }

$assets = "$root\assets\intros"
$sources = "$root\sources"
$frames = "$root\work\frames\$Name"
$check = "$root\work\check"
New-Item -ItemType Directory -Force $assets, $sources, $frames, $check | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\$Name.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render sprite ($Script)"
$sprite = "$sources\$Name.aseprite"
Remove-Item $sprite -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "design=$Design", "--script-param", "orient=$Orient", "--script-param", "`"title=$Title`"", "--script-param", "name=$Name", "--script-param", "`"out=$sources`"", "--script", "`"$Script`"")
"script exit=$code"
if (-not (Test-Path $sprite)) { "sprite not produced, stopping"; exit 1 }

"== png frames x$Scale"
Remove-Item "$frames\*.png" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "`"$sprite`"", "--scale", "$Scale", "--save-as", "`"$frames\f.png`"")
$count = (Get-ChildItem "$frames\*.png").Count
"frames exit=$code count=$count"

"== mp4"
ffmpeg -y -loglevel error -framerate 15 -start_number 1 -i "$frames\f%d.png" -vf "tpad=stop_mode=clone:stop_duration=0.6,format=yuv420p" -r 30 -c:v libx264 -crf 16 -preset slow -movflags +faststart "$assets\$Name.mp4"
"ffmpeg exit=$LASTEXITCODE"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,nb_frames,duration -of csv=p=0 "$assets\$Name.mp4"

"== gif x$Scale"
$code = Ase @("-b", "`"$sprite`"", "--scale", "$Scale", "--save-as", "`"$assets\$Name.gif`"")
"gif exit=$code"

"== check frames"
Remove-Item "$check\$Name-*.png" -Force -ErrorAction SilentlyContinue
foreach ($fr in @(10, 24, 40, 60, 79)) {
    $code = Ase @("-b", "`"$sprite`"", "--frame-range", "$fr,$fr", "--scale", "2", "--save-as", "`"$check\$Name-f$fr.png`"")
}
Get-ChildItem "$check\$Name-*.png" | Select-Object -ExpandProperty FullName

"== outputs"
Get-ChildItem "$assets\$Name.*", $sprite | Select-Object FullName, Length
