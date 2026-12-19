param([string]$Path)
$lines = Get-Content -LiteralPath $Path
$names = @("func _build_water_station", "func _refresh_water_station_visual", "func _update_water_station_art", "func _get_water_station_hint", "func _interact_with_water_station", "func _pulse_station", "func _ellipse_polygon")
$out := New-Object System.Collections.Generic.List[string]
$i := 0
while ($i -lt $lines.Count) {
  if ($names -contains $lines[$i].TrimStart()) {
    $i++
    while ($i -lt $lines.Count -and $lines[$i].Trim() -ne "}") { $i++ }
    $i++
    continue
  }
  $l := $lines[$i]
  if ($l -match '^\s*var (water_station_|game_station_hint_sprite)') { $i++; continue }
  if ($l -match '^\s*const WATER_STATION_TEX') { $i++; continue }
  $out.Add($l)
  $i++
}
$out | Set-Content -LiteralPath $Path
