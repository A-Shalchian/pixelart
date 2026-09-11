$ErrorActionPreference = "Continue"
$root = Split-Path $PSScriptRoot -Parent
$ase = "C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe"
$sources = "$root\sources"
$out = "$root\assets\character"
New-Item -ItemType Directory -Force $sources, $out, "$root\work" | Out-Null

function Ase([string[]]$a) {
    $log = "$root\work\character.log"
    $p = Start-Process -FilePath $ase -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    Get-Content $log, "$log.err" -ErrorAction SilentlyContinue | Where-Object { $_ }
    Remove-Item $log, "$log.err" -Force -ErrorAction SilentlyContinue
    return $p.ExitCode
}

"== render sprites"
$code = Ase @("-b", "--script-param", "`"out=$sources`"", "--script", "`"$PSScriptRoot\character.lua`"")
"script exit=$code"
$bust = "$sources\arash-character-bust.aseprite"
$light = "$sources\arash-character-bust-light.aseprite"
$idle = "$sources\arash-character-idle.aseprite"
$walk = "$sources\arash-character-walk.aseprite"
foreach ($f in @($bust, $light, $idle, $walk, "$sources\arash-character-idle-big.aseprite", "$sources\arash-character-walk-big.aseprite")) { if (-not (Test-Path $f)) { "missing $f, stopping"; exit 1 } }

"== exports"
Remove-Item "$out\*.png", "$out\*.gif" -Force -ErrorAction SilentlyContinue
Ase @("-b", "`"$bust`"", "--save-as", "`"$out\bust.png`"") | Out-Null
Ase @("-b", "`"$bust`"", "--scale", "8", "--save-as", "`"$out\bust@8x.png`"") | Out-Null
Ase @("-b", "`"$light`"", "--scale", "8", "--save-as", "`"$out\bust-light@8x.png`"") | Out-Null
# Aseprite writes the 16 frames of each animation as single PNGs, Pillow assembles the sheets and the preview GIFs
$frames = "$root\work\character-frames"
foreach ($anim in @("idle", "walk", "idle-big", "walk-big")) {
    New-Item -ItemType Directory -Force "$frames\$anim" | Out-Null
    Remove-Item "$frames\$anim\*.png" -Force -ErrorAction SilentlyContinue
    Ase @("-b", "`"$sources\arash-character-$anim.aseprite`"", "--save-as", "`"$frames\$anim\f.png`"") | Out-Null
}

$py = @"
from PIL import Image
out = r'$out'
src = r'$frames'
dirs = ['front', 'back', 'left', 'right']
for anim in ['idle', 'walk', 'idle-big', 'walk-big']:
    frames = [Image.open(f'{src}/{anim}/f{i}.png').convert('RGBA') for i in range(1, 17)]
    fw, fh = frames[0].size
    sheets = []
    for d, name in enumerate(dirs):
        sheet = Image.new('RGBA', (fw * 4, fh), (0, 0, 0, 0))
        for k in range(4):
            sheet.paste(frames[d * 4 + k], (k * fw, 0))
        sheet.save(f'{out}/{anim}-{name}-sheet.png')
        sheets.append(sheet)
    combo = Image.new('RGBA', (fw * 4, fh * 4), (0, 0, 0, 0))
    for i, s in enumerate(sheets):
        combo.paste(s, (0, i * fh))
    combo.save(f'{out}/{anim}-4dir-sheet.png')
    combo.resize((fw * 24, fh * 24), Image.NEAREST).save(f'{out}/{anim}-4dir-sheet@6x.png')
    gif = []
    for fr in frames:
        big = fr.resize((fw * 6, fh * 6), Image.NEAREST)
        bg = Image.new('RGBA', big.size, (232, 228, 220, 255))
        bg.alpha_composite(big)
        gif.append(bg.convert('RGB').quantize(colors=64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
    gif[0].save(f'{out}/{anim}-4dir.gif', save_all=True, append_images=gif[1:], duration=125, loop=0, disposal=2)
    print(anim, 'frame', fw, fh, 'combined', combo.size, 'gif frames', len(gif))
"@
python -c $py

Get-ChildItem $out | Select-Object Name, Length
