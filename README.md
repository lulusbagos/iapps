# iapps

iapps is a Flutter-based demo superapp for mining operations and supporting business functions.

## Overview

The app demonstrates role-based access control, dynamic modules, approval routing, and immutable audit logging in one mobile shell.

Core focus areas:

- Mining operations command flow (pit, dispatch, equipment, production)
- Hauling operations (fleet, route, fuel, cycle time)
- Port and shipping operations (stockpile, jetty, barge, vessel)
- Support functions (HR, security, HSE, environment, finance, contractor)

## Main Features

- Role-based dynamic home and module visibility
- Permission-driven tabs (`Approvals`, `Reports`, `Audit`) based on user capabilities
- Demo user switcher for simulating multiple roles and access scopes
- Bilingual localization (English and Indonesian)
- Immutable audit trail simulation for sensitive and critical actions

## Demo Roles Included

- Super Admin
- Management / Executive
- Mine Operation User
- Hauling User
- Port & Shipping User
- HR User
- Security User
- HSE User
- Environment User
- Finance / Procurement User
- Contractor User
- Viewer / Guest

## Project Structure

- `lib/main.dart` - App entry point
- `lib/src/app/iapps_app.dart` - Root app setup, theme, user session switching
- `lib/src/screens/command_shell.dart` - Main shell with role-aware navigation tabs
- `lib/src/data/` - Mock datasets (roles, modules, users, permissions, approvals, audit)
- `lib/src/models/app_models.dart` - Domain models and permission action definitions
- `lib/src/localization/app_localizations.dart` - EN/ID text resources

## Run Locally

1. Ensure Flutter SDK is installed.
2. Fetch dependencies:

```bash
flutter pub get
```

3. Run app:

```bash
flutter run
```

## Notes

- This repository currently uses mock data for demonstration and prototyping.
- Intended as a foundation to integrate real backend APIs, auth, and production-grade data flow.
