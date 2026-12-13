<img src="App_ScreenShot/Logo.svg" alt="Parallax Orders logo" align="right" width="140" />

# Parallax Orders

### Follow every parcel, from pickup to doorstep.

A Flutter app for merchants to follow the shipping progress of their customer orders:
live dashboard numbers, orders by status, remarks, Excel export, a live tracking map,
and a push notification the moment a status changes.

Built for the Parallax Technologies **Mobile App Developer** selection test.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-API_24%2B-3DDC84?style=flat-square&logo=android&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-0598D1?style=flat-square)
![Unit tests](https://img.shields.io/badge/Unit_tests-100%2B-28C76F?style=flat-square)

[![Download APK](https://img.shields.io/badge/Download_APK-app--release.apk-0F9D58?style=for-the-badge&logo=android&logoColor=white)](https://drive.google.com/file/d/1Cyv6meopbbLS_YXvDRZm-n8Lbrc70yv_/view?usp=drive_link)

<br clear="right" />

**[Demo video](#demo-video)  ·  [Screenshots](#screenshots)  ·  [Quick start](#quick-start)  ·  [How it works](#how-it-works)  ·  [Requirement checklist](#requirement-checklist)**

## At a glance

| | |
|---|---|
| **Developer** | Darshana Wijebahu (darshana.wijebahu@gmail.com) |
| **Platform** | Android (API 24+). iOS is not configured |
| **Flutter** | Flutter 3.24.4, Dart 3.5.4 |
| **Pattern / state** | MVVM with Provider (`ChangeNotifier`) |
| **Backend** | Postman mock server (dashboard numbers) + Firebase (Auth, Firestore, Cloud Messaging, Cloud Functions) |
| **Figma Design** | [Assignment for App Candidate (Figma)](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=240-3211&t=PYQ0ubroGti7wQIT-0) |
| **Release APK** | [Download `app-release.apk` (Google Drive)](https://drive.google.com/file/d/1Cyv6meopbbLS_YXvDRZm-n8Lbrc70yv_/view?usp=drive_link) |
| **Demo video** | [Watch on YouTube](https://youtu.be/WAT4JlaL4Xs) |

## Demo video

<p align="center">
  <a href="https://youtu.be/WAT4JlaL4Xs">
    <img src="https://img.youtube.com/vi/WAT4JlaL4Xs/maxresdefault.jpg" alt="Watch the Parallax Orders demo video on YouTube" width="720" />
  </a>
</p>

<p align="center"><a href="https://youtu.be/WAT4JlaL4Xs"><b>▶ Watch the demo video on YouTube</b></a></p>

## Quick start

> [!TIP]
> The fastest way to try it: install the APK, log in, and follow the 60-second tour below.

**Test account** (created for this assessment, it holds no real data):

| Email | Password |
|---|---|
| `parallaxdemo@gmail.com` | `Test@123` |

**Option 1: install the APK.** Download [`app-release.apk`](https://drive.google.com/file/d/1Cyv6meopbbLS_YXvDRZm-n8Lbrc70yv_/view?usp=drive_link)
from Google Drive and install it on an Android phone or emulator (allow *Install unknown apps* if prompted).

**Option 2: run from source.** You need Flutter (version above) and an Android emulator or phone.
Push notifications need Google Play services (an emulator image named "Google APIs" or "Google Play").

```bash
git clone https://github.com/ShanCodeWay/parallax-orders-flutter.git
cd parallax-orders-flutter
flutter pub get
flutter run
```

The app uses my Firebase project (`lib/firebase_options.dart`) and my Postman mock server, so nothing else needs
to be configured. Android 13 and newer ask for notification permission on first launch; allow it.

### The 60-second tour

1. **Log in** with the test account. A wrong password shows a friendly error.
2. **Dashboard:** order, finance and status cards. Tap *show details* for the status statistics.
3. Open the **drawer** and choose *My Orders*. Tap a status card such as *Draft*, then an order.
4. In the order dialog, open the **Remark** tab and add a remark. Close and reopen: it is saved.
   The **bell** gets an unread badge a moment later. Tap the notification to jump straight back to that remark.
5. Tap the **download icon** on an orders list to export an Excel file, then open *Exported Files* in the drawer
   and read the file as a table inside the app.
6. Use the order's three-dot menu, **Track order**, to open the live map.
7. Optional, for the full effect: change an order's status with the status API below, and watch the push
   notification arrive and the truck move on the map.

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

## What it does

| | Feature | Details |
|---|---|---|
| 🚀 | Loading page | Splash screen with the merchant logo; restores a saved session |
| 🔐 | Login | Email and password through Firebase Authentication, "Remember Me", forgot-password email |
| 📊 | Dashboard | Order, finance and status statistics widgets; status statistics opens an expandable detail page |
| 📦 | Orders | Status grid, then a list of orders for each status |
| 🧾 | Order details | Order, merchant and customer details, order history, invoice history and remarks |
| 💬 | Remarks | View remarks and add new ones (saved in Firestore) |
| 📥 | Excel export | Exports the orders on screen to `.xlsx`, saves it on the device, shares it, and backs it up in Firestore |
| 📂 | Exported files | A list of your exports; tap one to read the Excel file inside the app (sticky header, sheet tabs, share) |
| 🗺️ | Tracking | Live map (OpenStreetMap) with route, vehicle position, progress and estimated delivery |
| 🔔 | Push notifications | A push when a status changes, a remark is added or a file is exported |
| 📬 | Notifications | In-app list with unread badges on the bell and the menu, mark all as read, and a tap opens the related screen |

## How it works

```mermaid
flowchart LR
  A["Flutter app<br/>MVVM + Provider"] -->|Dio| B["Postman mock server<br/>dashboard numbers"]
  A -->|login| C["Firebase Auth"]
  A <-->|"read, write, live updates"| D[("Cloud Firestore<br/>orders, remarks, exports, notifications")]
  S["Status API script<br/>Node + Admin SDK"] -->|update status| D
  D -->|triggers| E["Cloud Functions<br/>deployed in my project"]
  E -->|push| F["Firebase Cloud Messaging"]
  F --> A
```

Every screen follows the same three layers:

```mermaid
flowchart LR
  V["View<br/>draws UI"] -->|watches| VM["ViewModel<br/>state and logic"]
  VM -->|calls| R["Repository<br/>data access"]
  R --> FS[("Firestore")]
  R --> AU["Firebase Auth"]
  R --> API["Postman mock via Dio"]
```

- **View:** draws UI only and reads its state from the ViewModel.
- **ViewModel:** holds state (loading, success, error) and logic such as validation and export.
- **Repository:** talks to Firestore, Firebase Auth or the mock API and returns models.
- **Theming:** all colors, spacing and fonts come from `lib/core/theme`; screens never hard-code them.
- **Components:** common widgets live in `lib/shared/components` and are reused across screens.
- **Errors:** every failure becomes a friendly message (`AppException`) with a Retry button; timeouts and offline cases are handled.
- **Logging:** debug runs print `[API]` request lines and `[FCM]` messages. Release builds stay quiet.

### Design decisions

| Decision | Why |
|---|---|
| **Mock server + Firestore** instead of one or the other | A static mock cannot store a remark or trigger a notification. Read-only reporting numbers stay on the mock; anything writable lives in Firestore |
| **MVVM with Provider** instead of Bloc | The brief accepts MVVM. It keeps the codebase small and easy to read in the time available |
| **OpenStreetMap** instead of Google Maps | No API key or billing account, so anyone can run the app straight away |
| **Live Firestore stream for tracking** | A status change moves the truck on the map with no refresh |
| **In-app banner for foreground pushes** | Android does not show notifications while the app is open |
| **Per-user read state for shared notifications** | One shared notification cannot have a single "read" flag, so readers are tracked in a `readBy` list |

### From a status change to a notification

```mermaid
sequenceDiagram
  participant P as Postman or script
  participant S as Status API (Node)
  participant D as Firestore
  participant F as Cloud Function
  participant M as FCM
  participant A as App
  P->>S: PUT /orders/CFC0060300/status
  S->>D: update status, history, vehicle position
  D-->>A: live update, the tracking map moves
  D->>F: order changed
  F->>D: write the notification record
  F->>M: send the push
  M-->>A: notification arrives
  A->>A: tap opens the tracking map
```

## Backend

| Data | Source |
|---|---|
| Dashboard statistics, status statistics, order counts per status | **Postman mock server** |
| Orders, order details, history, invoices, remarks, tracking | **Cloud Firestore** |
| Login, forgot password | **Firebase Authentication** |
| Excel backups | **Cloud Firestore** (`order_exports`) |
| Notification records and push messages | **Cloud Functions** and **Firebase Cloud Messaging** |

### Postman mock server

Mock server used by the app: `https://95251ec3-bf79-43c2-aaa0-75478441a73a.mock.pstmn.io`
(public, no key needed).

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
  - `notifications/{id}`: notification records (see the contract below)
  - `users/{uid}`: the push tokens of the user's devices (`fcmTokens`)
- **Security rules** (`firebase/firestore.rules`):
  - Orders can be read by any logged-in user and cannot be written from the app.
  - Remarks can be created (text up to 500 characters) but not edited or deleted.
  - Exports can be created (up to 900 KB) and read only by their owner.
  - A user can read their own notifications and the shared ones, and can only mark them as read.
  - A user can only read and write their own `users/{uid}` document.
- **Cloud Messaging:** every logged-in device subscribes to the topic `parallax_notifications`
  and saves its token in `users/{uid}`.

### Server-side notifications (Cloud Functions)

Three Cloud Functions are deployed in my Firebase project. Their source is my private backend and is not part
of this repository, because the app does not need it to run. Each one is a Firestore trigger that writes a record
to `notifications` and sends a push message:

| Trigger | When | Notification |
|---|---|---|
| Order status changed | An order's `status` changes | "Order CFC… updated", for everyone; opens the tracking map |
| Remark created | A remark is added to an order | "New Remark on CFC…", for everyone; opens the order's Remarks tab |
| Excel export created | An export is stored | "Excel Export Created", for the user who exported; opens the file |

**The contract the app relies on**, so the behaviour is documented even though the code is not included:

| `notifications` field | Meaning |
|---|---|
| `type` | `order_status`, `remark_created` or `excel_created` |
| `title`, `body` | The text shown to the user |
| `orderId` | The order number (status and remark notifications) |
| `exportId` | The export id (Excel notifications) |
| `userId` | The owner of a personal notification, or `null` for one shared by everyone |
| `isRead`, `readBy` | Read state: `isRead` for personal notifications, a `readBy` list of user ids for shared ones |
| `createdAt` | Server timestamp |

The push message goes to the topic `parallax_notifications` on the Android channel `parallax_high_importance`,
with the data fields `type`, `notificationId` and `orderId` or `exportId`. A tap on a notification opens:

| Type | Screen |
|---|---|
| `order_status` | Live tracking map of the order |
| `remark_created` | Order details, Remarks tab |
| `excel_created` | The exported file in the table viewer |

## Order status API

Changing an order's status writes it to Firestore, adds a history entry and moves the vehicle along its route.
The status-changed Cloud Function then stores a notification and sends the push. The API is a small Node script
using the Firebase Admin SDK. It needs a **service account key**, which is private and not in this repository
(see "Using your own Firebase project" below).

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
  "status": "Delivered" } }
```

Errors: `400` unknown status, `404` unknown order, `409` order already has that status.

Without the server: `node tools/seed/update_status.js CFC0060300 "Delivered"`.
`node tools/seed/move_order.js CFC0060300 4` moves the vehicle to a point on its route without changing the status.

Allowed statuses: Draft, Confirmed, Cancelled, Delivered, Partially Delivered, Rescheduled, Failed To Deliver.

> [!IMPORTANT]
> The status API listens on `127.0.0.1` only and uses an admin key. It is a developer tool and must never be deployed.

**What the user sees:**

| App state | Result |
|---|---|
| Open | In-app banner with a **VIEW** button that opens the related screen |
| In the background | System notification; tapping it opens the related screen |
| Closed | System notification; tapping launches the app and opens the related screen |
| Tracking screen open | The vehicle and status update live, with no refresh |

The admin key means evaluators cannot run the status API against my project, so the demo video shows this flow.
Adding a remark or exporting a file in the app also creates a notification and needs no key, so you can watch
the bell and the notification list react yourself.

## Demo data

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

## Testing

```bash
flutter test
flutter analyze
```

More than 100 unit tests cover:

- the API client: success, response unwrapping and every error path
- validators, number formatting and relative time
- the Excel builder and reader (a file is written and read back)
- the tracking model (route split, progress)
- notification parsing and routing targets
- the ViewModels for login, forgot password, dashboard, status statistics, My Orders, orders (including Excel export),
  order details (including adding remarks), exported files and notifications (unread count, mark as read)

Repositories are mocked, so no network or Firebase is needed.

## Requirement checklist

| Requirement | Status | Notes |
|---|---|---|
| Login screen with email and password | ✅ Covered | Validation, Remember Me, forgot-password email |
| Loading page with merchant logo | ✅ Covered | Splash screen; also restores a saved session |
| Dashboard: order, finance, status statistics | ✅ Covered | Status statistics opens an expandable detail page |
| Suitable UI components | ✅ Covered | Material 3 widgets plus reusable components in `lib/shared/components` |
| View orders by status | ✅ Covered | Status grid, then a list for each status |
| Download orders as Excel (Firestore) | ✅ Covered | `.xlsx` saved on the device, shareable, backed up in `order_exports`, readable in the app |
| View and add remarks | ✅ Covered | Stored in Firestore; added remarks persist |
| Order location tracking | 🟡 Partial | OpenStreetMap instead of Google Maps; the route comes from stored waypoints, not a directions API |
| Push notifications on status change | ✅ Covered | Android only; sent by Cloud Functions through Firebase Cloud Messaging |
| API to update order status | ✅ Covered | Local Node API and CLI; the mock collection also has a static `PUT` example |
| Postman mock server with setup instructions | ✅ Covered | See the Backend section |
| Design pattern and separation of concerns | ✅ Covered | MVVM |
| State management | 🟡 Partial | Provider instead of Bloc (the brief accepts MVVM) |
| Error handling | ✅ Covered | Friendly messages and Retry on every screen |
| Code comments | ✅ Covered | Doc comments on classes and non-obvious logic |
| Unit tests | ✅ Covered | Unit tests only |

**Not covered**

- ❌ iOS build and configuration
- ❌ Per-merchant data separation: every logged-in user sees the same demo orders and shared notifications
- ❌ Live order lists (lists refresh by pull-to-refresh; only tracking and notifications are live)
- ❌ A paginated notification list (it shows the latest 100)
- ❌ Widget and integration tests
- ❌ The Cloud Functions source is not included (private); their behaviour is documented above
- ❌ A Play Store release: the APK is signed with the debug key, which is fine for evaluation

**Design notes.** Login, forgot password, dashboard, status statistics, My Orders, the orders list and
order details follow the [Figma](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=240-3211&t=PYQ0ubroGti7wQIT-0). These were not in the Figma and are designed in the same style: the loading
page, the tracking map (the brief gives freedom here), the Add Remark sheet, the drawer menu, the exported files
screens, the notification list and the in-app notification banner.

<details>
<summary><b>Using your own Firebase project (optional)</b></summary>

<br />

The app works out of the box with my project. To point it at your own:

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

6. Run the app. Running the seed again resets the orders to their original status.

Everything in the app works against your project except the **server-triggered notifications**: those need
Cloud Functions that follow the contract in "Server-side notifications". Without them the notification list
stays empty and no pushes are sent.

</details>

<details>
<summary><b>Challenges along the way</b></summary>

<br />

- A Postman mock cannot persist remarks or trigger notifications, so static reporting numbers stay on the mock
  and the writable order data lives in Firestore.
- Firestore returns `Timestamp` objects; repositories convert them to plain JSON so the models stay simple and testable.
- Firestore writes wait for the server when offline, so calls use timeouts and show friendly errors.
- Android does not show push notifications while the app is open, so foreground messages use an in-app banner.
- Android draws the small notification icon from its shape only, so a coloured logo turned into a white circle;
  a single-colour vector icon fixes it.
- A notification tapped while the app is closed must wait for the splash and the session check, or the screen would
  be replaced; the notification service holds the tap until the app is ready.
- One notification shared by all users cannot use a single "read" flag, so shared notifications track the readers in a
  `readBy` list.
- The libraries for notifications and maps changed their APIs between versions, so only the APIs of the installed
  versions are used.

</details>

<details>
<summary><b>Troubleshooting</b></summary>

<br />

| Problem | What to check |
|---|---|
| "Incorrect email or password" | Use the test account above exactly as written |
| "You do not have access to this data" | Log out and in again; for your own project, confirm the rules are published |
| Dashboard or My Orders shows an error | The mock server is unreachable. Run `dart run tools/api_check.dart`, check `baseUrl`, and use Retry |
| Lists are empty (own project) | Run `node tools/seed/seed_orders.js` |
| No push notification arrives | Allow notifications, use a device with Google Play services, and wait a minute after the first login for the topic subscription. The in-app list still updates. Sending the same status again returns 409 and triggers nothing |
| Pushes arrive late on Xiaomi, Oppo, Vivo, Huawei or Samsung phones | Set the app's battery usage to unrestricted and allow autostart |
| Map shows grey tiles | The device needs internet access (tiles come from OpenStreetMap) |
| `PERMISSION_DENIED` or `SERVICE_DISABLED` from the Node scripts | The service account key belongs to a different project, or Firestore has not been created in the console |

</details>

## Security notes

- `lib/firebase_options.dart` contains Firebase client identifiers, not secrets. Access is controlled by the rules in
  `firebase/firestore.rules` and by login.
- `tools/seed/serviceAccountKey.json` gives admin access to the project. It is git-ignored and was never committed.
- Account sign-up is disabled in the Firebase project, so only the accounts created in the console can log in.
- The status API binds to `127.0.0.1` only and must never be deployed.
- OpenStreetMap's public tile server is fine for a demo but not for heavy production use.

## Project structure

```
parallax-orders-flutter/
├── App_ScreenShot/          app screenshots used in this README
├── lib/
│   ├── main.dart, firebase_options.dart
│   ├── core/            constants, errors, network, router, services, theme, utils
│   ├── shared/          components/
│   └── features/        splash, auth, dashboard, orders, tracking, exports, notifications
│       └── (each feature)  model/  repository/  viewmodel/  view/ (+ view/components)
├── test/                auth, core, dashboard, orders, tracking, exports, notifications
├── assets/              icons, images
├── firebase/            firestore.rules
├── tools/
│   ├── api_check.dart                       checks the mock server endpoints
│   ├── postman/                             Postman collection for the mock server
│   └── seed/                                Node scripts: seed data, status API, status update, move vehicle
└── android/
```

## Contact

**Darshana Wijebahu**: darshana.wijebahu@gmail.com

---

<img src="App_ScreenShot/Parralex.webp" width="100%" alt="Parallax Orders app mockup" />