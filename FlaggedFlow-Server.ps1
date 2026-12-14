# FlaggedFlow local web server (PowerShell, no install needed).
# Serves index.html and config.js from this script's folder on http://localhost:8080/
# (the redirect URI registered in Entra) and opens the browser.
# Close this window, or press Ctrl+C, to stop.
param(
    [int]$Port = 8080,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$Host.UI.RawUI.WindowTitle = 'FlaggedFlow server'

function Stop-WithMessage([string]$Message) {
    Write-Host ""
    Write-Host $Message -ForegroundColor Red
    Read-Host "Press Enter to close" | Out-Null
    exit 1
}

$root = [IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path))
$sep  = [IO.Path]::DirectorySeparatorChar
$url  = "http://localhost:$Port/"

Write-Host "FlaggedFlow server" -ForegroundColor Cyan
Write-Host "------------------"
Write-Host "Serving: $root"

if (-not (Test-Path -LiteralPath (Join-Path $root 'index.html'))) {
    Stop-WithMessage "Couldn't find index.html. Put this script in the same folder as index.html and config.js."
}
$cfgPath = Join-Path $root 'config.js'
if (-not (Test-Path -LiteralPath $cfgPath)) {
    Write-Host "Warning: config.js is missing. The app will show 'Setup needed' until you add it." -ForegroundColor Yellow
} elseif ((Get-Content -LiteralPath $cfgPath -Raw) -match 'YOUR-(CLIENT|TENANT)-ID') {
    Write-Host "Warning: config.js still has placeholder IDs. Add your Entra client and tenant IDs." -ForegroundColor Yellow
}

# "localhost" prefix: only this computer can connect, and no admin rights are needed.
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
try {
    $listener.Start()
} catch {
    Write-Host ""
    Write-Host "Couldn't start on port $Port. FlaggedFlow may already be running; opening it in the browser." -ForegroundColor Yellow
    Write-Host "($($_.Exception.Message))"
    if (-not $NoBrowser) { Start-Process $url }
    Read-Host "Press Enter to close" | Out-Null
    exit 0
}

$types = @{
    '.html' = 'text/html; charset=utf-8'
    '.js'   = 'application/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.png'  = 'image/png'
    '.svg'  = 'image/svg+xml'
    '.ico'  = 'image/x-icon'
    '.webmanifest' = 'application/manifest+json'
}

Write-Host ""
Write-Host "FlaggedFlow is running at $url" -ForegroundColor Green
Write-Host "Leave this window open while you use it. Close it (or press Ctrl+C) to stop."
if (-not $NoBrowser) { Start-Process $url }

try {
    while ($listener.IsListening) {
        # Wait in short slices so Ctrl+C is noticed.
        $pending = $listener.GetContextAsync()
        while (-not $pending.AsyncWaitHandle.WaitOne(500)) { }
        $ctx = $pending.GetAwaiter().GetResult()
        $res = $ctx.Response
        try {
            $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
            if ($rel -eq '') { $rel = 'index.html' }
            $full = [IO.Path]::GetFullPath((Join-Path $root $rel))

            # Never serve anything outside this folder, or hidden files.
            $hidden  = @($rel -split '[\\/]' | Where-Object { $_.StartsWith('.') }).Count -gt 0
            $outside = -not $full.StartsWith($root + $sep, [StringComparison]::OrdinalIgnoreCase)

            if ($hidden -or $outside -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
                $res.StatusCode = 404
                $bytes = [Text.Encoding]::UTF8.GetBytes('Not found')
                $res.ContentType = 'text/plain; charset=utf-8'
            } else {
                $bytes = [IO.File]::ReadAllBytes($full)
                $ext = [IO.Path]::GetExtension($full).ToLowerInvariant()
                if ($types.ContainsKey($ext)) { $res.ContentType = $types[$ext] } else { $res.ContentType = 'application/octet-stream' }
            }
            # Always fetch the latest index.html / config.js after an update.
            $res.Headers['Cache-Control'] = 'no-store'
            $res.Headers['X-Content-Type-Options'] = 'nosniff'
            $res.ContentLength64 = $bytes.Length
            $res.OutputStream.Write($bytes, 0, $bytes.Length)
        } catch {
            try { $res.StatusCode = 500 } catch { }
        } finally {
            $res.Close()
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
    Write-Host "Stopped."
}
