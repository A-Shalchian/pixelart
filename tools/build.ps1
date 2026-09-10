param(
    [string]$Design = "street",
    [string]$Orient = "landscape",
    [string]$Theme = "night",
    [string]$Title = "none",
    [string]$Name = "",
    [int]$Scale = 0,
    [int]$Fps = 30,
    [string]$Script = ""
)

$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
if (-not $Script) { $Script = Join-Path $PSScriptRoot "intro.lua" }
if (-not $Name) { $Name = "arash-$Design-$Theme-$Orient" }
if ($Scale -eq 0) { if ($Orient -eq "landscape") { $Scale = 6 } else { $Scale = 4 } }
$Title = ($Title -replace '"', '').Trim()
if ($Title -eq "") { $Title = "none" }

# no title: a reusable base asset. With a title: a per-video folder named by date and title.
if ($Title -eq "none") {
    $outDir = "$root\assets\intros"
    $srcDir = "$root\sources"
} else {
    $slug = ($Title.ToLower() -replace "[^a-z0-9]+", "-").Trim("-")
    if ($slug.Length -gt 60) { $slug = $slug.Substring(0, 60).Trim("-") }
    $outDir = "$root\videos\$(Get-Date -Format yyyy-MM-dd) $slug"
    $srcDir = $outDir
}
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

"== render sprite ($Script) design=$Design theme=$Theme orient=$Orient title=$Title"
$sprite = "$srcDir\$Name.aseprite"
Remove-Item $sprite -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "design=$Design", "--script-param", "orient=$Orient", "--script-param", "theme=$Theme", "--script-param", "`"title=$Title`"", "--script-param", "name=$Name", "--script-param", "`"out=$srcDir`"", "--script", "`"$Script`"")
"script exit=$code"
if (-not (Test-Path $sprite)) { "sprite not produced, stopping"; exit 1 }

"== png frames x$Scale"
Remove-Item "$frames\*.png" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "`"$sprite`"", "--scale", "$Scale", "--save-as", "`"$frames\f.png`"")
$count = (Get-ChildItem "$frames\*.png").Count
"frames exit=$code count=$count"

"== mp4 $Fps fps"
$mp4 = "$outDir\$Name.mp4"
ffmpeg -y -loglevel error -framerate $Fps -start_number 1 -i "$frames\f%d.png" -vf "tpad=stop_mode=clone:stop_duration=0.6,format=yuv420p" -r $Fps -c:v libx264 -crf 14 -preset slow -movflags +faststart $mp4
"ffmpeg exit=$LASTEXITCODE"
ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate,nb_frames,duration -of csv=p=0 $mp4

"== check frames"
Remove-Item "$check\$Name-*.png" -Force -ErrorAction SilentlyContinue
$picks = @(0.12, 0.3, 0.5, 0.75, 0.99) | ForEach-Object { [math]::Max(1, [math]::Floor($count * $_)) }
foreach ($fr in $picks) {
    $idx = $fr - 1
    $code = Ase @("-b", "`"$sprite`"", "--frame-range", "$idx,$idx", "--scale", "2", "--save-as", "`"$check\$Name-f$fr.png`"")
}
Get-ChildItem "$check\$Name-*.png" | Select-Object -ExpandProperty FullName

"== outputs"
Get-ChildItem $mp4, $sprite | Select-Object FullName, Length

if (Test-Path "$PSScriptRoot\manifest.ps1") { & "$PSScriptRoot\manifest.ps1" | Out-Null; "manifest refreshed" }
