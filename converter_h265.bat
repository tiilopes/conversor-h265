@echo off
setlocal DisableDelayedExpansion
title Conversor H.265 NVENC

rem === Qualidade: menor = melhor imagem e arquivo maior (faixa util: 22 a 30) ===
set "CQ=26"

where ffmpeg >nul 2>&1
if errorlevel 1 goto sem_ffmpeg
if "%~1"=="" goto sem_arquivo

set "SELF=%~f0"
set "LISTA=%TEMP%\h265_%RANDOM%%RANDOM%.txt"

:loop
if "%~1"=="" goto fim
set "IN=%~f1"
set "EXT=.mkv"
set "EXTRA="
if /i "%~x1"==".mp4" goto mp4
if /i "%~x1"==".mov" goto mp4
if /i "%~x1"==".m4v" goto mp4
goto preparar

:mp4
set "EXT=.mp4"
set "EXTRA=-tag:v hvc1 -movflags +faststart+use_metadata_tags"

:preparar
set "OUT=%~dpn1_h265%EXT%"
echo.
echo ============================================================
echo Arquivo: "%~nx1"
echo ============================================================
if exist "%OUT%" goto ja_existe

powershell -NoProfile -Command "$t=Get-Content -LiteralPath $env:SELF -Raw; iex ($t -split '#PSCODE#\r?\n')[-1]"
if errorlevel 1 goto erro

powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $a=(Get-Item -LiteralPath $env:IN).Length; $b=(Get-Item -LiteralPath $env:OUT).Length; Write-Host ''; Write-Host ('Original:   {0:N2} MB' -f ($a/1MB)); Write-Host ('Convertido: {0:N2} MB' -f ($b/1MB)); if($b -lt $a){ Write-Host ('GANHO:      {0:N2} MB ({1:N1}%% menor)' -f (($a-$b)/1MB), (100*($a-$b)/$a)) -ForegroundColor Green; Add-Content -LiteralPath $env:LISTA -Value $env:IN -Encoding UTF8 } else { Remove-Item -LiteralPath $env:OUT; Write-Host 'Sem ganho: o novo ficou maior ou igual e foi apagado. O original ja esta bem comprimido.' -ForegroundColor Yellow; exit 1 }"
goto proximo

:ja_existe
echo Ja existe a versao _h265 deste video. Pulando.
goto proximo

:erro
echo.
echo ERRO na conversao. Veja a mensagem acima.
if exist "%OUT%" del "%OUT%"

:proximo
shift
goto loop

:sem_ffmpeg
echo ffmpeg nao encontrado. Instale com:  winget install Gyan.FFmpeg
goto fim

:sem_arquivo
echo Arraste um ou mais videos para cima deste arquivo .bat

:fim
if not exist "%LISTA%" goto encerrar
echo.
echo ============================================================
echo Videos convertidos com ganho:
powershell -NoProfile -Command "Get-Content -LiteralPath $env:LISTA -Encoding UTF8"
echo.
echo Confira os videos convertidos antes de responder.
echo S = apagar todos os originais   N = manter todos   U = um por um
choice /C SNU /M "O que fazer com os originais"
if errorlevel 3 goto um_a_um
if errorlevel 2 goto encerrar
set "MODO=S"
goto apagar

:um_a_um
set "MODO=U"

:apagar
powershell -NoProfile -Command "Add-Type -AssemblyName Microsoft.VisualBasic; foreach($p in @(Get-Content -LiteralPath $env:LISTA -Encoding UTF8)){ if($env:MODO -eq 'U' -and (Read-Host ('Apagar ' + $p + ' [S/N]')) -ne 'S'){ continue }; try { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($p,'OnlyErrorDialogs','SendToRecycleBin'); Write-Host ('Na Lixeira: ' + $p) } catch { Write-Host ('Nao foi possivel apagar: ' + $p) } }"

:encerrar
if exist "%LISTA%" del "%LISTA%"
echo.
pause
exit /b

#PSCODE#
$dur = 0.0
try { $dur = [double](& ffprobe -v error -show_entries format=duration -of csv=p=0 $env:IN) } catch {}

$a = @('-hide_banner','-loglevel','error','-nostats','-progress','pipe:1','-n','-hwaccel','cuda','-i',$env:IN,
  '-map','0:V:0','-map','0:a?','-map','0:s?','-map_metadata','0',
  '-c:v','hevc_nvenc','-preset','p7','-tune','hq','-rc','vbr','-cq',$env:CQ,'-b:v','0',
  '-multipass','fullres','-rc-lookahead','32','-spatial-aq','1','-temporal-aq','1',
  '-bf','4','-b_ref_mode','middle','-profile:v','main10','-pix_fmt','p010le',
  '-c:a','copy','-c:s','copy')
if ($env:OUT -like '*.mp4') { $a += '-tag:v','hvc1','-movflags','+faststart+use_metadata_tags' }
$a += $env:OUT

$giro = '|','/','-','\'
$n = 0; $seg = 0.0; $vel = 0.0; $largura = 30
& ffmpeg @a | ForEach-Object {
  if ($_ -match '^out_time_us=(\d+)') { $seg = [double]$matches[1] / 1000000 }
  elseif ($_ -match '^speed=\s*([\d.]+)x') { $vel = [double]$matches[1] }
  elseif ($_ -match '^progress=(\w+)') {
    $pct = 0
    if ($dur -gt 0) { $pct = [math]::Min(100, [math]::Floor(100 * $seg / $dur)) }
    if ($matches[1] -eq 'end' -and $seg -gt 0) { $pct = 100 }
    $cheio = [int][math]::Floor($largura * $pct / 100)
    $resta = '--:--:--'
    if ($vel -gt 0 -and $dur -gt 0) {
      $resta = [TimeSpan]::FromSeconds([math]::Max(0, ($dur - $seg) / $vel)).ToString('hh\:mm\:ss')
    }
    $icone = $giro[$n % 4]
    if ($pct -eq 100) { $icone = 'OK' }
    Write-Host ("`r  {0,-2} " -f $icone) -NoNewline -ForegroundColor Yellow
    Write-Host (([string][char]0x2588) * $cheio) -NoNewline -ForegroundColor Green
    Write-Host (([string][char]0x2591) * ($largura - $cheio)) -NoNewline -ForegroundColor DarkGray
    Write-Host (" {0,3}%" -f $pct) -NoNewline -ForegroundColor Green
    Write-Host ("  {0,5:N1}x" -f $vel) -NoNewline -ForegroundColor White
    Write-Host ("  resta {0}  " -f $resta) -NoNewline -ForegroundColor Gray
    $n++
  }
}
$codigo = $LASTEXITCODE
Write-Host ''
exit $codigo
