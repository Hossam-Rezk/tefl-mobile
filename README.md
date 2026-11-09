# TEFL (طفل)

A bilingual (Arabic-first) mobile app that accompanies mothers in Cairo from pregnancy until their child starts school. Graduation project, Sadat Academy for Management Sciences, 2026/2027.

Built with **Flutter** and **Supabase** (PostgreSQL, Auth, Storage, Row Level Security, pg_cron).

## Features in this MVP

| Area | What works | Requirements |
|---|---|---|
| Onboarding | Language choice, sign up with privacy consent, email code verification, sign in, guest browsing | FR-01, NFR-06, NFR-08 |
| Children | Add a pregnancy (by week or due date) or a child, several at once, edit, delete, "Has your baby arrived?" prompt | FR-02, FR-03 |
| Personalized home | Calculated stage, articles, 3 daily tips, stage products with lowest price, offline fallback | FR-04 to FR-09, FR-19, FR-23 |
| Articles | Category filter, reader with source, review status and medical disclaimer | NFR-04 |
| Directory | Doctors, hospitals, nurseries and schools, filter by type, area and text, stage-aware results, list and map, call, directions | FR-10 to FR-15 |
| Compare | Up to 3 nurseries or schools side by side | FR-16 to FR-18 |
| Product guide | Stage and category filters, prices per store, stock, "last updated", links to the store | FR-19 to FR-21, NFR-05 |
| Saved | Articles, providers and products | FR-22 |
| Profile | Personal data, home area, language, in-app notifications, data export, account deletion | FR-01, NFR-06 |
| Stage transitions | Daily `pg_cron` job detects stage changes and writes an in-app notification | FR-23 |

## Install the APK

Download `tefl-v1.0.0.apk` from the repository's **Releases** page, open it on an Android 8.0+ phone, and allow installation from this source. The APK uses the debug signing key, so it is for testing, not for Google Play.

## Run from source

Requires Flutter 3.47 or newer and Android SDK 36.

```bash
flutter pub get
flutter run
```

The app connects to the hosted project by default. To use a different Supabase project:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR-REF.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

Only the public anon key is in the app. All access control is enforced by Row Level Security.

## Set up your own backend

1. Create a Supabase project.
2. Run the files in `supabase/migrations/` in name order in the SQL Editor (or use `supabase db push`).
3. Run `supabase/seed/01_catalog.sql`, then `supabase/seed/02_content.sql`.
4. Set up email codes for sign-up:
   - In **Authentication > Email Templates > Confirm signup**, put `{{ .Token }}` in the message so the email contains the code.
   - Keep **Confirm email** on. The app then asks for the code after sign-up.
   - Add a custom SMTP provider under **Authentication > SMTP Settings**. Supabase's built-in mailer is limited to a few emails per hour and only delivers to members of your Supabase organization.
5. To make an admin, set `profiles.role = 'admin'` for that user in the Table Editor.

## Project structure

```
lib/
  core/       Supabase client, secure session storage, cache, theme, localization
  shared/     models, shared providers, widgets
  features/   auth, onboarding, feed, articles, directory, compare, products, favorites, profile
supabase/
  migrations/ schema, RLS, stage engine, get_feed, search_directory, scheduler
  seed/       real catalog data and educational content
```

## Where the data comes from

Collected in November 2026 from public pages. Every product link and image was checked at collection time, except stores that block automated checks (Tdawi).

- **Doctors:** public [Vezeeta](https://www.vezeeta.com) listings (name, title, area, listed fee, rating, photo, profile link). Clinic phone numbers are not public on Vezeeta, so the app links to the profile for booking.
- **Hospitals:** the [UK government list of medical facilities in Egypt](https://www.gov.uk/government/publications/egypt-list-of-medical-facilities-practitioners/egypt-doctors-and-medical-facilities) and the hospitals' own or affiliated pages.
- **Schools and nurseries:** school directories (doris.school, Edarabia, Kidzapp) and official sites. Fees are directory figures and are labeled as such in the app.
- **Products and prices:** Amazon.eg, noon (through Pricena), IKEA Egypt and Tdawi, in EGP. Images are loaded from the stores.
- **Articles and tips:** summarized from NHS, WHO and CDC pages, each linked in the app.

Prices and listings change. Each offer shows its "last updated" date, and offers older than 90 days are flagged.

## Known limitations

| Item | Status |
|---|---|
| Medical review (NFR-04) | `reviewed_by` is empty for all content, and the app says so. A qualified doctor must review articles before public release. |
| Map provider | Uses OpenStreetMap through `flutter_map` because no Google Maps API key is configured. |
| Provider locations | Rows marked approximate use the street or area center. Their pins are fanned out on the map, and "Directions" searches by address. |
| Push notifications | Stage changes are delivered in-app. FCM needs a Firebase project; `device_tokens` is ready for it. |
| Admin dashboard (FR-24) | Not built. Admins use the Supabase Table Editor, as the ERD document allows for the first version. Admin RLS policies are in place. |
| Phone OTP and password reset | Not included. Password reset needs a deep link and a redirect URL configured in Supabase Auth. |
| Admin 2FA, CSV import, statistics | Not included in this MVP. |
| Images | Seeded catalog rows store the source image URL. `image_path` also accepts a path in the `content-images` Storage bucket. |
