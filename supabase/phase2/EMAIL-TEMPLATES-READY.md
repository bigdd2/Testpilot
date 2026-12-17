# TestPilot email sender + templates — ready to apply

Status 2026-12-17 ~05:34 IST: app side done (6-digit code inside TestPilot for confirm + reset, no links, no provider name to students). Dashboard side pending destiny's Gmail App Password. Do not nag; it was an all-night session.

## Why reset link failed
Site URL in testpilot project (ref lxzivmzdnohjopenexrj) is `http://localhost:3000`, no Redirect URLs. Templates locked read-only until custom SMTP enabled. Custom SMTP currently off. Never touch cardioverse project.

## Destiny's decision
Use their Gmail to send, sender name **TestPilot** (not Supabase). Destiny creates Gmail App Password (2-Step Verification on, App passwords, name TestPilot, 16 chars) and enters it directly in Supabase SMTP settings — never in chat.

SMTP settings to enter:
- Host: smtp.gmail.com
- Port: 465
- Username: destiny's Gmail (osakhaikhainomwandestiny@gmail.com)
- Password: Gmail App Password (entered by destiny only)
- Sender name: TestPilot
- Sender email: same Gmail

## Templates to save after SMTP is on
Each must include `{{ .Token }}` so the 6-digit code appears. No confirmation/reset links.

Confirm signup — Subject: `Your TestPilot confirmation code`
Body: Welcome to TestPilot. Your confirmation code is {{ .Token }}. Enter it in TestPilot to confirm your account. If you did not create this account, ignore this email.

Reset password — Subject: `Your TestPilot password reset code`
Body: We received a request to reset your TestPilot password. Your reset code is {{ .Token }}. Enter it in TestPilot with your new password. If you did not request this, ignore this email.

Invite user — Subject: `You have been invited to TestPilot`
Body: You have been invited to TestPilot. Your code is {{ .Token }}. Enter it in TestPilot to continue. If you were not expecting this invite, ignore this email.

## After templates saved
1. Test forgot-password + new signup live: code arrives from TestPilot, code works in app.
2. Sign in as super_admin Gmail; app auto-seeds 20 courses / 129 questions / 20 exams if still 0.
3. Verify live counts read-only, report to destiny.
