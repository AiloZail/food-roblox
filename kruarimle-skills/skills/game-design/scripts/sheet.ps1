# Contact sheet from a clip, decoded on the GPU (user rule: heavy work goes to the RTX card).
# Usage: sheet.ps1 -Clip <mp4> [-Start 0] [-Dur 0 (=all)] [-Fps 6] [-Cols 6] [-Crop 1.0 (centre width fraction)] [-W 360] [-Out <jpg>]
param(
  [Parameter(Mandatory)][string]$Clip,
  [double]$Start = 0, [double]$Dur = 0, [double]$Fps = 6, [int]$Cols = 6,
  [double]$Crop = 1.0, [int]$W = 360, [string]$Out = ""
)
if (-not (Test-Path $Clip)) { throw "clip not found: $Clip" }
$len = [double](ffprobe -v error -show_entries format=duration -of csv=p=0 $Clip)
$span = if ($Dur -gt 0) { [Math]::Min($Dur, $len - $Start) } else { $len - $Start }
$n = [Math]::Max(1, [Math]::Ceiling($span * $Fps))
$rows = [Math]::Ceiling($n / $Cols)
if (-not $Out) { $Out = [IO.Path]::ChangeExtension($Clip, ".sheet.jpg") }
$vf = "fps=$Fps"
if ($Crop -lt 1) { $vf += ",crop=iw*${Crop}:ih:iw*$((1-$Crop)/2):0" }
$vf += ",scale=${W}:-2,tile=${Cols}x${rows}"
$ss = @(); if ($Start -gt 0) { $ss = @("-ss", "$Start") }
$tt = @(); if ($Dur -gt 0) { $tt = @("-t", "$Dur") }
ffmpeg -hide_banner -loglevel error -y -hwaccel cuda @ss @tt -i $Clip -vf $vf -frames:v 1 $Out
if (-not (Test-Path $Out)) { throw "sheet not written" }
"$Out  ($n frames, ${Cols}x$rows, clip ${len}s)"
