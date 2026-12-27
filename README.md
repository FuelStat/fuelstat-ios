# Fuelstat iOS

Native iOS application for Fuelstat.

Fuelstat is an open-source vehicle tracking and
expense management platform.

## Features

- Vehicle management
- Fuel and charging entries
- Expense tracking
- Consumption statistics
- Cost analysis
- Service and maintenance history
- Nearby fuel stations

## Requirements

- iOS 27 or later (#59)
- Xcode 27 (Swift 6.4)
- Swift
- Fuelstat API account

## Backend

The application uses the Fuelstat REST API.

Backend repository:
https://github.com/FuelStat/fuelstat

## Development

### Current state (0.2.2)

Version 0.2.2 follows 0.2.1 and 0.2.0
([0.2.0 – Foundation](https://github.com/FuelStat/fuelstat-ios/milestone/1):
sign-in and account are complete). It also ships much of
[0.3.0 – Capture](https://github.com/FuelStat/fuelstat-ios/milestone/2) and
[0.4.0](https://github.com/FuelStat/fuelstat-ios/milestone/3) (Statistik,
charging stations, vehicle master data, onboarding, CSV export, archived
vehicles, mail links); those milestones stay open until they are complete.
It still runs only from Xcode on your own device (free developer account,
valid 7 days); there is no TestFlight or App Store build. Developed against
Fuelstat server 0.13.0. It needs 0.12.0 or later for fuel grades and the
entry list and 0.12.1 for device sessions and the minimum app version
(FuelStat/fuelstat#117, #118); archived vehicles need 0.13.0
(FuelStat/fuelstat#79), before that every vehicle counts as active. With an
older server the app falls back to the 7-day sign-in and has no device list.

The app talks to the Fuelstat API (`https://tanken.1emc.de/api/v1` by default;
self-hosted servers can be entered on the sign-in screen):

- Design from the shared design document
  ([FuelStat/fuelstat `docs/design.md`](https://github.com/FuelStat/fuelstat/blob/main/docs/design.md))
  and the iOS specifics in `docs/design.md`: colour tokens in the asset catalog
  (light and dark, dark background in navy like the app icon), shared
  components in `Fuelstat/Design/`
- Tabs Start · Einträge · Statistik · Profil with a central "+" for quick entry;
  vehicle switcher at the top, the choice is remembered
- Start: vehicle hero, key figures, due dates (`/reminders`), cheapest nearby
  station, latest entries
- Einträge: fill-ups, charging sessions, expenses, odometer notes and trips in
  one list from `/vehicles/:id/timeline`, grouped by month with the month's
  costs, filter chips per kind, search on the server (place, category, note),
  more entries load while scrolling, swipe to edit or delete
- Entry details: every entry opens a page with all its values (consumption of
  the segment, who recorded it on shared vehicles), edit and delete
- Editing: fill-ups and charging sessions (`PATCH /fillups/:id`, the API's
  14-day rule is shown as its message), expenses, odometer notes and trips;
  "Kilometerstand nachtragen" for fill-ups without a real reading works at any
  time; odometer warnings from the API are shown after saving
- The "+" sheet has type chips: Tanken, Laden, Ausgabe, Fahrt, Kilometer
- E-Mail notifications (#31, Profil → Termine → E-Mail-Benachrichtigungen):
  per occasion (due dates, odometer missing, monthly report, no entry for 30
  days) the e-mail channel and the lead time, through
  `PUT /notifications/preferences` (partial: push channels stay untouched).
  The mail server and the sending are the server's; entering an own SMTP
  server stays in the web app
- Expenses (`/entries`) with categories from `GET /categories` (name, icon and
  colour from the API, locked ones marked "mit Plus"); own categories under
  Profil → Kategorien (add, change, delete with moving the expenses)
- Mail links (#58): the e-mail confirmation and the password reset take the
  code from the mail or the pasted link (`POST /auth/verify-email`,
  `/auth/reset-password`); a reset names the signed-in account and never
  changes the session of another account; `fuelstat://reset-password` and
  `fuelstat://email-bestaetigt` open the app (needs FuelStat/fuelstat#175, server
  0.13.0; the link's `server` must be the one in use); the account is reloaded
  when the app returns to the foreground
- Onboarding (first start without vehicles): welcome with the two steps
  "Fahrzeug anlegen" and "Ersten Eintrag erfassen", open invitations to shared
  vehicles, skippable; Start shows a "first entry" card while a vehicle has no
  entries. Permissions are asked where they are needed, not up front
- CSV export of the entries (Einträge → share icon): all entries or one year
  as a file in the format of the web app's export (semicolon, UTF-8 with BOM,
  German headers, charging and fuel grade columns), through the share sheet;
  formatted in `FuelstatCore` from the API's timeline, trips have their own export
- CSV import (vehicle page → Daten → "Einträge aus CSV importieren", owner only,
  not for archived vehicles; #38): pick a file from Files, check the column
  assignment guessed from the headers (same detection as the web app: Fuelstat
  export, Spritmonitor, spreadsheets; UTF-8 or Windows-1252, `;` `,` or tab),
  see the rows and what the API says about them (`dryRun`: duplicates,
  implausible odometer readings, rejected rows), then import in packages of
  500. A template per drive type can be shared. Parsing and conversion are in
  `FuelstatCore` (port of `csv_import.php`); duplicate detection and validation
  are the API's. Not included: the "Bauteile" column, own categories created
  from unknown names (they go to "Sonstiges", the name stays in the
  description) and "Öffnen in Fuelstat" from the share sheet
- Trip log (Einträge or vehicle page → Fahrtenbuch): trips per year and
  purpose, totals, business share and estimated costs from `/trips/summary`,
  km per month as a chart, CSV export through the share sheet
  (`/trips/export`, plan limit as API message)
- Sharing (#34): members and roles of a vehicle, invite by e-mail, withdraw
  invitations, change roles, remove members, leave a shared vehicle; accept or
  decline invitations under Profil → Einladungen; shared vehicles are marked
  in the lists; viewers are not offered editing, the API enforces all rights
- Due dates: tap one to record it as done (opens the expense with the right
  category); Profil → Termine und Erinnerungen lists the due dates of all
  vehicles, most urgent first
- Local reminders for due dates (no push server): switched on in Profil →
  Termine und Erinnerungen, permission asked only then, lead time selectable,
  replanned whenever the due dates are loaded and at app start, removed on
  sign-out, a tap opens the vehicle
- Statistik: key figures and consumption per fill-up (segments from `/stats`)
  as a chart; "Verbrauch" adds, from `/consumption`, per energy the average,
  lowest and highest value, amounts, costs, CO₂, consumption per month,
  yearly overview, energy costs per 100 km (best and worst month; the main
  figure of plug-in hybrids) and prices per fuel grade; "Kosten" shows, from
  `/costs`, totals, cost per km and month, a chart per month stacked by
  category, sums per cost group, the cost structure, the biggest single
  expenses, a year picker and the comparison of years. Maintenance cost per
  10,000 km, the group sums and the biggest expenses come from `/costs`
  (FuelStat/fuelstat#180, server 0.13.0 or later); an older server simply
  leaves them out
- Profil: account, vehicle management, sign out, app and server version,
  feedback to the server operator (`POST /feedback`, with app and iOS version),
  the app's release notes and the server's news page
- Imprint, privacy policy and terms of use of the server in use, in an in-app
  Safari view (also on the welcome screen before sign-in)
- Account (Profil → tap your name): profile picture, user name, e-mail change
  with confirmation (`pending_email`), change password (the new token from
  `/auth/password` keeps this device signed in), set up 2FA ("In Authenticator
  öffnen" via `otpauth://`, key to copy, QR code) and turn it off, sign out on
  all devices (`/revoke-all`)
- Hint and "send again" while the e-mail address is unconfirmed; prompt for
  new terms of use when `/whoami` reports `terms.required`
- "Passwort vergessen?" on the sign-in screen (`/auth/forgot-password`)
- Delete the account in the app (`DELETE /auth/users/:userId`), with an
  explanation and a double confirmation; removes the token, cached images and
  settings from the device
- Siri and Shortcuts (App Intents, first part of #20): "Tanken erfassen" and
  "Laden erfassen" in the background (same API call as the entry sheet,
  odometer warnings from the API), "Nächster Termin" and
  "Durchschnittsverbrauch" with return values, "Eintrag erfassen" and
  "Fahrzeug öffnen" open the app; vehicles are selectable entities; German
  Siri phrases; only on an unlocked device
- Widget "Fahrzeug" (#22, first part): small (Ø consumption, next due date),
  medium (plus "Tanken"/"Laden" buttons that open the entry sheet), Lock
  Screen rectangular, circular and inline; vehicle chosen in the widget
  settings; data from `/stats` and `/reminders`, sign-in shared with the app
  through Keychain Sharing; links use `fuelstat://`
- Widget "Fahrzeug im Auto" for CarPlay (iOS 26 shows small iPhone widgets on
  the car's display, no CarPlay entitlement needed): the vehicle selected in
  the app (shared through the Keychain) with its average consumption from
  `/stats`; display only, no buttons or links. Not suggested on the Home
  Screen. A CarPlay app with templates stays in #21 (needs Apple's CarPlay
  entitlement)
- Home Screen quick actions (long press on the icon): Tanken, Laden, vehicles
- Welcome screen, sign-in with labelled fields, 2FA as six digit boxes
  (one-time-code autofill), own server under "Eigener Server"
- Registration with mail confirmation (#89): on servers with a mail server
  the account only exists after the link in the mail (`202` without a token,
  FuelStat/fuelstat#141); the app shows "Fast geschafft" with the address and
  leads to sign-in. Self-hosted servers without mail sign in at once (`201`)
- Sign in / register (incl. 2FA code) with a device session
  (FuelStat/fuelstat#117): a 30-minute access token and a one-time refresh
  token in the Keychain, renewed through `/auth/session/refresh` shortly
  before expiry or after a 401; app, widgets and Siri share the pair and never
  swap in parallel. The sign-in lasts as long as the app is used at least every
  180 days. Sign-ins from before keep their 7-day token (`/auth/refresh`) until
  the next sign-in. Sign out ends the device session (`DELETE
  /auth/sessions/current`)
- Konto → Angemeldete Geräte: the apps signed in to the account
  (`GET /auth/sessions`), this device marked, others signed out with a swipe
- Minimum app version (FuelStat/fuelstat#118): every request sends
  `X-Fuelstat-Client: ios/<version> (<build>)`; below `apps.ios.minimum_version`
  from `/health` (checked at launch and when the app comes to the foreground)
  a full-screen "Bitte aktualisiere Fuelstat" blocks the app, below
  `recommended_version` Profil shows a hint
- Vehicle page with photo, key figures, due dates, entries, chart and master data
- Create, edit and delete vehicles; plan limits from the API are shown as a message;
  the form covers the web app's master data: drive type and fuel grades with a
  default, registration, tank and battery, purchase and sale, service and oil
  intervals, insurance, tax and tyres; own vehicles can be reordered under
  Profil → Fahrzeuge (`sortOrder`, FuelStat/fuelstat#181)
- Archive (FuelStat/fuelstat#79, server 0.13.0 or later): a vehicle can be
  archived as sold (date, odometer, proceeds) or decommissioned (period) and
  reactivated, on its page under "Daten". Archived vehicles are listed under
  Profil → Fahrzeuge → Archiv, stay readable and are not offered for recording,
  the vehicle switcher, Siri, quick actions and widgets; the API's 409
  `vehicle_archived` and plan limits (`maxArchivedVehicles`) are shown as
  messages. Servers before 0.13.0 send no status: every vehicle is active
- Profil → Tarif: booked plan, end date and what the plan allows from `/whoami`;
  no purchase and no link to one (#32)
- Several fuel types per vehicle (FuelStat/fuelstat#140, catalog from
  `GET /fuels`): the entry sheet offers the vehicle's types (e.g. Super E5 and
  Autogas) and sends `fuel`; the price is prefilled from the last fill-up of
  that type; the station search uses the type's Tankerkönig fuel; key figures
  and charts per energy (`energies` in `/stats`, side energies marked)
- Charging stations nearby (`GET /charging-stations`, Open Charge Map): cards
  with power, plugs and distance in the charging sheet, the full list with
  charge points and the operator's price note, recently used ones first,
  source shown as the licence asks
- Record fill-ups and charging sessions: last vehicle and last price prefilled,
  any two of amount, price per unit and total give the third, odometer warnings
  from the API are shown
- Nearby fuel stations with current prices (Tankerkönig via `GET /api/v1/stations`,
  needs `TANKERKOENIG_API_KEY` on the server)
- Vehicle photo from the camera or photo library; images are cached on the device
  by file name, because the signed image URLs change daily

The first offline-only prototype (SwiftData) is no longer shown; its code
stays in the project for now.

### Project structure

- `Fuelstat.xcodeproj` – iOS app (SwiftUI, iOS 27+)
- `Fuelstat/` – app sources (models, views, App Intents)
- `Shared/` – API client, models and Keychain, used by app and widgets
- `FuelstatWidgets/` – widget extension
- `Config/` – Info.plist additions and entitlements
- `Packages/FuelstatCore` – platform-independent logic (consumption calculation,
  server address parsing, image cache keys) with tests

The UI is in German. Strings are localizable (`Localizable.xcstrings`); Xcode
fills the catalog when the app is built in the IDE.

### Build & test

Open `Fuelstat.xcodeproj` in Xcode and run the `Fuelstat` scheme.

Core logic tests:

```sh
cd Packages/FuelstatCore
swift test
```

Before a release, the app is tested by hand against the hosted service and a
self-hosted server, following the checklist in
[`docs/testing.md`](docs/testing.md); the result goes into the release PR.

## Roadmap

Planning uses the [milestones](https://github.com/FuelStat/fuelstat-ios/milestones)
of this repository, one per app version. The app version is independent of the
web app/API version; what the app needs from the API is planned in
[FuelStat/fuelstat](https://github.com/FuelStat/fuelstat/milestones), in backend
milestones due before the app version that needs them (shared schedule in the
tracking issue [FuelStat/fuelstat#116](https://github.com/FuelStat/fuelstat/issues/116)).
The full feature list is [#15](https://github.com/FuelStat/fuelstat-ios/issues/15).

| Version | Planned | Focus |
|---|---|---|
| [0.2.0 – Foundation](https://github.com/FuelStat/fuelstat-ios/milestone/1) | 2026-12-06 | Sign-in and account complete (2FA setup, password, devices, profile), account deletion, imprint and privacy policy, test checklist per release |
| [0.3.0 – Capture](https://github.com/FuelStat/fuelstat-ios/milestone/2) | 2027-01-10 | Record everything online: charging with nearby chargers, expenses and categories, odometer-only entries, logbook, editing entries |
| [0.4.0 – Insights & Reminders](https://github.com/FuelStat/fuelstat-ios/milestone/3) | 2027-01-31 | Full statistics and costs, local reminders, plan display, onboarding, sharing vehicles |
| [0.5.0 – Native](https://github.com/FuelStat/fuelstat-ios/milestone/4) | 2027-02-28 | More than the web: offline capture and sync, Siri/Shortcuts/Spotlight (App Intents), Face ID lock, decision on the paid developer program |
| [0.6.0 – Glance](https://github.com/FuelStat/fuelstat-ios/milestone/5) | 2027-03-31 | Widgets, camera recognition, export and report via the share sheet |
| [1.0.0 – App Store](https://github.com/FuelStat/fuelstat-ios/milestone/6) | 2027-04-30 | Parity with the web app, CSV import, push, TestFlight and App Store (paid developer program) |
| [Later](https://github.com/FuelStat/fuelstat-ios/milestone/7) | – | Ideas without a date: CarPlay, StoreKit, live trips, Apple Watch |

Guideline: first a complete, reliable app for everyday use, then what only a
native app can do. Features that need the paid Apple Developer Program
(push, TestFlight, CarPlay, StoreKit, possibly widgets) wait for the decision in
[#39](https://github.com/FuelStat/fuelstat-ios/issues/39).

## License

See LICENSE.
