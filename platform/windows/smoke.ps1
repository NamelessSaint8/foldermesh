param([Parameter(Mandatory)][string]$Executable)

$ErrorActionPreference = 'Stop'
$env:FOLDERMESH_DATA_DIR = (New-Item -ItemType Directory (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid()))).FullName
$result = Join-Path $env:FOLDERMESH_DATA_DIR 'smoke.txt'
$process = Start-Process -FilePath (Resolve-Path -LiteralPath $Executable) -PassThru -WindowStyle Hidden
try {
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        $process.Refresh()
        if ($process.HasExited) { throw "Foldermesh exited before smoke verification ($($process.ExitCode))" }
        if (Test-Path -LiteralPath $result) {
            $actual = Get-Content -Raw -LiteralPath $result
            if ($actual -ne 'Foldermesh database reopened successfully') { throw $actual }
            Write-Output $actual
            exit 0
        }
        Start-Sleep -Seconds 1
    }
    throw 'Foldermesh never reported an embedded database smoke result'
} finally {
    if (!$process.HasExited) { Stop-Process -Id $process.Id }
}
