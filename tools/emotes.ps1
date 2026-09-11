$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$sources = "$root\sources\emotes"
$out = "$root\assets\emotes"
New-Item -ItemType Directory -Force $sources, $out, "$out\face", "$root\work\check" | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\emotes.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render face emotes"
Remove-Item "$sources\face-*.aseprite" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "`"out=$sources`"", "--script", "`"$PSScriptRoot\emotes.lua`"")
"script exit=$code"
$files = @(Get-ChildItem "$sources\face-*.aseprite")
if ($files.Count -eq 0) { "no emotes produced, stopping"; exit 1 }

"== export 28, 56, 112"
Remove-Item "$out\face\*.png" -Force -ErrorAction SilentlyContinue
foreach ($f in $files) {
    $name = $f.BaseName.Substring(5)
    foreach ($s in @(1, 2, 4)) {
        $px = 28 * $s
        Ase @("-b", "`"$($f.FullName)`"", "--scale", "$s", "--save-as", "`"$out\face\$name-$px.png`"") | Out-Null
    }
}

# preview sheet: every face emote at 4x on the light panel colour
$py = @"
from PIL import Image
import glob, os
out = r'$out'
cell, gap = 112, 16
files = sorted(glob.glob(os.path.join(out, 'face', '*-112.png')))
ims = [Image.open(f).convert('RGBA') for f in files]
per = 6
rows = [ims[i:i + per] for i in range(0, len(ims), per)]
sheet = Image.new('RGBA', (gap + per * (cell + gap), gap + len(rows) * (cell + gap)), (232, 228, 220, 255))
for ri, r in enumerate(rows):
    for ci, im in enumerate(r):
        sheet.alpha_composite(im, (gap + ci * (cell + gap), gap + ri * (cell + gap)))
sheet.save(os.path.join(out, 'face-preview.png'))
print('preview', sheet.size, len(ims))
"@
python -c $py

Get-ChildItem "$out\face" -Filter "*-28.png" | Select-Object -ExpandProperty Name
