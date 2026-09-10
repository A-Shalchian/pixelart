# Scans assets\intros and videos\*\ for MP4s and writes web\manifest.json plus web\manifest.js for the gallery.
$root = Split-Path $PSScriptRoot -Parent
$items = @()

function Parse-Item($file, $rel, $group, $video) {
    $design = ""; $theme = ""; $orient = ""
    if ($file.BaseName -match '^arash-(?<design>[a-z]+)-(?<theme>[a-z]+)-(?<orient>landscape|portrait)') {
        $design = $Matches.design; $theme = $Matches.theme; $orient = $Matches.orient
    } elseif ($file.BaseName -match '^arash-intro-(?<design>[a-z]+)-(?<orient>landscape|portrait)') {
        $design = $Matches.design; $theme = "night"; $orient = $Matches.orient
    }
    return [ordered]@{
        name = $file.BaseName
        path = $rel
        group = $group
        video = $video
        design = $design
        theme = $theme
        orient = $orient
        size = $file.Length
        mtime = $file.LastWriteTime.ToString("yyyy-MM-dd HH:mm")
    }
}

foreach ($f in (Get-ChildItem "$root\assets\intros\*.mp4" -ErrorAction SilentlyContinue | Sort-Object Name)) {
    $items += Parse-Item $f ("assets/intros/" + $f.Name) "library" ""
}
foreach ($dir in (Get-ChildItem "$root\videos" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)) {
    foreach ($f in (Get-ChildItem "$($dir.FullName)\*.mp4" -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $items += Parse-Item $f ("videos/" + $dir.Name + "/" + $f.Name) "video" $dir.Name
    }
}

$manifest = [ordered]@{ generated = (Get-Date -Format "yyyy-MM-dd HH:mm"); items = @($items) }
$json = $manifest | ConvertTo-Json -Depth 5
$enc = New-Object System.Text.UTF8Encoding $false
New-Item -ItemType Directory -Force "$root\web" | Out-Null
[System.IO.File]::WriteAllText("$root\web\manifest.json", $json, $enc)
[System.IO.File]::WriteAllText("$root\web\manifest.js", "window.PIXELART_MANIFEST = $json;`n", $enc)
"manifest: $($items.Count) items"
