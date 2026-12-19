# SOMNIA — Your Personal Sleep Journal

This is the first coded deliverable: an offline-first, installable PWA prototype based on the existing sleep-journal project.

## Included now
- Calendar-based main sleep tracking
- Separate nap sessions
- Sleep goal and basic weekly/monthly insights
- Sleep diary notes
- IndexedDB local persistence
- Offline app shell via service worker
- CSV export/import
- JSON backup export/import
- Light/dark theme
- Supabase production schema foundation with row-level security policies

## Not connected yet
This build is not yet a commercial multi-user cloud product. It does not currently include:
- Supabase Auth UI or cloud synchronisation
- Cross-device merge/conflict resolution
- Gumroad purchase/license verification
- Premium entitlement enforcement
- Owner-only admin dashboard
- Production email delivery, deployment, domain or payment configuration

Those features require your Supabase/Gumroad project credentials and server-side deployment configuration. Do not put private keys in `public/`.

## Run locally
Because service workers require localhost or HTTPS, use a local static server. For example:
1. Install Node.js.
2. From this folder run `npx serve public`.
3. Open the local URL printed by the command.
4. On a supported browser, use the browser's install/add-to-home-screen option.

You can also deploy the `public` folder to a static HTTPS host for preview. IndexedDB data remains browser/device-local.

## CSV format
Exported columns: `id,kind,startAt,endAt,quality,note,updatedAt`.
`kind` is `sleep` or `nap`. Datetimes are local ISO-like values (`YYYY-MM-DDTHH:mm`).

## Database
`supabase/schema.sql` is a starter schema. Review and test it in a non-production Supabase project before applying it to a live database. It is not a complete production migration.
