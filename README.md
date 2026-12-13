<img src="App_ScreenShot/Logo.svg" alt="Parallax Orders logo" align="right" width="140" />

# Parallax Orders

A Flutter app for merchants to follow the shipping progress of their customer orders:
dashboard statistics, orders by status, remarks, Excel export, live order tracking on a map,
and push notifications when an order changes status.

Built for the Parallax Technologies **Mobile App Developer** selection test.

<br clear="right" />

| | |
|---|---|
| **Developer** | Darshana Wijebahu (darshana.wijebahu@gmail.com) |
| **Platform** | Android (API 24+). iOS is not configured |
| **Flutter** | Flutter 3.24.4, Dart 3.5.4 |
| **Pattern / state** | MVVM with Provider (`ChangeNotifier`) |
| **Backend** | Postman mock server (dashboard numbers) + Firebase (Auth, Firestore, Cloud Messaging) |
| **Figma Design** | [Assignment for App Candidate (Figma)](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=240-3211&t=PYQ0ubroGti7wQIT-0) |
| **Release APK** | Download `app-release.apk` from the **Releases** page of this repository |

## Test account

Use this account to log in (created for this assessment, it holds no real data):

| Email | Password |
|---|---|
| `parallaxdemo@gmail.com` | `Test@123` |

## Screenshots

| Splash screen | Login | Dashboard |
|---|---|---|
| <img src="App_ScreenShot/Splash_Screen.webp" width="240" alt="Splash screen" /> | <img src="App_ScreenShot/Login_Screen.webp" width="240" alt="Login screen" /> | <img src="App_ScreenShot/Dashboard_Screen.webp" width="240" alt="Dashboard screen" /> |

| Status statistics | Order history | Order details |
|---|---|---|
| <img src="App_ScreenShot/Status_Static_Screen.webp" width="240" alt="Status statistics screen" /> | <img src="App_ScreenShot/Order_History_Screen.webp" width="240" alt="Order history screen" /> | <img src="App_ScreenShot/View_Order_Details_Screen.webp" width="240" alt="Order details screen" /> |

| Remarks | Order tracking | Export view |
|---|---|---|
| <img src="App_ScreenShot/Remark_Screen.webp" width="240" alt="Remarks screen" /> | <img src="App_ScreenShot/Track_Screen.webp" width="240" alt="Order tracking screen" /> | <img src="App_ScreenShot/Export_View_Screen.webp" width="240" alt="Export view screen" /> |

| Exported list | Notification screen | Push notification |
|---|---|---|
| <img src="App_ScreenShot/Exported_List_Screen.webp" width="240" alt="Exported list screen" /> | <img src="App_ScreenShot/Notification_Screen.webp" width="240" alt="Notification screen" /> | <img src="App_ScreenShot/Push_Notification.webp" width="240" alt="Push notification" /> |

## Features

| Area | What it does |
|---|---|
| Loading page | Splash screen with the merchant logo; restores a saved session |
| Login | Email and password through Firebase Authentication, "Remember Me", forgot-password email |
| Dashboard | Order, finance and status statistics widgets; status statistics opens an expandable detail page |
| Orders | Status grid, then a list of orders for each status |
| Order details | Order, merchant and customer details, order history, invoice history and remarks |
| Remarks | View remarks and add new ones (saved in Firestore) |
| Excel export | Exports the orders on screen to `.xlsx`, saves it on the device, lets the user share it, and backs it up in Firestore |
| Tracking | Live map (OpenStreetMap) with route, vehicle position, progress and estimated delivery |
| Push notifications | Firebase Cloud Messaging when an order's status changes; tapping the notification opens that order's tracking |

## Tech stack

| Purpose | Package |
|---|---|
| State management | `provider` (MVVM with `ChangeNotifier`) |
| HTTP | `dio` |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| Map | `flutter_map`, `latlong2` (OpenStreetMap tiles, no API key) |
| Excel and sharing | `excel`, `path_provider`, `share_plus` |
| UI | Material 3, `google_fonts` (Inter), `flutter_svg`, `intl` |
| Local settings | `shared_preferences` ("Remember Me") |
| Tests | `flutter_test`, `mocktail` |

## Quick start

**Option 1: install the APK.** Download `app-release.apk` from the Releases page, install it on an
Android phone or emulator, and log in with the test account.

**Option 2: run from source.**

Requirements: Flutter (version above) and an Android emulator or phone. Push notifications need
Google Play services (an emulator image named "Google APIs" or "Google Play").

```bash
git clone [https://github.com/ShanCodeWay/parallax-orders-flutter.git](https://github.com/ShanCodeWay/parallax-orders-flutter.git)
cd parallax_orders
flutter pub get
flutter run
```

