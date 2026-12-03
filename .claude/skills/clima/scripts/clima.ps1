param(
    [string]$Ciudad = "",
    [int]$Dias = 3
)

# Obtiene el clima actual y el pronóstico usando wttr.in (sin API key).
# Si no se indica ciudad, wttr.in detecta la ubicación por la IP pública.
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

$lugar = [uri]::EscapeDataString($Ciudad)
$url = "https://wttr.in/${lugar}?format=j1&lang=es"

try {
    $data = Invoke-RestMethod -Uri $url -Headers @{ "User-Agent" = "curl/8.0" } -TimeoutSec 15
} catch {
    Write-Error "No se pudo obtener el clima: $($_.Exception.Message)"
    exit 1
}

$area = $data.nearest_area[0]
$nombre = "$($area.areaName[0].value), $($area.region[0].value), $($area.country[0].value)"
$c = $data.current_condition[0]
$desc = if ($c.lang_es) { $c.lang_es[0].value } else { $c.weatherDesc[0].value }

Write-Output "Ubicación: $nombre"
Write-Output "Ahora: $desc"
Write-Output "  Temperatura: $($c.temp_C) °C (sensación $($c.FeelsLikeC) °C)"
Write-Output "  Humedad: $($c.humidity) %   Viento: $($c.windspeedKmph) km/h $($c.winddir16Point)"
Write-Output "  Precipitación: $($c.precipMM) mm   Nubosidad: $($c.cloudcover) %   UV: $($c.uvIndex)"
Write-Output ""
Write-Output "Pronóstico:"

$Dias = [Math]::Max(1, [Math]::Min($Dias, $data.weather.Count))
foreach ($d in $data.weather[0..($Dias - 1)]) {
    $mediodia = $d.hourly | Where-Object { $_.time -eq "1200" } | Select-Object -First 1
    if (-not $mediodia) { $mediodia = $d.hourly[0] }
    $dDesc = if ($mediodia.lang_es) { $mediodia.lang_es[0].value } else { $mediodia.weatherDesc[0].value }
    $lluvia = ($d.hourly | Measure-Object -Property chanceofrain -Maximum).Maximum
    Write-Output "  $($d.date): $($d.mintempC)–$($d.maxtempC) °C, $dDesc, prob. lluvia máx. $lluvia %"
}
