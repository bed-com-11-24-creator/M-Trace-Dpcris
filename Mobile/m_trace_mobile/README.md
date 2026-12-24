# M-TRACE Mobile Frontend Prototype

Frontend prototype for M-TRACE (Malawi Tracking, Regulatory and Courier Ecosystem), built for the MACRA DPCRIS Challenge.

## Scope and Disclaimer

This package contains only the Flutter and Dart frontend. No backend server, REST API, database, or live authentication is included.

- All users, parcels, complaints, notifications, operator metrics, evidence extracts, and audit logs are fictional Malawi-based mock data kept under `lib/mock_data/`.
- Role selection, Consumer Identity Verification, MACRA Officer MFA, offline synchronisation, QR scanning, evidence attachment selection, and help assistant replies are simulated locally using Riverpod state.
- Compliance alerts represent possible compliance issues for officer review, not confirmed regulatory violations.
- Mock authentication is for demonstration only and does not provide real security.

## Technology

- Flutter 3.50.4 (stable) and Dart 3.14.4
- Material 3 design system (red `#B91C1C`, white `#FFFFFF` / `#F8F7F5`, subtle yellow `#EAB308` / `#FEF9C3` / `#854D0E`)
- Riverpod (`flutter_riverpod: ^2.6.1`) for state management
- GoRouter (`go_router: ^14.8.1`) for navigation
- Responsive mobile-first layouts tested for phone widths and Chrome desktop widths

## Modules Implemented

### 1. Field Agent (`/field-agent`)
- Dashboard with metrics, simulated Online/Offline toggle, quick actions, and recent activities preview
- Parcel registration form with sender/recipient names and Malawi phones, origin/destination hubs, weight, service type, description, validation, confirmation dialog, and QR label generation
- My Parcels list with search and status filters
- Parcel details screen with metadata, simulated QR label, and tracking timeline
- Update Status screen with parcel selector, new status, location, notes, confirmation dialog, and offline queueing
- Simulated QR scanner with viewfinder UI, manual lookup, and one-tap sample scans
- Pending Sync screen with sync progress, offline warning, simulated failure toggle, and retry handling
- Recent Activities screen with category filters

### 2. Consumer (`/consumer`)
- Consumer dashboard with verification badge, summary counters, and service tiles
- Track Parcel screen with sample chips and a 5-stage vertical timeline (Registration, Collection, Transit, Hub Arrival, Delivery)
- My Parcels screen with filters and verification lock banner
- Simulated Identity Verification gate before exposing private parcel details
- Private Parcel Details screen
- Complaints screen with category, optional tracking code, description, simulated evidence image attachment picker, and complaint history
- Notifications screen with unread indicators and mark-read actions
- Satisfaction Ratings screen with interactive 1-5 star selector for delivered parcels
- Profile and Preferences screen with alert toggles
- Simulated Digital Help Assistant with FAQ quick prompts

### 3. MACRA Officer (`/officer`)
- Simulated MFA Verification screen before entering the oversight dashboard
- Regulatory Dashboard displaying active parcels, delayed parcels, open complaints, compliance alerts, operator performance summaries, and compliance disclaimer
- Compliance Alerts list with search, status filters, and severity filters
- Alert Details screen with acknowledge, assign, escalate, close, and review notes actions
- Simulated Evidence Viewer screen
- Officer Activity History audit trail

## Folder Structure

```text
m_trace_mobile/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── routing/
│   │   ├── theme/
│   │   └── utils/
│   ├── shared/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── repositories/
│   │   └── widgets/
│   ├── mock_data/
│   │   ├── mock_alerts.dart
│   │   ├── mock_consumer_data.dart
│   │   ├── mock_field_agent_data.dart
│   │   ├── mock_officer_data.dart
│   │   ├── mock_parcels.dart
│   │   └── mock_users.dart
│   └── features/
│       ├── authentication/
│       ├── field_agent/
│       ├── consumer/
│       └── officer/
├── assets/
├── test/
├── web/
├── analysis_options.yaml
└── pubspec.yaml
```

## Setup and Running in Google Chrome

Android Studio is not required for Flutter Web.

On this machine, Flutter is installed at `D:\flutter` and added to your User `PATH` with `PUB_CACHE=D:\pub_cache`.

Open a new terminal in `M-Trace-Dpcris\Mobile\m_trace_mobile`:

```powershell
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run -d chrome
```

## Troubleshooting

- **Windows Smart App Control / Application Control error**: If `flutter test` or `flutter run` reports that `D:\flutter\bin\cache\dart-sdk\bin\dartaotruntime.exe` was blocked by an Application Control policy, add an exclusion for `D:\flutter` in Windows Security or review Smart App Control settings with your administrator.
- **Flutter 3.47+ `material.dart` info hint**: `flutter analyze` prints `info` notices recommending `package:material_ui/material_ui.dart`. There are zero errors and zero warnings.

## Backend Integration Guide

1. Implement real HTTP clients conforming to the interfaces in `lib/shared/repositories/`:
   - `AuthRepository`
   - `ParcelRepository`
   - `AlertRepository`
2. Replace the mock bindings in `lib/shared/providers/repository_providers.dart`.
3. Replace the initial mock seed loaders inside `FieldAgentNotifier`, `ConsumerNotifier`, and `OfficerNotifier` with repository calls, removing imports from `lib/mock_data/`.