The app uses my Firebase project (`lib/firebase_options.dart`) and my Postman mock server, so
nothing else needs to be configured to run it. Android 13 and newer ask for notification permission
on first launch; allow it.

## Trying the app

1. Open the app and log in with the test account (a wrong password shows a friendly error).
2. **Dashboard:** order, finance and status cards. Tap **show details** for the status statistics.
3. Open the drawer (menu icon) and choose **My Orders**. Tap a status card, for example **Draft**.
4. Tap an order to see its details. Use the arrow at the bottom for the history, invoice and remark tabs.
   Add a remark, close the dialog and reopen it: the remark is saved.
5. Tap the download icon at the top right of an orders list to export an Excel file, then **SHARE**.
6. Use the three-dot menu on an order (or the **Track order** button in its details) for the live map.
7. **Log Out** from the drawer. With "Remember Me" ticked the next launch skips the login.

## Backend

The brief asks for a mock server. A static mock cannot store a new remark or trigger a notification,
so the data is split by what each part needs:

| Data | Source |
|---|---|
| Dashboard statistics, status statistics, order counts per status | **Postman mock server** |
| Orders, order details, history, invoices, remarks, tracking | **Cloud Firestore** |
| Login, forgot password | **Firebase Authentication** |
| Excel backups | **Cloud Firestore** (`order_exports`) |
| Push notifications | **Firebase Cloud Messaging** |

### Postman mock server

Mock server used by the app: `https://95251ec3-bf79-43c2-aaa0-75478441a73a.mock.pstmn.io`
(public, no key needed).

The app calls three endpoints:

| Endpoint | Used by |
|---|---|
| `GET /stats` | Dashboard |
| `GET /status-stats` | Status statistics |
| `GET /orders/counts` | My Orders status grid |

Check them with `dart run tools/api_check.dart` (prints OK for each).

**To create your own mock server:**

1. In Postman choose **Import** and select `tools/postman/parallax-orders.postman_collection.json`.
2. Open the collection's menu, choose **Mock collection**, leave "private" off, and create it.
3. Copy the mock URL into `lib/core/constants/api_constants.dart` (`baseUrl`, no trailing slash).

The collection also contains the orders, details, remarks, tracking and status endpoints. They document
the REST contract of the data that the app reads from Firestore. All responses use the envelope
`{ "success": true, "data": ... }`. The collection has a 500 example on `/stats`: send the request header
`x-mock-response-code: 500` to test the app's error handling.

### Firebase

