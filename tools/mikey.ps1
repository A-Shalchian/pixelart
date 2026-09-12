$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$sources = "$root\sources\mikey"
$out = "$root\assets\mikey"
$frames = "$root\work\mikey-frames"
New-Item -ItemType Directory -Force $sources, $out, $frames, "$root\work\check" | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\mikey.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render"
Remove-Item "$sources\*.aseprite" -Force -ErrorAction SilentlyContinue
$code = Ase @("-b", "--script-param", "`"out=$sources`"", "--script", "`"$PSScriptRoot\mikey.lua`"")
"script exit=$code"
$busts = @(Get-ChildItem "$sources\mikey-*.aseprite" | Where-Object { $_.BaseName -ne "mikey-lying" })
if ($busts.Count -eq 0) { "nothing produced, stopping"; exit 1 }

"== busts at 1x, 8x, 16x"
Remove-Item "$out\*.png", "$out\*.gif" -Force -ErrorAction SilentlyContinue
foreach ($f in $busts) {
    Ase @("-b", "`"$($f.FullName)`"", "--save-as", "`"$out\$($f.BaseName).png`"") | Out-Null
    Ase @("-b", "`"$($f.FullName)`"", "--scale", "8", "--save-as", "`"$out\$($f.BaseName)@8x.png`"") | Out-Null
    Ase @("-b", "`"$($f.FullName)`"", "--scale", "16", "--save-as", "`"$out\$($f.BaseName)@16x.png`"") | Out-Null
}

"== lying: gif at 8x, frames for the sheet"
$lying = "$sources\mikey-lying.aseprite"
Ase @("-b", "`"$lying`"", "--scale", "8", "--save-as", "`"$out\mikey-lying@8x.gif`"") | Out-Null
Remove-Item "$frames\*.png" -Force -ErrorAction SilentlyContinue
Ase @("-b", "`"$lying`"", "--save-as", "`"$frames\f.png`"") | Out-Null

$py = @"
from PIL import Image
import glob, os
out = r'$out'
src = r'$frames'
frames = [Image.open(f'{src}/f{i}.png').convert('RGBA') for i in range(1, 5)]
fw, fh = frames[0].size
sheet = Image.new('RGBA', (fw * 4, fh), (0, 0, 0, 0))
for i, fr in enumerate(frames):
    sheet.paste(fr, (i * fw, 0))
sheet.save(os.path.join(out, 'mikey-lying-sheet.png'))
sheet.resize((fw * 32, fh * 8), Image.NEAREST).save(os.path.join(out, 'mikey-lying-sheet@8x.png'))
moods = ['normal', 'confused', 'thinking', 'idea', 'happy', 'sleeping']
cell, gap = 192, 16
prev = Image.new('RGBA', (gap + 6 * (cell + gap), gap * 3 + cell + fh * 4), (232, 228, 220, 255))
for i, m in enumerate(moods):
    im = Image.open(os.path.join(out, f'mikey-{m}.png')).convert('RGBA').resize((cell, cell), Image.NEAREST)
    prev.alpha_composite(im, (gap + i * (cell + gap), gap))
for i, fr in enumerate(frames):
    big = fr.resize((fw * 4, fh * 4), Image.NEAREST)
    prev.alpha_composite(big, (gap + i * (fw * 4 + gap), gap * 2 + cell))
prev.save(os.path.join(out, 'preview.png'))
print('preview', prev.size, 'lying frame', fw, fh)
"@
python -c $py

Get-ChildItem $out | Select-Object Name, Length
