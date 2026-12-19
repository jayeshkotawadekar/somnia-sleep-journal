# SOMNIA implementation status

## Delivered in this build
- Offline-capable PWA shell
- IndexedDB storage for sleep and nap sessions
- Main sleep calendar and duration calculations
- Diary notes
- Basic insights
- CSV and JSON backup import/export
- Supabase schema foundation and RLS starter policies

## Remaining before commercial launch
1. Supabase project setup, auth flows (password + OTP/magic link), and secure session handling.
2. Server-side Gumroad license verification and webhook processing.
3. Entitlement-aware feature gating for Lifetime and Premium.
4. Authenticated cloud sync API, per-record versioning, tombstones, idempotency and conflict-resolution UI.
5. Safe merge on first login/new device, including local unsynced records.
6. Owner-only admin authentication and dashboard.
7. Production backups, monitoring, rate limits, privacy policy, terms and data deletion workflow.
8. Automated tests, browser/device testing, accessibility and security review.
9. Production deployment and domain configuration.

## Important data-model note
The current local prototype stores date-time strings as local wall-clock values. Before cloud sync, convert these to UTC instants and store the originating IANA timezone separately. Never assume the browser's current timezone is the timezone in which a past sleep session occurred.