- **Authentication:** email and password. Users are created in the Firebase console; there is no sign-up screen.
- **Cloud Firestore:**
  - `orders/{orderNumber}`: status, customer and merchant details, `history`, `invoices` and `tracking`
    (route waypoints and the vehicle's current position)
  - `orders/{orderNumber}/remarks/{id}`: remarks added by users
  - `order_exports/{id}`: Excel backups (file bytes, name, filter, row count, owner)
- **Security rules** (`firebase/firestore.rules`): only logged-in users can read orders. Orders cannot be
  written from the app. Remarks can be created (text up to 500 characters) but not edited or deleted.
  Exports can be created (up to 900 KB) and read only by their owner.
- **Cloud Messaging:** every logged-in device subscribes to the topic `order-updates`.

### Demo data

There are 14 orders, `CFC0060300` to `CFC0060313`. Statuses repeat in this order:

| Order | Status | Order | Status |
|---|---|---|---|
| CFC0060300 | Confirmed | CFC0060307 | Confirmed |
| CFC0060301 | Cancelled | CFC0060308 | Cancelled |
| CFC0060302 | Delivered | CFC0060309 | Delivered |
| CFC0060303 | Draft | CFC0060310 | Draft |
| CFC0060304 | Partially Delivered | CFC0060311 | Partially Delivered |
| CFC0060305 | Rescheduled | CFC0060312 | Rescheduled |
| CFC0060306 | Failed To Deliver | CFC0060313 | Failed To Deliver |

Draft and Cancelled orders have no invoices, which shows the empty state in the Invoice History tab.
The big numbers on the dashboard and on the My Orders cards come from the mock server and do not
match the 14 demo orders; they are static reporting figures.

## Order status API and push notifications

Updating an order's status writes the new status to Firestore, adds a history entry, moves the vehicle
along the route, and sends a push notification to the `order-updates` topic. The sender is a small Node
script using the Firebase Admin SDK. It needs a **service account key**, which is private and not in this
repository; see "Using your own Firebase project" below to create one for your project.

Start the local status API (Node.js 18+):

```bash
cd tools/seed && npm install && cd ../..
node tools/seed/status_api.js
```

Then call it from Postman, PowerShell or curl:

```
PUT http://localhost:3000/orders/CFC0060300/status
Content-Type: application/json

{ "status": "Delivered" }
```

```powershell
Invoke-RestMethod -Method Put -Uri http://localhost:3000/orders/CFC0060300/status `
  -ContentType 'application/json' -Body '{"status":"Delivered"}'
```

```bash
curl -X PUT http://localhost:3000/orders/CFC0060300/status \
  -H "Content-Type: application/json" -d '{"status":"Delivered"}'
```

Success response:

```json
{ "success": true, "data": { "orderNumber": "CFC0060300", "previousStatus": "Confirmed",
  "status": "Delivered", "messageId": "projects/..." } }
```

Errors: `400` unknown status, `404` unknown order, `409` order already has that status.

Without the server: `node tools/seed/update_status.js CFC0060300 "Delivered"`.
`node tools/seed/move_order.js CFC0060300 4` moves the vehicle to a point on its route without a push.

Allowed statuses: Draft, Confirmed, Cancelled, Delivered, Partially Delivered, Rescheduled, Failed To Deliver.
The server listens on `127.0.0.1` only and must never be deployed.

**What the user sees:**

| App state | Result |
|---|---|
| Open | In-app banner with a **VIEW** button that opens the order's tracking map |
| In the background | System notification; tapping it opens the order's tracking map |
| Closed | System notification; tapping launches the app and opens the order's tracking map |
| Tracking screen open | The vehicle and status update live, with no refresh |

Because the status API needs a private admin key, the push flow can be shown live on request, or reproduced
with your own Firebase project as described next.

## Using your own Firebase project (optional)

1. Create a Firebase project. Enable **Email/Password** sign-in (Authentication), create a **Firestore**
   database, and add a user in Authentication.
2. Run `flutterfire configure --platforms=android` to regenerate `lib/firebase_options.dart`.
3. Publish the rules in `firebase/firestore.rules` (Firestore, Rules tab).
4. In the console open *Project settings, Service accounts, Generate new private key*, and save the file as
   `tools/seed/serviceAccountKey.json`. It is git-ignored; never commit it.
5. Seed the demo data:

```bash
cd tools/seed && npm install && cd ../..
node tools/seed/seed_orders.js
```

6. Run the app, then use the status API above to send notifications. Running the seed again resets the
   orders to their original status.

## Architecture

MVVM, organised by feature:

```
lib/
├── core/        theme (colors, spacing, text styles), network (Dio client), errors, services, router, utils
├── shared/      reusable components (buttons, cards, fields, drawer, chips, timeline ...)
└── features/
    ├── splash/  auth/  dashboard/  orders/  tracking/
        └── model/  repository/  viewmodel/  view/ (+ view/components)
```

- **View:** draws UI only and reads its state from the ViewModel.
- **ViewModel:** holds state (loading, success, error) and logic such as validation and export.
- **Repository:** talks to Firestore, Firebase Auth or the mock API and returns models.
- **Theming:** all colors, spacing and fonts come from `lib/core/theme`; screens never hard-code them.
- **Components:** common widgets live in `lib/shared/components` and are reused across screens.
- **Errors:** every failure becomes a friendly message (`AppException`) with a Retry button; timeouts and offline cases are handled.
- **Logging:** debug runs print `[API]` request lines and `[FCM]` messages. Nothing is logged in release builds except Firebase's own output.

## Implementation approach

1. Built the shared theme (colors, spacing, typography) from the [Figma](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=240-3211&t=PYQ0ubroGti7wQIT-0) values first, then reusable components.
2. Built each screen from the Figma designs, one feature at a time (View, ViewModel, Repository, Model).
3. Served the dashboard numbers from a Postman mock server through a Dio client that converts every
   failure into a friendly message.
4. Moved the writable order data to Firestore with security rules, so remarks persist and status changes can trigger pushes.
5. Added tracking, with live updates from the order's Firestore document.
6. Added Firebase Cloud Messaging with a status update API.
7. Wrote unit tests for the logic that matters, using mocked repositories.

## Testing

```bash
flutter test
flutter analyze
```

Unit tests cover:

- the API client: success, response unwrapping and every error path
- validators and number formatting
- the Excel builder
- the tracking model (route split, progress)
- notification parsing
- the ViewModels for login, forgot password, dashboard, status statistics, My Orders, orders (including Excel export)
  and order details (including adding remarks)

Repositories are mocked, so no network or Firebase is needed.

## Requirement coverage

| Requirement | Status | Notes |
|---|---|---|
| Login screen with email and password | Covered | Validation, Remember Me, forgot-password email |
| Loading page with merchant logo | Covered | Splash screen; also restores a saved session |
| Dashboard: order, finance, status statistics | Covered | Status statistics opens an expandable detail page |
| Suitable UI components | Covered | Material 3 widgets plus reusable components in `lib/shared/components` |
| View orders by status | Covered | Status grid, then a list for each status |
| Download orders as Excel (Firestore) | Covered | `.xlsx` saved on the device, shareable, and backed up in `order_exports` |
| View and add remarks | Covered | Stored in Firestore; added remarks persist |
| Order location tracking | Partially covered | OpenStreetMap instead of Google Maps; the route comes from stored waypoints, not a directions API |
| Push notifications on status change | Covered | Android only; the sender is a local script that needs the service account key |
| API to update order status | Covered | Local Node API and CLI; the mock collection also has a static `PUT` example |
| Postman mock server with setup instructions | Covered | See the Backend section |
| Design pattern and separation of concerns | Covered | MVVM |
| State management | Partially covered | Provider instead of Bloc (the brief accepts MVVM) |
| Error handling | Covered | Friendly messages and Retry on every screen |
| Code comments | Covered | Doc comments on classes and non-obvious logic |
| Unit tests | Covered | Unit tests only |

**Not covered**

- iOS build and configuration
- Per-merchant data separation: every logged-in user sees the same demo orders and notifications
- Live order lists (lists refresh by pull-to-refresh; only tracking is live)
- The bell icon in the top bar is visual only
- Widget and integration tests
- A Play Store release: the APK is signed with the debug key, which is fine for evaluation

**Design notes.** Login, forgot password, dashboard, status statistics, My Orders, the orders list and
order details follow the [Figma](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=240-3211&t=PYQ0ubroGti7wQIT-0). These were not in the Figma and are designed in the same style: the loading
page, the tracking map (the brief gives freedom here), the Add Remark sheet, the drawer menu and the in-app
notification banner.

## Challenges

- A Postman mock cannot persist remarks or trigger notifications, so static reporting numbers stay on the mock
  and the writable order data lives in Firestore.
- Firestore returns `Timestamp` objects; repositories convert them to plain JSON so the models stay simple and testable.
- Firestore writes wait for the server when offline, so calls use timeouts and show friendly errors.
- Android does not show push notifications while the app is open, so foreground messages use an in-app banner.
- A notification tapped while the app is closed must wait for the splash and the session check, or the screen would
  be replaced; the notification service holds the tap until the app is ready.
- The libraries for notifications and maps changed their APIs between versions, so only the APIs of the installed
  versions are used.

## Troubleshooting

| Problem | What to check |
|---|---|
| "Incorrect email or password" | Use the test account above exactly as written |
| "You do not have access to this data" | Log out and in again; for your own project, confirm the rules are published |
| Dashboard or My Orders shows an error | The mock server is unreachable. Run `dart run tools/api_check.dart`, check `baseUrl`, and use Retry |
| Lists are empty (own project) | Run `node tools/seed/seed_orders.js` |
| No notification arrives | Allow notifications, use a device with Google Play services, and wait a minute after the first login for the topic subscription. Also check that the order's status actually changes: sending the same status again returns 409 and sends no push |
| Map shows grey tiles | The device needs internet access (tiles come from OpenStreetMap) |
| `PERMISSION_DENIED` or `SERVICE_DISABLED` from the Node scripts | The service account key belongs to a different project, or Firestore has not been created in the console |

## Security notes

- `lib/firebase_options.dart` contains Firebase client identifiers, not secrets. Access is controlled by the rules in
  `firebase/firestore.rules` and by login.
- `tools/seed/serviceAccountKey.json` gives admin access to the project. It is git-ignored and was never committed.
- Account sign-up is disabled in the Firebase project, so only the accounts created in the console can log in.
- The status API binds to `127.0.0.1` only and must never be deployed.
- OpenStreetMap's public tile server is fine for a demo but not for heavy production use.

## Project structure

```
parallax_orders/
├── App_ScreenShot/          app screenshots used in README
├── lib/
│   ├── main.dart, firebase_options.dart
│   ├── core/            constants, errors, network, router, services, theme, utils
│   ├── shared/          components/
│   └── features/        splash, auth, dashboard, orders, tracking
├── test/                auth, core, dashboard, orders, tracking
├── assets/              icons, images
├── firebase/            firestore.rules
├── tools/
│   ├── api_check.dart                       checks the mock server endpoints
│   ├── postman/                             Postman collection for the mock server
│   └── seed/                                Node scripts: seed data, status API, status update, move vehicle
└── android/
```

## Contact

Darshana Wijebahu: darshana.wijebahu@gmail.com

---

<img src="App_ScreenShot/Parralex.webp" width="100%" alt="Parallax Orders app mockup" />
