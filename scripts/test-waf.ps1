<#
.SYNOPSIS
Low-volume, authorized BonTech WAF path-blocking test.
.DESCRIPTION
REPLAY SCRIPT: created from the observed curl.exe command. This file was not
the exact script executed in the 1 Dec 2026 lab (which used one curl.exe call).
Execute only against your own ALB / authorized test endpoint.
.EXAMPLE
.\test-waf.ps1 -AlbDnsName "YOUR-OWN-ALB-DNS" -Count 1
#>
param(
    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$AlbDnsName,

    [ValidateRange(1,5)]
    [int]$Count=1
)
$uri = "http://$AlbDnsName/api/status.json"
Write-Host "Authorized WAF test for $uri"
for ($i=1; $i -le $Count; $i++) {
    Write-Host "Request $i of $Count"
    & curl.exe -i --max-time 15 $uri
    if ($i -lt $Count) { Start-Sleep -Seconds 2 }
}
Write-Host "Inspect WAF sampling, CloudWatch metrics, alarm history and SNS email."
