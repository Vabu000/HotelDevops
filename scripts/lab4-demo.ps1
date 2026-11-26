# DVO-L4-3C8B52
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$chartPath = Join-Path $repositoryRoot 'helm\hotel-platform'
$reportDirectory = Join-Path $repositoryRoot 'reports'
$reportPath = Join-Path $reportDirectory 'lab4-demo.txt'
$namespace = 'hotel-helm-lab'
$release = 'hotel-platform'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

function Invoke-RequiredCommand {
    param([string] $File, [string[]] $Arguments = @())
    & $File @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$File $($Arguments -join ' ') failed with exit code $LASTEXITCODE."
    }
}

New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null
[System.IO.File]::WriteAllText($reportPath, "# DVO-L4-3C8B52`n", $utf8NoBom)
Start-Transcript -Path $reportPath -Append | Out-Null

try {
    Push-Location $repositoryRoot
    try {
        Invoke-RequiredCommand -File 'helm' -Arguments @('version', '--short')
        Invoke-RequiredCommand -File 'helm' -Arguments @('lint', $chartPath)

        Invoke-RequiredCommand -File 'helm' -Arguments @(
            'template', $release, $chartPath, '--namespace', $namespace,
            '--values', (Join-Path $chartPath 'values\dev.yaml')
        )
        Invoke-RequiredCommand -File 'helm' -Arguments @(
            'template', $release, $chartPath, '--namespace', $namespace,
            '--values', (Join-Path $chartPath 'values\prod.yaml')
        )

        Invoke-RequiredCommand -File 'helm' -Arguments @(
            'install', $release, $chartPath, '--namespace', $namespace,
            '--create-namespace', '--values', (Join-Path $chartPath 'values\dev.yaml'), '--wait', '--timeout', '5m'
        )
        Invoke-RequiredCommand -File 'helm' -Arguments @('list', '--namespace', $namespace)
        Invoke-RequiredCommand -File 'helm' -Arguments @('get', 'values', $release, '--namespace', $namespace, '--all')
        Invoke-RequiredCommand -File 'kubectl' -Arguments @('get', 'secrets', '--namespace', $namespace, '-l', "owner=helm,name=$release")

        Invoke-RequiredCommand -File 'helm' -Arguments @(
            'upgrade', $release, $chartPath, '--namespace', $namespace,
            '--values', (Join-Path $chartPath 'values\dev.yaml'), '--set', 'global.imageTag=1.1.0', '--wait', '--timeout', '5m'
        )
        Invoke-RequiredCommand -File 'helm' -Arguments @(
            'upgrade', $release, $chartPath, '--namespace', $namespace,
            '--values', (Join-Path $chartPath 'values\prod.yaml'), '--wait', '--timeout', '5m'
        )
        Invoke-RequiredCommand -File 'helm' -Arguments @('history', $release, '--namespace', $namespace)
        Invoke-RequiredCommand -File 'helm' -Arguments @('test', $release, '--namespace', $namespace, '--logs')
        Invoke-RequiredCommand -File 'helm' -Arguments @('rollback', $release, '2', '--namespace', $namespace, '--wait', '--timeout', '5m')
        Invoke-RequiredCommand -File 'helm' -Arguments @('history', $release, '--namespace', $namespace)
        Invoke-RequiredCommand -File 'helm' -Arguments @('uninstall', $release, '--namespace', $namespace, '--wait')
        Invoke-RequiredCommand -File 'kubectl' -Arguments @('get', 'all', '--namespace', $namespace)
        Write-Output "The full output is saved in $reportPath"
    }
    finally {
        Pop-Location
    }
}
finally {
    Stop-Transcript | Out-Null
    $transcript = [System.IO.File]::ReadAllText($reportPath).Replace("`r`n", "`n")
    [System.IO.File]::WriteAllText($reportPath, $transcript, $utf8NoBom)
}
