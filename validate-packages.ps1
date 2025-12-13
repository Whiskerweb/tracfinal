$packages = @(
    "package.json",
    "apps/web/package.json",
    "packages/analytics/package.json",
    "packages/cli/package.json",
    "packages/email/package.json",
    "packages/embeds/core/package.json",
    "packages/embeds/react/package.json",
    "packages/hubspot-app/package.json",
    "packages/prisma/package.json",
    "packages/stripe-app/package.json",
    "packages/tailwind-config/package.json",
    "packages/tsconfig/package.json",
    "packages/ui/package.json",
    "packages/utils/package.json"
)

foreach ($pkg in $packages) {
    $path = Join-Path $PSScriptRoot $pkg
    Write-Host "Checking: $pkg" -ForegroundColor Cyan
    
    if (-not (Test-Path $path)) {
        Write-Host "  MISSING FILE!" -ForegroundColor Red
        continue
    }
    
    $content = Get-Content $path -Raw -ErrorAction SilentlyContinue
    $size = (Get-Item $path).Length
    
    Write-Host "  Size: $size bytes"
    
    if ($size -eq 0) {
        Write-Host "  EMPTY FILE!" -ForegroundColor Red
        continue
    }
    
    if ($content.Length -lt 5) {
        Write-Host "  TOO SMALL!" -ForegroundColor Red
        continue
    }
    
    try {
        $null = $content | ConvertFrom-Json
        Write-Host "  Valid JSON" -ForegroundColor Green
    } catch {
        Write-Host "  INVALID JSON: $_" -ForegroundColor Red
    }
}
