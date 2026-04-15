# Test-NamingConvention.ps1
# Validates a proposed SharePoint site URL against governance naming rules
param([Parameter(Mandatory=$true)][string]$ProposedUrl, [string]$ConfigPath = ".\config\governance-config.json")

$config = (Get-Content $ConfigPath | ConvertFrom-Json).NamingRules
$url    = $ProposedUrl.ToLower().Trim()
$errors = @()

if ($config.PrefixRequired) {
    $hasPrefix = $false
    foreach ($prefix in $config.AllowedPrefixes) { if ($url.StartsWith($prefix)) { $hasPrefix = $true } }
    if (-not $hasPrefix) { $errors += "Must start with one of: $($config.AllowedPrefixes -join ', ')" }
}
if ($url.Length -gt $config.MaxLength)         { $errors += "Exceeds max length of $($config.MaxLength) characters" }
if ($url -match '[^a-z0-9\-]')                 { $errors += "Contains invalid characters. Use lowercase letters, numbers, hyphens only." }
if ($url -match '\s')                           { $errors += "Contains spaces. Use hyphens instead." }
if ($url -match '--')                           { $errors += "Contains consecutive hyphens." }

if ($errors.Count -eq 0) {
    Write-Host "PASS: '$ProposedUrl' complies with naming conventions." -ForegroundColor Green
} else {
    Write-Host "FAIL: '$ProposedUrl' violates naming conventions:" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
}
return ($errors.Count -eq 0)
