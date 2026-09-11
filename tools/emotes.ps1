$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$sources = "$root\sources\emotes"
$out = "$root\assets\emotes"
New-Item -ItemType Directory -Force $sources, $out, "$out\follower", "$out\sub", "$root\work\check" | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\emotes.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render emotes"
Remove-Item "$sources\*.aseprite" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "`"out=$sources`"", "--script", "`"$PSScriptRoot\emotes.lua`"")
"script exit=$code"
$files = Get-ChildItem "$sources\*.aseprite"
if ($files.Count -eq 0) { "no emotes produced, stopping"; exit 1 }

"== export 28, 56, 112"
Remove-Item "$out\follower\*.png", "$out\sub\*.png" -Force -ErrorAction SilentlyContinue
foreach ($f in $files) {
    $group, $name = $f.BaseName -split "-", 2
    foreach ($s in @(1, 2, 4)) {
        $px = 28 * $s
        Ase @("-b", "`"$($f.FullName)`"", "--scale", "$s", "--save-as", "`"$out\$group\$name-$px.png`"") | Out-Null
    }
}

# preview sheet: every emote at 4x on the light panel colour, follower row then sub row
$py = @"
from PIL import Image
import glob, os
out = r'$out'
groups = ['follower', 'sub']
cell, gap = 112, 16
rows = []
for g in groups:
    files = sorted(glob.glob(os.path.join(out, g, '*-112.png')))
    rows.append([Image.open(f).convert('RGBA') for f in files])
cols = max(len(r) for r in rows)
w = gap + cols * (cell + gap)
h = gap + len(rows) * (cell + gap)
sheet = Image.new('RGBA', (w, h), (232, 228, 220, 255))
for ri, r in enumerate(rows):
    for ci, im in enumerate(r):
        sheet.alpha_composite(im, (gap + ci * (cell + gap), gap + ri * (cell + gap)))
sheet.save(os.path.join(out, 'preview.png'))
print('preview', sheet.size, [len(r) for r in rows])
"@
python -c $py

Get-ChildItem "$out\follower", "$out\sub" -Filter "*-28.png" | Select-Object -ExpandProperty Name
