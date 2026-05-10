# UserVault

A SwiftUI-based iOS user management application with offline-first support, REST API integration, and location-aware user creation. Built with MVVM + Coordinators following Clean Architecture principles.

## Table of Contents

- [Requirements](#requirements)
- [Setup](#setup)
- [Run](#run)
- [Architecture](#architecture)
- [Features](#features)
- [Project Structure](#project-structure)
- [API](#api)
- [Testing](#testing)
- [Contributing](#contributing)

## Requirements

| Component | Version |
|-----------|---------|
| **Xcode** | 14.0+ (recommended) |
| **iOS Deployment Target** | 15.6 |
| **Swift** | 5.0+ |
| **macOS** | 13.0+ (to run Xcode 14+) |

## Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd UserVault
```

### 2. Open in Xcode

```bash
open UserVault.xcodeproj
```

### 3. Resolve Swift Packages

SPM packages are managed **through the Xcode UI**, not a `Package.swift` file. After opening the project, Xcode will automatically resolve dependencies on first build. If packages fail to resolve:

1. Go to **File → Packages → Resolve Package Versions**
2. Or **File → Packages → Reset Package Caches**, then build again

**Dependencies:**

| Package | Version | Purpose |
|---------|---------|---------|
| [Alamofire](https://github.com/Alamofire/Alamofire) | 5.12.0 | HTTP networking |
| [RealmSwift](https://github.com/realm/realm-swift) | 10.54.6 | Local persistence |
| realm-core | 14.14.0 | Realm internal engine |

### 4. Location Permission

The app uses Core Location to capture user coordinates when creating a user. The `Info.plist` key `NSLocationWhenInUseUsageDescription` is already configured with:

> "Necesitamos tu ubicación para guardar las coordenadas del usuario en el mapa"

When you first use the location feature, iOS will prompt for permission. **Denying location access prevents coordinate capture but does not block other features.**

## Run

### Simulator

1. Select an iOS 15.6+ simulator scheme (e.g., iPhone 14, iOS 16.4)
2. Press **⌘R** (Product → Run)

### Physical Device

1. Connect an iPhone/iPad running iOS 15.6 or later
2. Select your device from the scheme selector
3. Ensure you have a valid provisioning profile (Automatic signing is enabled by default)
4. Press **⌘R**

> **Note:** Location features require a physical device or a simulator with a custom location set (Debug → Location → Custom Location).

## Architecture

UserVault follows **Clean Architecture** with three primary layers:

```
┌─────────────────────────────────────────┐
│          Presentation Layer             │
│  SwiftUI Views → ViewModels (MVVM)      │
│  Coordinators → NavigationPath          │
├─────────────────────────────────────────┤
│            Data Layer                   │
│  Repository (hybrid API/offline)        │
│  API Client (Alamofire async/await)     │
│  Persistence (Realm)                    │
│  DTOs & Mappers                         │
├─────────────────────────────────────────┤
│           Domain Layer                  │
│  Models (framework-agnostic)            │
│  Validators (protocol-based)            │
└─────────────────────────────────────────┘
```

### Key Decisions

| Decision | Rationale |
|----------|-----------|
| **MVVM + Coordinators** | Views observe ViewModels via `@Published`. Coordinators own navigation via `NavigationPath`. Each layer has a single responsibility. |
| **async/await over Combine** | Linear, imperative style for CRUD operations. Easier to read, test, and debug than Combine chains. |
| **Manual Dependency Injection** | No DI framework. Dependencies are injected via initializers with default values. Explicit and debuggable. |
| **Logical Delete** | Users are marked `isDeleted = true` instead of physically removed from Realm. Enables undo support, offline sync, and audit trails. |
| **iOS 15.6 target** | Uses `@ObservableObject` + `@Published` (not `@Observable`, which requires iOS 17). Broader device compatibility. |
| **Realm as source of truth** | API data is cached to Realm on first fetch. Subsequent reads come from Realm. API failures fall back to cached data automatically. |

For a full architectural deep-dive, see [docs/architecture.md](docs/architecture.md).

## Features

### Implemented

- ✅ **User List** — Fetches users from API, displays username, full name, phone, email, and city
- ✅ **User Detail** — Full user information with default profile image placeholder
- ✅ **Edit User** — Edit name and email, saved locally to Realm
- ✅ **Create User** — Form with name, email, and phone. Reusable validators (email format, non-empty)
- ✅ **Delete User** — Logical delete (soft delete) that hides users from the list
- ✅ **Offline Mode** — API failures automatically fall back to Realm cache. App works without connectivity after first fetch
- ✅ **Location Capture** — Core Location integration captures latitude/longitude on user creation
- ✅ **Multi-language** — Strings centralized in the `Localizable.strings` catalog (Spanish/English)
- ✅ **Unit Tests** — 72+ tests covering Domain models, validators, DTOs, mappers, and API client

### Data Flow (Online/Offline)

```
Load Users    → Try API → Cache to Realm → Return from Realm
              └─ API fails ──────────────→ Return from Realm
Create User   → Save to Realm directly (jsonplaceholder doesn't persist POSTs)
Delete User   → Try DELETE on API → Always logical delete in Realm
```

## Project Structure

```
UserVault/
├── UserVault.xcodeproj/         # Xcode project (SPM managed via UI)
├── Package.resolved             # SPM version pins
├── docs/
│   ├── architecture.md          # Full architecture document
│   └── requirements.md          # Technical test requirements (Spanish)
├── UserVault/
│   ├── UserVaultApp.swift       # @main entry point + DI setup
│   ├── ContentView.swift        # Root view + coordinator setup
│   ├── Domain/
│   │   ├── Models/
│   │   │   ├── User.swift              # Domain entity (framework-agnostic)
│   │   │   ├── ValidationResult.swift  # Validation output enum
│   │   │   └── ValidationError.swift   # Validation failure details
│   │   └── Validators/                 # Reusable validation protocols
│   ├── Data/
│   │   ├── API/
│   │   │   ├── APIClientProtocol.swift # API abstraction protocol
│   │   │   ├── APIClient.swift         # Alamofire async/await implementation
│   │   │   └── UserEndpoint.swift      # Typed API endpoint definitions
│   │   ├── DTOs/                       # API data transfer objects
│   │   ├── Mappers/                    # DTO ↔ Domain ↔ Realm transformations
│   │   ├── Persistence/
│   │   │   ├── RealmConfiguration.swift # Realm setup + defaults
│   │   │   └── UserRealmModel.swift     # Realm Object subclass
│   │   └── Repository/
│   │       ├── UserRepositoryProtocol.swift # Repository abstraction
│   │       └── UserRepository.swift         # Hybrid API + Realm implementation
│   ├── Presentation/
│   │   ├── Coordinators/          # Navigation flow controllers
│   │   ├── UserList/              # List View + ViewModel
│   │   ├── UserDetail/            # Detail View + ViewModel
│   │   └── CreateUser/            # Form View + ViewModel + Location
│   ├── Utilities/
│   │   ├── LocationManager.swift   # Core Location async/await wrapper
│   │   ├── Error+UserFriendly.swift # Error → user-friendly message mapping
│   │   └── String+Localized.swift  # Localized string helper
│   └── Assets.xcassets/            # App icon, accent color
└── UserVaultTests/
    ├── Domain/                     # Model & Validator unit tests
    └── Data/                       # DTO, Mapper & API tests
```

## API

The app connects to **[JSONPlaceholder](https://jsonplaceholder.typicode.com)** for user data.

### Endpoint Used

```
GET https://jsonplaceholder.typicode.com/users
```

### Important Notes

- **JSONPlaceholder is a fake REST API.** `POST`, `PUT`, and `DELETE` requests return mock responses but do **not** persist data server-side.
- **All local changes** (create, edit, delete) are stored in Realm only. They will not be reflected on the server.
- **Real API scenario:** The architecture is designed to work with a real backend. Simply swap the base URL in `UserEndpoint.swift` and the repository's save/delete strategy will handle server persistence.

### Offline Strategy

| Operation | Online | Offline |
|-----------|--------|---------|
| **Fetch users** | API → Cache to Realm | Return cached Realm data |
| **Create user** | Save to Realm only (negative ID) | Save to Realm only |
| **Edit user** | Save to Realm only | Save to Realm only |
| **Delete user** | Try DELETE on API, logical delete in Realm | Logical delete in Realm |

## Testing

```bash
# Run all tests
xcodebuild test -project UserVault.xcodeproj -scheme UserVault -destination 'platform=iOS Simulator,name=iPhone 14'

# Run tests from Xcode
⌘U
```

Tests cover:
- Domain models and validation logic
- DTOs and mapping transformations
- API client (with MockURLProtocol)
- Repository pattern

## Contributing

1. Follow the [Architecture Checklist](docs/architecture.md#checklist) for every PR
2. New features go in `UserVault/` under the appropriate Domain/Data/Presentation layer
3. Keep ViewModels free of navigation logic — use Coordinators
4. Keep Domain models free of framework imports (no Alamofire, no Realm)
5. Use async/await for async operations, not Combine
6. Inject dependencies via initializers, not singletons
7. Write unit tests for Domain and Data layers
8. Update `docs/architecture.md` when making architectural changes

### Commit Style

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add user search functionality
fix: prevent crash on empty user list
docs: update architecture with coordinator flow
```

---

**Built for iOS 15.6+ with SwiftUI, RealmSwift, and Alamofire.**
