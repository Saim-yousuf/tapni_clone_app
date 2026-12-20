# BarQody Draws — deployment and configuration

## Backend (`tapni_clone_backend`)

Draw routes mount at `/api/draws` in `src/server.js`. Production at `https://barqody-backend.vercel.app` must be redeployed from a commit that includes Draw routes before the mobile app works with the default API URL.

### Jobs (Node server only)

- `drawClaimJob` — expires unclaimed prizes and promotes backup winners hourly.
- `drawReminderJob` — sends FCM reminders ~24h and ~3h before `endsAt`.

Vercel serverless does not run long-lived intervals; run these jobs on a persistent Node host or wire them to your scheduler (e.g. cron hitting internal endpoints).

### Admin review

Reported draws: `GET /api/admin/draws/reported`, `POST /api/admin/draws/:id/stop`, `POST /api/admin/draws/:id/clear-reports` (admin JWT). There is no in-app admin UI in the Flutter client; use your existing admin panel or API tools.

### FCM

Win, result, and reminder pushes require Firebase Admin credentials (`FIREBASE_SERVICE_ACCOUNT_PATH` or `FIREBASE_SERVICE_ACCOUNT_JSON`).

## Flutter (`tapni_clone_app`)

Default API: `https://barqody-backend.vercel.app` (`lib/utils/api_endpoint.dart`).

Local / staging override:

```bash
flutter run --dart-define=BARQODY_API_URL=http://YOUR_LAN_IP:3000
```

Deep links:

- In-app QR: `barqody://draw/{drawId}` (handled in Scan and notification router).
- Share links: `https://barqody.com/draw/{drawId}` (requires your website to open the app or show a web landing page).

## External dependencies (not verifiable in repo alone)

1. **Production deploy** — client approval required before claiming live Draws API.
2. **barqody.com /draw/*** — web route and App Links / Universal Links configuration on your domain.
3. **FCM credentials** on the deployed backend.