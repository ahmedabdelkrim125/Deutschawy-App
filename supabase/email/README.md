# Deutschawy — Supabase email templates

Branded OTP emails (animated hero, 6-digit code, no links) for:

| Supabase template | File | Used when |
|---|---|---|
| Confirm signup | `templates/confirmation.html` | new account |
| Reset password | `templates/recovery.html` | forgot password |
| Magic link | `templates/magic_link.html` | email login code |

The emails only contain `{{ .Token }}` and `{{ .Email }}`, so there is no link and
no `localhost:3000`. The app already verifies the 6-digit code with `verifyOTP`.

## Apply with one command
```powershell
cd supabase\email
$env:SUPABASE_ACCESS_TOKEN = "sbp_xxxxxxxx"   # Dashboard > Account > Access Tokens
.\apply-email-templates.ps1 -DryRun           # preview
.\apply-email-templates.ps1                   # apply
```

## Images
`hero.gif` and `logo.png` (in `assets/`) must be reachable over public https.
Default: GitHub raw of this branch, so **push first**. For production, upload both to a
public Supabase Storage bucket and pass
`-AssetBase https://<ref>.supabase.co/storage/v1/object/public/<bucket>`.

## Manual alternative
Dashboard > Authentication > Email Templates: paste each HTML (replace
`__ASSET_BASE__` with the assets URL). Dashboard > Authentication > URL Configuration:
set Site URL to `io.deutschawy.app://login-callback/`.
