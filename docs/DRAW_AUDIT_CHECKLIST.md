# BarQody Draws — audit checklist (vs PDF)

**Last updated:** 2025-12-20 (post i18n, admin UI, universal links pass)  
**Verification:** Source review + `flutter test` (draw_* tests) + `flutter gen-l10n`; no device E2E; production API not redeployed in this session.

## Summary

| Verdict | Count | Notes |
|---------|------:|-------|
| **PASS** | **59** | Implementation present and wired in repo |
| **PARTIAL** | **2** | External hosting / deploy |
| **FAIL** | **1** | Production API still 404 without deploy |

---

## Requirement status

| ID | Status | Verification |
|----|--------|--------------|
| R-INT-01..05 | **PASS** | Grow, Explore, profile, notifications, My Draws |
| R-CORE-01..04 | **PASS** | Create, share, join, winners + FCM |
| R-TYPE-01..09 | **PASS** | Types, specialty flows, name picker persisted |
| R-BIZ-01..10 | **PASS** | Hub, create, detail, poster, backup |
| R-USER-01..06 | **PASS** | Landing, joined, win, My Draws, report |
| R-NAV-02 | **PASS** | `NotificationRouter` → draw |
| R-NAV-01 | **PARTIAL** | App: `app_links`, manifest, entitlements, `DrawLinkService`. **Server:** `.well-known/assetlinks.json` + AASA on `barqody.com` not in repo — verified links need DNS/hosting. |
| R-COND-01..04 | **PASS** | Order, bill, stamp, city audience |
| R-DESIGN-01 | **PASS** | Countdown, vote %, photo grid, progress (PDF-aligned UI) |
| R-ADMIN-01 | **PASS** | Settings → Admin console → login → reported draws → stop / clear reports (`/api/admin/draws/*`) |
| R-NOTIF-01 | **PASS** | Win, result, reminder FCM + jobs (Node host for cron on Vercel) |
| R-I18N-01 | **PASS** | Draw strings in `app_en.arb` + keys synced to all `app_*.arb`; UI uses `context.l10n`. Non-English locales may show English for new keys until translated (existing architecture). |
| R-TRUST-01..08 | **PASS** | Phone, random, backup job, report UI, purchase region, etc. |
| R-PHASE-1..3 | **PASS** | See type/core/trust rows |
| R-BUG-01..03,05..09 | **PASS** | Guards, vote create, join rules, stats, share URLs, explore error |
| R-BUG-04 | **FAIL** | `https://barqody-backend.vercel.app/api/draws/*` → **404** until backend with Draws is deployed (user approval). Local/`BARQODY_API_URL` works. |
| R-BUG-07 | **PASS** | `DrawDeepLink.webUrl` (hosting for HTTPS is R-NAV-01 partial) |
| R-BUG-08 | **PASS** | Winners field `setState` on create |

---

## Tests run

```text
flutter test test/draw_deep_link_test.dart test/draw_link_service_test.dart test/draw_winner_pool_test.dart
→ 6 passed
```

---

## External dependencies (not claimed complete without these)

1. **Backend deploy** — Push merged `tapni_clone_backend` (Draw routes) to Vercel/production.
2. **Universal link verification** — Host `assetlinks.json` / `apple-app-site-association` for `barqody.com` (see `docs/universal-links-draw.md`).
3. **FCM credentials** on deployed backend.
4. **Optional:** Professional translation pass for new `draws*` keys in non-`en` ARBs (keys present; many values still English copy from template sync).