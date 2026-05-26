$ErrorActionPreference = "Stop"

function Fail($Message) {
    Write-Error $Message
    exit 1
}

$requiredFiles = @(
    "nginx_lb/nginx-lab.yml",
    "ceos_lb/ceos-lb-lab.yml",
    "nginx_apigw/apigw-lab.yml",
    "nginx_lb/nginx-lb.conf",
    "ceos_lb/nginx-lb.conf",
    "nginx_apigw/apigw.conf"
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file) -or (Get-Item $file).Length -eq 0) {
        Fail "$file is missing or empty"
    }
}

$latestMatches = Select-String -Path "nginx_lb/*", "ceos_lb/*", "nginx_apigw/*" -Pattern "image:\s+.*latest" -ErrorAction SilentlyContinue
if ($latestMatches) {
    $latestMatches | ForEach-Object { Write-Error $_.Line }
    Fail "floating latest image tags are not allowed"
}

if (Get-Command docker -ErrorAction SilentlyContinue) {
    docker run --rm `
        -v "${PWD}/nginx_lb/nginx-lb.conf:/etc/nginx/conf.d/default.conf:ro" `
        nginx:1.27-alpine nginx -t

    docker run --rm `
        -v "${PWD}/ceos_lb/nginx-lb.conf:/etc/nginx/conf.d/default.conf:ro" `
        nginx:1.27-alpine nginx -t

    docker run --rm `
        --add-host clab-nginx-apigw-user-api:127.0.0.1 `
        --add-host clab-nginx-apigw-product-api:127.0.0.1 `
        --add-host clab-nginx-apigw-order-api:127.0.0.1 `
        -v "${PWD}/nginx_apigw/apigw.conf:/etc/nginx/conf.d/default.conf:ro" `
        nginx:1.27-alpine nginx -t
} else {
    Write-Warning "docker not found; skipped nginx -t checks"
}

Write-Host "Validation passed"
