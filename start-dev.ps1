param(
    [string]$Device = "chrome",
    [string]$ApiBaseUrl = ""
)

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackendDir = Join-Path $RootDir "backend"
$FrontendDir = Join-Path $RootDir "frontend\mobile"

if ([string]::IsNullOrWhiteSpace($ApiBaseUrl)) {
    if ($Device.ToLower() -eq "android") {
        $ApiBaseUrl = "http://10.0.2.2:3000/api"
    } else {
        $ApiBaseUrl = "http://localhost:3000/api"
    }
}

# 1. Preparar backend se necessário
$EnvFile = Join-Path $BackendDir ".env"
$EnvExample = Join-Path $BackendDir ".env.example"
if (-not (Test-Path $EnvFile) -and (Test-Path $EnvExample)) {
    Write-Host "[PrintMoney] A criar backend/.env a partir de .env.example..." -ForegroundColor Cyan
    Copy-Item $EnvExample $EnvFile
}

if (-not (Test-Path (Join-Path $BackendDir "node_modules"))) {
    Write-Host "[PrintMoney] A instalar dependências do backend..." -ForegroundColor Cyan
    Push-Location $BackendDir
    npm install
    Pop-Location
}

if (-not (Test-Path (Join-Path $BackendDir "prisma\dev.db"))) {
    Write-Host "[PrintMoney] A preparar base de dados SQLite (Prisma)..." -ForegroundColor Cyan
    Push-Location $BackendDir
    npm run prisma:generate
    npm run prisma:push
    Pop-Location
}

# 2. Iniciar backend em segundo plano
Write-Host "[PrintMoney] A iniciar backend em http://localhost:3000/api ..." -ForegroundColor Green
$BackendProcess = Start-Process -FilePath "npm.cmd" `
    -ArgumentList "run", "dev" `
    -WorkingDirectory $BackendDir `
    -PassThru `
    -NoNewWindow

try {
    Write-Host "[PrintMoney] A aguardar resposta do backend..." -ForegroundColor Cyan
    $ready = $false
    for ($i = 0; $i -lt 25; $i++) {
        if ($BackendProcess.HasExited) {
            throw "O backend terminou inesperadamente."
        }
        try {
            $res = Invoke-RestMethod -Uri "http://localhost:3000/api/health" -TimeoutSec 2
            if ($res.success -eq $true) {
                $ready = $true
                break
            }
        } catch {
            Start-Sleep -Seconds 1
        }
    }

    if ($ready) {
        Write-Host "[PrintMoney] Backend pronto!" -ForegroundColor Green
    } else {
        Write-Host "[PrintMoney] Aviso: backend ainda a iniciar; a abrir frontend..." -ForegroundColor Yellow
    }

    # 3. Iniciar frontend Flutter
    Write-Host "[PrintMoney] A iniciar Flutter em '$Device' (API_BASE_URL=$ApiBaseUrl)..." -ForegroundColor Green
    Push-Location $FrontendDir
    try {
        flutter run -d $Device "--dart-define=API_BASE_URL=$ApiBaseUrl"
    } finally {
        Pop-Location
    }
} finally {
    if ($BackendProcess -and -not $BackendProcess.HasExited) {
        Write-Host "`n[PrintMoney] A parar o backend..." -ForegroundColor Cyan
        taskkill /PID $BackendProcess.Id /T /F 2>$null | Out-Null
    }
}
