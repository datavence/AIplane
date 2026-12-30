# Testa apenas a configuracao. Nao inicia servicos nem usa o arquivo pessoal.
$ErrorActionPreference='Stop'
$previous=$env:LOCALAPPDATA
$context=$env:DOCKER_CONTEXT
$temp=Join-Path ([IO.Path]::GetTempPath()) ("aiplane-"+[guid]::NewGuid())
$folder=Join-Path $temp 'AIplane-test'
$file=Join-Path $folder 'local.env'
try {
  $env:LOCALAPPDATA=$temp
  & "$PSScriptRoot\local.ps1" preparar
  $original=Get-Content -LiteralPath $file -Raw
  $values=[regex]::Matches($original,'(?m)^[A-Z_]+=([A-F0-9]{64})$') | ForEach-Object {$_.Groups[1].Value}
  if (($values | Sort-Object -Unique).Count -ne 5) {throw 'Segredos invalidos'}
  & "$PSScriptRoot\local.ps1" preparar
  if ((Get-Content -LiteralPath $file -Raw) -cne $original) {throw 'Arquivo substituido'}
  [IO.File]::WriteAllText($file,$original.Replace('127.0.0.1','example.invalid'))
  try {
    & "$PSScriptRoot\local.ps1" preparar
    throw 'Origem externa aceita'
  } catch {if ($_.Exception.Message -ne 'Destino local invalido.') {throw}}
  $env:DOCKER_CONTEXT='teste-bloqueado'
  try {
    & "$PSScriptRoot\local.ps1" preparar
    throw 'Contexto externo aceito'
  } catch {if ($_.Exception.Message -notlike 'Use o Docker Desktop local*') {throw}}
  Write-Output 'OK: geracao, preservacao, origem e contexto Docker'
} finally {
  $env:LOCALAPPDATA=$previous
  $env:DOCKER_CONTEXT=$context
  if (Test-Path -LiteralPath $file) {[IO.File]::Delete($file)}
  if (Test-Path -LiteralPath $folder) {[IO.Directory]::Delete($folder)}
  if (Test-Path -LiteralPath $temp) {[IO.Directory]::Delete($temp)}
}
