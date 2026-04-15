# SharePoint Governance Toolkit

## Overview
A PnP PowerShell toolkit to enforce SharePoint Online governance: standardised site provisioning, naming convention validation, ownership enforcement, and storage quota monitoring.

## Features
- Site request form (SharePoint list based)
- Automated provisioning from approved templates
- Naming convention validator (blocks non-compliant URLs)
- Every site must have 2+ owners (auto-alerts on single-owner sites)
- Orphaned site detection (no activity in 90 days)
- Storage quota dashboards
- External sharing audit

## Project Structure
```
04-sharepoint-governance-toolkit/
├── scripts/
│   ├── New-GovernedSite.ps1           # Provision a site from a request
│   ├── Test-NamingConvention.ps1      # Validate site URL/name
│   ├── Get-OrphanedSites.ps1         # Find sites with no activity
│   ├── Get-SingleOwnerSites.ps1      # Find sites missing a second owner
│   ├── Get-ExternalSharingReport.ps1 # Report on externally shared content
│   └── Set-SiteTemplate.ps1         # Apply governance template to site
├── templates/
│   ├── team-site-template.xml         # Standard team site
│   ├── project-site-template.xml      # Project site
│   └── comms-site-template.xml        # Communication site
├── config/
│   └── governance-config.json         # Naming rules, quotas, policies
└── docs/
    ├── governance-policy.md           # Written governance policy
    └── site-request-process.md       # How to request a new site
```

## Naming Convention Rules (governance-config.json)
```json
{
  "NamingRules": {
    "PrefixRequired": true,
    "AllowedPrefixes": ["team-", "proj-", "dept-", "hub-"],
    "MaxLength": 50,
    "NoSpecialChars": true,
    "NoBlanks": true,
    "Examples": ["team-finance-reporting", "proj-crm-2024", "dept-hr"]
  }
}
```

## Quick Start
```powershell
# Validate a proposed site URL before creation
.\scripts\Test-NamingConvention.ps1 -ProposedUrl "team-finance-reporting"

# Provision a governed site
.\scripts\New-GovernedSite.ps1 -SiteType "TeamSite" -Name "Finance Reporting" -Owner "admin@company.com"

# Run governance health report
.\scripts\Get-OrphanedSites.ps1 | Export-Csv governance-report.csv
```

## License
MIT
