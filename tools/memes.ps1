$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$sources = "$root\sources\emotes"
$out = "$root\assets\emotes"
New-Item -ItemType Directory -Force $sources, $out, "$out\follower", "$out\sub", "$root\work\check" | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\memes.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render meme emotes"
Remove-Item "$sources\follower-*.aseprite", "$sources\sub-*.aseprite" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "`"out=$sources`"", "--script", "`"$PSScriptRoot\memes.lua`"")
"script exit=$code"
$files = @(Get-ChildItem "$sources\follower-*.aseprite", "$sources\sub-*.aseprite")
if ($files.Count -eq 0) { "no emotes produced, stopping"; exit 1 }

"== export 28, 56, 112 (png static, gif animated)"
Remove-Item "$out\follower\*.png", "$out\follower\*.gif", "$out\sub\*.png", "$out\sub\*.gif" -Force -ErrorAction SilentlyContinue
foreach ($f in $files) {
    $group, $name = $f.BaseName -split "-", 2
    $ext = "png"
    if ($name.EndsWith("-anim")) { $ext = "gif" }
    foreach ($s in @(1, 2, 4)) {
        $px = 28 * $s
        Ase @("-b", "`"$($f.FullName)`"", "--scale", "$s", "--save-as", "`"$out\$group\$name-$px.$ext`"") | Out-Null
    }
}

# preview sheet at 4x on the light panel colour, follower row then sub row, animated ones show their first frame
$py = @"
from PIL import Image
import glob, os
out = r'$out'
cell, gap, per = 112, 16, 8
rows = []
for g in ['follower', 'sub']:
    files = sorted(glob.glob(os.path.join(out, g, '*-112.png'))) + sorted(glob.glob(os.path.join(out, g, '*-anim-112.gif')))
    ims = []
    for f in files:
        im = Image.open(f)
        im.seek(0)
        ims.append(im.convert('RGBA'))
    for i in range(0, len(ims), per):
        rows.append(ims[i:i + per])
cols = max(len(r) for r in rows)
sheet = Image.new('RGBA', (gap + cols * (cell + gap), gap + len(rows) * (cell + gap)), (232, 228, 220, 255))
for ri, r in enumerate(rows):
    for ci, im in enumerate(r):
        sheet.alpha_composite(im, (gap + ci * (cell + gap), gap + ri * (cell + gap)))
sheet.save(os.path.join(out, 'preview.png'))
print('preview', sheet.size, [len(r) for r in rows])
for g in ['follower', 'sub']:
    for f in glob.glob(os.path.join(out, g, '*-112.gif')):
        im = Image.open(f)
        print(os.path.basename(f), im.n_frames, 'frames', os.path.getsize(f), 'bytes')
"@
python -c $py

Get-ChildItem "$out\follower", "$out\sub" | Where-Object { $_.Name -match "-28\.(png|gif)$" } | Select-Object -ExpandProperty Name
