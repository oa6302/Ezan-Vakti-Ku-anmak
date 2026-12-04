param([string]$Klasor, [string]$Cikti)
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime]
$null = [Windows.Globalization.Language, Windows.Globalization, ContentType = WindowsRuntime]
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Bekle($op, [Type]$t) { $task = $asTask.MakeGenericMethod($t).Invoke($null, @($op)); $task.Wait(-1) | Out-Null; $task.Result }
$motor = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage([Windows.Globalization.Language]::new('tr'))
Get-ChildItem $Klasor -Filter *.png | Sort-Object Name | ForEach-Object {
  $hedef = Join-Path $Cikti ($_.BaseName + '.json')
  if (Test-Path $hedef) { return }
  $dosya = Bekle ([Windows.Storage.StorageFile]::GetFileFromPathAsync($_.FullName)) ([Windows.Storage.StorageFile])
  $akis = Bekle ($dosya.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
  $coz = Bekle ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($akis)) ([Windows.Graphics.Imaging.BitmapDecoder])
  $bmp = Bekle ($coz.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
  $sonuc = Bekle ($motor.RecognizeAsync($bmp)) ([Windows.Media.Ocr.OcrResult])
  $satirlar = @($sonuc.Lines | ForEach-Object {
    $k = @($_.Words | ForEach-Object { $_.BoundingRect })
    [pscustomobject]@{ t = $_.Text; x = [int]($k | Measure-Object X -Minimum).Minimum; y = [int]($k | Measure-Object Y -Minimum).Minimum; h = [int]($k | Measure-Object Height -Maximum).Maximum; w = $bmp.PixelWidth }
  })
  $akis.Dispose(); $bmp.Dispose()
  ConvertTo-Json -InputObject $satirlar -Depth 3 -Compress | Out-File -Encoding utf8 $hedef
}
