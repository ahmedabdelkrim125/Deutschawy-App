<#
  Applies the Deutschawy email templates and fixes the Site URL on Supabase.

  1. Create a token:  Supabase Dashboard > Account > Access Tokens > Generate (sbp_...)
  2. Run (PowerShell, from this folder):
       $env:SUPABASE_ACCESS_TOKEN = "sbp_xxxxxxxx"
       .\apply-email-templates.ps1 -DryRun     # preview only, changes nothing
       .\apply-email-templates.ps1             # apply for real

  What it changes on the project:
    - site_url         -> io.deutschawy.app://login-callback/   (was localhost:3000)
    - uri_allow_list   -> keeps your entries, removes localhost:3000, adds the app deep link
    - mailer_otp_length-> 6  (the app expects 6 digits)
    - Email subjects + HTML for: Confirm signup, Reset password, Magic link / login code
#>
param(
  [string]$ProjectRef  = "igubjjprwhtbprhmjrhg",
  [string]$AccessToken = $env:SUPABASE_ACCESS_TOKEN,
  # Where hero.gif and logo.png are served from. Must be a public https URL.
  [string]$AssetBase   = "https://raw.githubusercontent.com/ahmedabdelkrim125/Deutschawy-App/feat/main-home/supabase/email/assets",
  [string]$RedirectUrl = "io.deutschawy.app://login-callback/",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if ([string]::IsNullOrWhiteSpace($AccessToken)) {
  Write-Host "Missing access token. Set it first:" -ForegroundColor Red
  Write-Host '  $env:SUPABASE_ACCESS_TOKEN = "sbp_xxxxxxxx"'
  exit 1
}

$api = "https://api.supabase.com/v1/projects/$ProjectRef/config/auth"
$headers = @{ Authorization = "Bearer $AccessToken" }

function Read-Template([string]$name) {
  $path = Join-Path $PSScriptRoot "templates\$name.html"
  if (-not (Test-Path $path)) { throw "Template not found: $path" }
  $html = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
  return $html.Replace("__ASSET_BASE__", $AssetBase.TrimEnd("/"))
}

Write-Host "Reading current auth config..." -ForegroundColor Cyan
$current = Invoke-RestMethod -Method Get -Uri $api -Headers $headers
Write-Host ("  site_url now      : {0}" -f $current.site_url)
Write-Host ("  uri_allow_list now: {0}" -f $current.uri_allow_list)

# Keep the existing redirect URLs, drop localhost:3000, add the app deep link.
$allow = @()
if ($current.uri_allow_list) {
  $allow = $current.uri_allow_list -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
}
$allow = @($allow | Where-Object { $_ -notmatch "^https?://localhost:3000" })
foreach ($entry in @($RedirectUrl, ($RedirectUrl.TrimEnd("/") + "/**"))) {
  if ($allow -notcontains $entry) { $allow += $entry }
}

$body = [ordered]@{
  site_url                              = $RedirectUrl
  uri_allow_list                        = ($allow -join ",")
  mailer_otp_length                     = 6
  mailer_subjects_confirmation          = "كود تفعيل حسابك في Deutschawy"
  mailer_templates_confirmation_content = (Read-Template "confirmation")
  mailer_subjects_recovery              = "كود استعادة كلمة السر — Deutschawy"
  mailer_templates_recovery_content     = (Read-Template "recovery")
  mailer_subjects_magic_link            = "كود تسجيل الدخول — Deutschawy"
  mailer_templates_magic_link_content   = (Read-Template "magic_link")
}

Write-Host ""
Write-Host "Will apply:" -ForegroundColor Cyan
Write-Host ("  site_url      : {0}" -f $body.site_url)
Write-Host ("  uri_allow_list: {0}" -f $body.uri_allow_list)
Write-Host ("  assets served from: {0}" -f $AssetBase)
Write-Host "  templates     : confirmation, recovery, magic_link"

if ($DryRun) {
  Write-Host ""
  Write-Host "Dry run only - nothing was changed." -ForegroundColor Yellow
  exit 0
}

try {
  $json  = $body | ConvertTo-Json -Depth 5 -Compress
  $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
  $result = Invoke-RestMethod -Method Patch -Uri $api -Headers $headers `
    -ContentType "application/json; charset=utf-8" -Body $bytes
  Write-Host ""
  Write-Host "Done." -ForegroundColor Green
  Write-Host ("  site_url      : {0}" -f $result.site_url)
  Write-Host ("  uri_allow_list: {0}" -f $result.uri_allow_list)
} catch {
  Write-Host "Request failed:" -ForegroundColor Red
  if ($_.ErrorDetails -and $_.ErrorDetails.Message) { Write-Host $_.ErrorDetails.Message } else { Write-Host $_.Exception.Message }
  exit 1
}
