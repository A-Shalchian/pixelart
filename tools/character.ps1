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
$panel = "$sources\arash-character-bust-panel.aseprite"
$idle = "$sources\arash-character-idle.aseprite"
foreach ($f in @($bust, $panel, $idle)) { if (-not (Test-Path $f)) { "missing $f, stopping"; exit 1 } }

"== exports"
Ase @("-b", "`"$bust`"", "--save-as", "`"$out\bust.png`"") | Out-Null
Ase @("-b", "`"$bust`"", "--scale", "8", "--save-as", "`"$out\bust@8x.png`"") | Out-Null
Ase @("-b", "`"$panel`"", "--scale", "8", "--save-as", "`"$out\bust-panel@8x.png`"") | Out-Null
Ase @("-b", "`"$idle`"", "--sheet", "`"$out\idle-sheet.png`"", "--sheet-type", "horizontal") | Out-Null
Ase @("-b", "`"$idle`"", "--scale", "6", "--sheet", "`"$out\idle-sheet@6x.png`"", "--sheet-type", "horizontal") | Out-Null
Ase @("-b", "`"$idle`"", "--scale", "6", "--save-as", "`"$out\idle.gif`"") | Out-Null

Get-ChildItem $out | Select-Object Name, Length
