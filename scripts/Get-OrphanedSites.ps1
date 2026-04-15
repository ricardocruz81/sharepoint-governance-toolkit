# Get-OrphanedSites.ps1
# Reports on SharePoint sites with no activity in the last N days
# Usage: .\Get-OrphanedSites.ps1 -AdminUrl "https://yourtenant-admin.sharepoint.com" -InactiveDays 90

param(
    [Parameter(Mandatory=$true)]  [string]$AdminUrl,
    [Parameter(Mandatory=$false)] [int]$InactiveDays = 90,
    [Parameter(Mandatory=$false)] [string]$OutputCsv = ".\orphaned-sites-$(Get-Date -Format 'yyyyMMdd').csv"
)

Connect-PnPOnline -Url $AdminUrl -Interactive

$cutoffDate = (Get-Date).AddDays(-$InactiveDays)
Write-Host "Finding sites with no activity since: $($cutoffDate.ToString('yyyy-MM-dd'))" -ForegroundColor Cyan

$allSites = Get-PnPTenantSite -IncludeOneDriveSites:$false | Where-Object {
    $_.Template -notmatch "REDIRECT" -and
    $_.Url -notmatch "-my\.sharepoint\.com"
}

$report = @()
foreach ($site in $allSites) {
    $lastActivity = $site.LastContentModifiedDate

    if ($null -eq $lastActivity -or $lastActivity -lt $cutoffDate) {
        $ownerCount = 0
        try {
            $owners = Get-PnPSiteCollectionAdmin -Connection (Connect-PnPOnline -Url $site.Url -Interactive -ReturnConnection)
            $ownerCount = $owners.Count
        } catch {}

        $report += [PSCustomObject]@{
            SiteUrl           = $site.Url
            Title             = $site.Title
            Template          = $site.Template
            StorageUsedMB     = [math]::Round($site.StorageUsageCurrent, 1)
            LastActivity      = if ($lastActivity) { $lastActivity.ToString("yyyy-MM-dd") } else { "Never" }
            DaysSinceActivity = if ($lastActivity) { [int]((Get-Date) - $lastActivity).TotalDays } else { 9999 }
            OwnerCount        = $ownerCount
            Status            = if ($ownerCount -eq 0) { "ORPHANED - No Owners" } elseif ($ownerCount -eq 1) { "WARNING - Single Owner" } else { "INACTIVE" }
        }
    }
}

$report | Sort-Object DaysSinceActivity -Descending | Export-Csv $OutputCsv -NoTypeInformation
Write-Host "Found $($report.Count) inactive/orphaned sites. Exported to: $OutputCsv" -ForegroundColor Yellow
$report | Format-Table SiteUrl, LastActivity, DaysSinceActivity, OwnerCount, Status -AutoSize
Disconnect-PnPOnline
