[CmdletBinding()]
param(
  [ValidateSet('preparar','iniciar','parar','status','testar','compilar')]
  [string]$Acao='status',
  [ValidateSet('web','admin','api','space','live','todos')]
  [string]$Servico='web'
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot\..\..").Path
$cfg=Join-Path $env:LOCALAPPDATA 'AIplane-test\local.env'
$base='http://127.0.0.1:18765'
function Invoke-LocalDocker {
  & docker @args
  if ($LASTEXITCODE -ne 0) { throw "Erro Docker em $($args[0])" }
}
Push-Location $root
try {
  if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT -or $env:BUILDX_BUILDER) {throw 'Use o Docker Desktop local sem substituir o destino.'}
  $endpoint=Invoke-LocalDocker context inspect --format '{{.Endpoints.docker.Host}}'
  if ($endpoint -notmatch '^npipe:////\./pipe/(docker_engine|dockerDesktopLinuxEngine)$') {throw 'Contexto Docker externo bloqueado.'}
  $keys='APP_SECRET','DB_PASS','LIVE_SECRET','FILES_PASS','MQ_PASS'
  foreach($key in ($keys + 'ORIGIN')) {
    if (Test-Path "Env:$key") {throw "Remova a variavel $key desta sessao para usar somente o local.env."}
  }
  if ($Acao -eq 'preparar' -and !(Test-Path -LiteralPath $cfg)) {
    $directory=Split-Path $cfg
    if ([IO.Path]::GetFullPath($directory).StartsWith("$root\",[StringComparison]::OrdinalIgnoreCase)) {
      throw 'Mantenha o local.env fora do repositorio.'
    }
    [void][IO.Directory]::CreateDirectory($directory)
    $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
    try {
      $lines=foreach ($key in $keys) {
        $bytes=New-Object byte[] 32
        $rng.GetBytes($bytes)
        "$key=$([BitConverter]::ToString($bytes).Replace('-',''))"
      }
      $content=[Text.Encoding]::ASCII.GetBytes((($lines + "ORIGIN=$base") -join "`n") + "`n")
      $file=[IO.File]::Open($cfg,[IO.FileMode]::CreateNew)
      try {$file.Write($content,0,$content.Length)} finally {$file.Dispose()}
    } finally {$rng.Dispose()}
  }
  if (!(Test-Path -LiteralPath $cfg)) {throw 'Falta o local.env privado. Execute local.ps1 preparar.'}
  $dc=@('compose','--env-file',$cfg,'-p','aiplane-check','-f',"$PSScriptRoot\compose-dv.yml",'-f',"$PSScriptRoot\dev-images.yml")
  $model=(Invoke-LocalDocker @dc config --format json | Out-String | ConvertFrom-Json)
  $port=$model.services.proxy.ports[0]
  if ($model.name -ne 'aiplane-check' -or $model.services.api.environment.WEB_URL -ne $base -or $port.host_ip -ne '127.0.0.1' -or $port.published -ne '18765') {throw 'Destino local invalido.'}
  if ($Acao -eq 'preparar') {
    Invoke-LocalDocker compose --env-file $cfg -p aiplane-local-build -f "$PSScriptRoot\build-local.yml" config --quiet
    Write-Output 'Configuracao local validada. Para o primeiro uso, execute local.ps1 compilar todos.'
    return
  }
  if ($Acao -eq 'status') {Invoke-LocalDocker @dc ps; return}
  if ($Acao -eq 'parar') {Invoke-LocalDocker @dc stop; return}
  if ($Acao -eq 'compilar') {
    [string[]]$apps=if ($Servico -eq 'todos') {@('api','web','admin','space','live')} else {@($Servico)}
    if ($Servico -eq 'todos') {
      Invoke-LocalDocker @dc pull --policy missing plane-db plane-redis plane-mq plane-files proxy
    }
    Invoke-LocalDocker compose --env-file $cfg -p aiplane-local-build -f "$PSScriptRoot\build-local.yml" build @apps
  }
  if ($Acao -ne 'testar') {
    foreach($app in 'web','admin','space','api','live'){
      $tag="aiplane/$($app):dev-local"
      if (!(Invoke-LocalDocker image ls -q $tag)) {throw "Falta $tag. Execute local.ps1 compilar todos."}
    }
    Invoke-LocalDocker @dc up -d --pull never
  }
  if (!(Invoke-LocalDocker @dc ps -q proxy)) {throw 'Execute iniciar antes de testar.'}
  $ok=$false
  for ($i=0; $i -lt 90; $i++) {
    try {
      $instance=Invoke-RestMethod "$base/api/instances/" -TimeoutSec 4 -MaximumRedirection 0
      if ($instance.config.enable_signup -eq $false -and $instance.config.is_smtp_configured -eq $false) {$ok=$true; break}
    } catch {}
    Start-Sleep -Seconds 2
  }
  if (!$ok) {throw 'API indisponivel ou cadastro/SMTP ativos.'}
  foreach ($path in '/','/god-mode/','/spaces/') {
    $r=Invoke-WebRequest "$base$path" -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 10
    if ($r.StatusCode -ne 200) {throw "Falha em $path"}
    Write-Output "$path $($r.StatusCode)"
  }
  if ($Acao -eq 'testar') {
    node "$PSScriptRoot\test-copy.cjs"
    if ($LASTEXITCODE) {throw 'Falha no teste da copia'}
    Invoke-LocalDocker @dc exec -T api python manage.py check
    Invoke-LocalDocker @dc exec -T api python manage.py migrate --check
    foreach ($test in 'check-local.py','test-dv.py') {
      Get-Content "$PSScriptRoot\$test" -Encoding UTF8 -Raw | docker @dc exec -T api python manage.py shell -c 'import sys; exec(sys.stdin.read())'
      if ($LASTEXITCODE) {throw "Falha em $test"}
    }
  }
  Write-Output "AIplane local pronto em $base"
} finally {Pop-Location}
