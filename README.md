# Rai Bus — Bus Ticket Booking App

A cross-platform Flutter bus ticket booking application built with **GetX (MVC)** and **Firebase** (Authentication, Cloud Firestore, Cloud Functions, and Hosting), supporting **Mobile, Tablet, and Web** with a centered mobile-first layout (`maxWidth: 520` on wide viewports).

**Live Web App:** https://raibus-booking.web.app

## Features

- **Authentication & Account Security**
  - Email/Phone login, registration, OTP number verification, forgot/reset password, and password change.
  - Persistent coupon-claim tracking (`coupon_claims`) across account deletion to prevent abuse of first-time user offers.
- **Bus Search & Discovery**
  - Home feed with categorized buses, route search with Bangladesh division/district/upazila autocomplete (`bd_address_picker`), and category filtering.
  - 15-day advance booking window and recurring bus schedule support.
- **Bus Details & Reviews**
  - Route information, departure/arrival times, boarding/drop-off points, amenities, and verified user ratings & reviews.
- **Real-Time Seat Selection & Atomic Booking**
  - Live seat availability synced via Firestore (`trip_seats`), preventing double-booking with atomic Firestore transactions.
- **Smart Coupon & Discount System**
  - Supports `campaign` names, `discountType` (`fixed` / `percent`), `minSeats` single-booking unlock (only counting bookings made after coupon creation), `minSpend`, `route`, `coachClass`, `userRule` (`First-Time Users Only`), `userLimit`, and `totalLimit` (global claim cap).
  - Real-time coupon notifications and a dedicated **My Coupons** screen.
- **E-Ticket & Booking Management**
  - Scannable QR code e-tickets (`qr_flutter`), PDF ticket generation and sharing (`pdf`, `file_saver`, `share_plus`), and encrypted local ticket caching (`flutter_secure_storage`).
  - Booking history cards showing booking ID, route, bus name, seats, price, travel date, schedule, and expired status badge.
- **Localization & Theming**
  - Full **English (`en_US`)** and **Bangla (`bn_BD`)** translations with dynamic place-name translation.
  - Adaptive **Light**, **Dark**, and **System** theme modes.

## Tech Stack

- **Framework:** Flutter (Dart `^3.14.0`)
- **State Management & Routing:** `get` (`GetBuilder` + named `GetPage` routes)
- **Backend:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions`
- **UI & Utilities:** `material_ui`, `qr_flutter`, `cached_network_image`, `flutter_svg`, `bd_address_picker`, `flutter_local_notifications`
- **Storage & Documents:** `shared_preferences`, `flutter_secure_storage`, `pdf`, `file_saver`, `share_plus`

## Project Structure

```text
lib/
├── app.dart                 # Root GetMaterialApp, routes, and responsive 520px mobile frame
├── bindings.dart            # Global GetX service bindings
├── main.dart                # App entrypoint & Firebase initialization
├── core/
│   ├── constants/           # AppColors, AppTheme, ApiEndpoints, AppAssets
│   ├── localization/        # en_US, bn_BD translations & dynamic location translator
│   ├── models/              # Shared models (BookedTicket, NotificationModel, etc.)
│   ├── services/            # FirebaseAuthService, FirestoreService, NotificationService, etc.
│   ├── utils/               # CouponRule eligibility helper, validators, date & nav helpers
│   └── widgets/             # Shared UI components
└── modules/                 # Feature-based MVC modules (views, controllers, models, bindings, widgets)
    ├── splash/
    ├── login/
    ├── register/
    ├── verify_number/
    ├── forgot_password/
    ├── reset_password/
    ├── home/
    ├── search_buses/
    ├── available_buses/
    ├── bus_details/
    ├── bus_reviews/
    ├── select_seats/
    ├── passenger_details/
    ├── payment/
    ├── e_ticket/
    ├── bookings/
    ├── profile/
    └── change_password/
```

## Getting Started

### Prerequisites

- Flutter SDK (compatible with Dart `^3.14.0`)
- Firebase CLI (`firebase-tools`) if deploying Firestore rules or hosting

### Installation & Run

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run the app:**
   ```bash
   flutter run
   ```
   To run on Web:
   ```bash
   flutter run -d chrome
   ```

### Verification

- **Static analysis:**
  ```bash
  flutter analyze
  ```
- **Run tests:**
  ```bash
  flutter test
  ```

### Firebase Security Rules

Firestore security rules are defined in `firestore.rules`. After updating rules, deploy them with:

```bash
firebase deploy --only firestore:rules
```
