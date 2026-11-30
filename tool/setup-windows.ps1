[CmdletBinding()]
param(
    [string]$ToolsRoot = 'C:\ManticoraTools',
    [string]$CacheDirectory = '',
    [switch]$InstallBuildTools
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$manifest = Get-Content (Join-Path $PSScriptRoot 'windows-toolchain.json') -Raw | ConvertFrom-Json
New-Item -ItemType Directory -Force -Path $ToolsRoot | Out-Null
$log = Join-Path $ToolsRoot 'setup.log'
Start-Transcript -Path $log -Append
try {
    function Get-VerifiedAsset($Asset) {
        $destination = Join-Path $ToolsRoot $Asset.file
        if (-not (Test-Path $destination)) {
            $cached = if ($CacheDirectory) { Join-Path $CacheDirectory $Asset.file } else { '' }
            if ($cached -and (Test-Path $cached)) { Copy-Item $cached $destination }
            else { Invoke-WebRequest -UseBasicParsing $Asset.url -OutFile "$destination.download"; Move-Item "$destination.download" $destination }
        }
        $actual = (Get-FileHash -Algorithm SHA256 $destination).Hash.ToLowerInvariant()
        if ($actual -ne $Asset.sha256) { throw "Hash incorrecto: $destination. Se conserva para inspeccion; no se ejecutara." }
        return $destination
    }
    $git = Join-Path $ToolsRoot 'mingit'
    if (-not (Test-Path (Join-Path $git 'cmd\git.exe'))) {
        Expand-Archive (Get-VerifiedAsset $manifest.git) -DestinationPath $git
    }
    $flutter = Join-Path $ToolsRoot 'flutter'
    if (-not (Test-Path (Join-Path $flutter 'bin\flutter.bat'))) {
        Expand-Archive (Get-VerifiedAsset $manifest.flutter) -DestinationPath $ToolsRoot
    }
    $paths = @((Join-Path $git 'cmd'), (Join-Path $flutter 'bin'))
    $env:Path = ($paths + $env:Path) -join ';'
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $newPath = ($paths + ($userPath -split ';') | Where-Object { $_ } | Select-Object -Unique) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    $installed = (& flutter --version --machine | Out-String | ConvertFrom-Json).frameworkVersion
    if ($LASTEXITCODE -ne 0 -or $installed -ne $manifest.flutter.version) { throw "Version Flutter inesperada: $installed" }
    if ($InstallBuildTools) {
        $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
        if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            throw 'Ejecuta PowerShell como administrador para instalar Build Tools.'
        }
        $installer = Get-VerifiedAsset $manifest.visualStudio
        $signature = Get-AuthenticodeSignature $installer
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Microsoft Corporation') {
            throw 'No se pudo validar la firma Microsoft del instalador.'
        }
        $process = Start-Process $installer -Wait -PassThru -ArgumentList @('--quiet', '--wait', '--norestart', '--nocache', '--add', 'Microsoft.VisualStudio.Workload.VCTools', '--includeRecommended')
        if ($process.ExitCode -notin @(0, 3010)) { throw "Build Tools fallo: $($process.ExitCode). Revisar logs dd_* en TEMP." }
        if ($process.ExitCode -eq 3010) { Write-Host 'Build Tools requiere reiniciar Windows.' }
    }
    & flutter doctor -v
    if ($LASTEXITCODE -ne 0) { throw 'flutter doctor termino con error.' }
    Write-Host 'SDK preparado. Revisar los diagnosticos de Windows antes de compilar.'
} finally { Stop-Transcript }
