# PowerShell startup script for D-Shirts application

Write-Host "Starting D-Shirts Development Servers..." -ForegroundColor Green
Write-Host ""

$phpExe = $null
$wampPhpRoot = "C:\wamp64\bin\php"
if (Test-Path $wampPhpRoot) {
    $php82 = Get-ChildItem $wampPhpRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "php8.2.*" } |
        Sort-Object Name -Descending |
        Select-Object -First 1

    if ($php82) {
        $candidate = Join-Path $php82.FullName "php.exe"
        if (Test-Path $candidate) {
            $phpExe = $candidate
        }
    }
}

if (-not $phpExe) {
    $phpExe = "php"
}

$npxExe = $null
$npxCmd = Get-Command "npx.cmd" -ErrorAction SilentlyContinue
if ($npxCmd) {
    $npxExe = $npxCmd.Source
} else {
    $npxExe = "npx"
}

# Start Laravel server in the background
Write-Host "Starting Laravel server on http://127.0.0.1:8000" -ForegroundColor Yellow
Start-Process -WorkingDirectory $PSScriptRoot -FilePath $phpExe -ArgumentList "artisan", "serve", "--host=127.0.0.1", "--port=8000" -RedirectStandardOutput "laravel.out.log" -RedirectStandardError "laravel.err.log"

# Wait a moment for Laravel to start
Start-Sleep -Seconds 3

# Start Vite dev server in the background
Write-Host "Starting Vite dev server" -ForegroundColor Yellow
Start-Process -WorkingDirectory $PSScriptRoot -FilePath $npxExe -ArgumentList "vite", "--host", "127.0.0.1", "--port", "5173" -RedirectStandardOutput "vite.out.log" -RedirectStandardError "vite.err.log"

# Ensure Laravel can resolve Vite assets during local dev (fallback if the Vite plugin doesn't create it).
$hotFile = Join-Path $PSScriptRoot "public\\hot"
if (-not (Test-Path $hotFile)) {
    Set-Content -Path $hotFile -Value "http://127.0.0.1:5173"
}

Write-Host ""
Write-Host "Servers started successfully!" -ForegroundColor Green
Write-Host "Laravel: http://127.0.0.1:8000" -ForegroundColor Cyan
Write-Host "Vite: Check vite.log for network address" -ForegroundColor Cyan
Write-Host ""
Write-Host "Logs are being written to laravel.out.log/laravel.err.log and vite.out.log/vite.err.log" -ForegroundColor White
Write-Host ""
Write-Host "To stop servers, close this window or press Ctrl+C" -ForegroundColor Magenta
Write-Host ""

# Wait for user input to stop
Write-Host "Press any key to stop servers..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
