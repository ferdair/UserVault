# UserVault Architecture — User Management App

**One paragraph:** This document defines the architectural foundation for the UserVault user management app, enabling CRUD operations with offline support, API integration, and location-aware user creation. It targets developers who need to understand **why** decisions were made, not just what was built.

---

## Quick Path

1. **Start here** if you're new to the codebase → Read [Folder Structure](#folder-structure)
2. **Adding a feature?** → See [Data Layer](#data-layer) for API/persistence patterns
3. **Debugging navigation?** → Check [MVVM + Coordinators](#mvvm--coordinators)
4. **Reviewing a PR?** → Use the [Checklist](#checklist) to verify architectural alignment

---

## Folder Structure

**Decision:** Feature-first organization with clean architectural layers (Domain/Data/Presentation).

```
UserVault/
├── Domain/
│   ├── Models/              # Pure Swift types (User, ValidationResult)
│   └── Validators/          # Reusable validation protocols
├── Data/
│   ├── API/                 # Alamofire wrapper, endpoints, DTOs
│   ├── Persistence/         # Realm configuration, models, repository
│   └── Mappers/             # DTO ↔ Domain ↔ Realm transformations
├── Presentation/
│   ├── Coordinators/        # Navigation flow controllers
│   ├── UserList/            # List view + view model
│   ├── UserDetail/          # Detail view + view model
│   └── CreateUser/          # Create form + view model + location
├── Utilities/               # LocationManager, extensions
└── Resources/               # Localizable.strings (en/es), assets
```

**Why this structure?**

| Concern | Benefit |
|---------|---------|
| **Domain first** | Business logic is isolated from frameworks (Realm, Alamofire) |
| **Data separated** | API and persistence can change independently |
| **Presentation by feature** | Easy to find all code related to "UserList" or "CreateUser" |
| **Coordinators isolated** | Navigation logic doesn't pollute ViewModels |

**Tradeoff:** More files upfront than a simplified `Views/ViewModels/Services` structure, but scales better and aligns with MVVM + Clean Architecture principles.

---

## MVVM + Coordinators

### The Problem

Without coordinators, ViewModels handle navigation directly:

```swift
// ❌ Anti-pattern: ViewModel knows about navigation
class UserListViewModel {
    func goToDetail(_ user: User) {
        // How does it navigate? @Environment(.navigation)? Callback?
        // Hard to test, violates single responsibility
    }
}
```

### The Solution

**Coordinators own navigation flow. ViewModels own business logic.**

```swift
// ✅ Coordinator handles navigation
class UserFlowCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    func goToDetail(_ user: User) {
        path.append(user)  // Type-safe navigation
    }
}

// ✅ ViewModel focuses on logic
class UserListViewModel: ObservableObject {
    @Published var users: [User] = []
    
    func loadUsers() async {
        users = try? await repository.fetchAll()
    }
}
```

### Coordinator Hierarchy

```
AppCoordinator (root)
└── UserFlowCoordinator
    ├── Manages NavigationStack path
    ├── Triggers: List → Detail → Create/Edit
    └── Owns repository and API client dependencies
```

**Why a single `UserFlowCoordinator`?**

For iOS 15+ with `NavigationStack`, a single coordinator managing all navigation is simpler than per-screen coordinators. It reduces boilerplate while maintaining testability.

---

## Data Layer

### API Layer (Alamofire Wrapper)

**Pattern:** Protocol-based API client with async/await.

```swift
protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

struct APIClient: APIClientProtocol {
    private let session: Session
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        // AF.request with async/await
        // Maps HTTP errors to custom AppError
        // Returns decoded DTO
    }
}
```

**Caching Strategy:**

| Cache Level | Technology | Lifetime |
|-------------|------------|----------|
| **Session cache** | `NSCache` | App lifetime |
| **Source of truth** | Realm | Persistent |

**Flow:** First fetch → API + cache to Realm. Subsequent fetches → Realm only (unless force refresh).

### Persistence Layer (RealmSwift)

**Logical Delete Pattern:**

```swift
class UserRealmModel: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: Int
    @Persisted var name: String
    @Persisted var email: String
    @Persisted var isDeleted: Bool = false  // ← Logical delete flag
}

// Repository filters out deleted records
func fetchAll() async throws -> [User] {
    let realm = try Realm()
    let users = realm.objects(UserRealmModel.self)
                   .filter("isDeleted == false")
    return users.map { $0.toDomain() }
}
```

**Why logical delete?**

- Enables offline edits that sync later
- Preserves audit trail (who deleted what, when)
- Simplifies conflict resolution in future sync scenarios

---

## Concurrency: async/await over Combine

**Decision:** Use `async/await` for all async operations, not Combine.

```swift
// ✅ async/await - clear, linear flow
func loadUser(_ id: Int) async throws -> User {
    let dto = try await apiClient.request(.getUser(id: id))
    try await repository.save(dto.toDomain())
    return dto.toDomain()
}

// ❌ Combine - more boilerplate for same result
func loadUser(_ id: Int) -> AnyPublisher<User, Error> {
    apiClient.request(.getUser(id: id))
        .eraseToAnyPublisher()
        .flatMap { dto in repository.save(dto.toDomain()) }
        .eraseToAnyPublisher()
}
```

**Why?**

| Factor | async/await | Combine |
|--------|-------------|---------|
| **Readability** | Linear, imperative style | Chain of operators |
| **Error handling** | `try/catch` | `.catch {}` or `.mapError` |
| **Learning curve** | Lower (looks like sync code) | Higher (reactive paradigms) |
| **iOS 15 support** | ✅ Full | ✅ Full |

**Tradeoff:** Combine is better for complex event streams (e.g., debounced search), but for CRUD operations, async/await is simpler and faster to implement.

---

## Dependency Injection: Manual (No Framework)

**Decision:** Manual dependency injection via initializer, no framework (Swinject, Resolver, etc.).

```swift
// ✅ Manual DI - explicit, no magic
class UserFlowCoordinator: ObservableObject {
    let repository: UserRepositoryProtocol
    let apiClient: APIClientProtocol
    
    init(
        repository: UserRepositoryProtocol = UserRepository(),
        apiClient: APIClientProtocol = APIClient()
    ) {
        self.repository = repository
        self.apiClient = apiClient
    }
}
```

**Why no framework?**

| Concern | Manual DI | DI Framework |
|---------|-----------|--------------|
| **Setup time** | ~5 minutes | ~30+ minutes (configuration, containers) |
| **Debugging** | Stack traces show exact init | Container resolution can be opaque |
| **Learning curve** | None (Swift initializers) | Team must learn framework API |
| **Flexibility** | Full control | constrained by framework design |

**Tradeoff:** Manual DI requires more boilerplate if the app scales to 50+ services, but for this scope (API client + repository + location manager), it's overkill to add a framework.

---

## Delete Strategy: Logical Delete

**Pattern:** Mark records as deleted (`isDeleted = true`) instead of removing them from Realm.

```swift
func delete(id: Int) async throws {
    let realm = try Realm()
    try realm.write {
        if let user = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id) {
            user.isDeleted = true  // ← Logical delete
        }
    }
}
```

**Why?**

1. **Offline-first:** User deletes offline → change syncs when back online
2. **Audit trail:** Can track deletion timestamps for compliance
3. **Undo support:** Easy to implement "undo delete" before sync
4. **Conflict resolution:** Server can reconcile local deletes with remote updates

**Query impact:** All fetch queries must filter `isDeleted == false`.

---

## iOS 15 Compatibility

**Constraint:** Target iOS 15+ means **cannot use `@Observable` macro** (iOS 17+).

```swift
// ✅ iOS 15+ compatible
class UserListViewModel: ObservableObject {
    @Published var users: [User] = []
    
    var isLoading: Bool { ... }  // Computed properties work
}

// ❌ iOS 17+ only
@Observable
class UserListViewModel {
    var users: [User] = []  // No @Published needed
}
```

**Impact:**

| Feature | iOS 15 (@Published) | iOS 17 (@Observable) |
|---------|---------------------|----------------------|
| **Boilerplate** | `@Published` on each property | None |
| **Computed properties** | Manual `objectWillSend` | Automatic |
| **Reference semantics** | Class only | Class or struct |
| **Performance** | Slight overhead | Optimized |

**Decision:** Use `@ObservableObject` + `@Published` for iOS 15 compatibility. The boilerplate is acceptable given the broader device support.

---

## Architecture Flow Diagram

```mermaid
graph TB
    subgraph Presentation
        View[SwiftUI View]
        VM[ViewModel @Published]
        Coord[Coordinator NavigationPath]
    end
    
    subgraph Data
        Repo[Repository Protocol]
        API[APIClient Alamofire]
        Realm[Realm Persistence]
    end
    
    subgraph Domain
        Model[User Model]
        Validator[Validators]
    end
    
    View --> VM
    VM --> Coord
    VM --> Repo
    Repo --> API
    Repo --> Realm
    API --> Model
    Realm --> Model
    Validator --> VM
```

**Flow:**

1. **View** observes ViewModel's `@Published` properties
2. **ViewModel** calls repository methods (async/await)
3. **Repository** decides: fetch from API or Realm
4. **Domain models** are framework-agnostic (no Realm/Alamofire imports)
5. **Coordinator** handles navigation triggered by ViewModel actions

---

## Checklist

Use this to verify architectural alignment in PRs:

- [ ] **Folder structure:** New files follow Domain/Data/Presentation separation
- [ ] **MVVM:** View contains no business logic, ViewModel contains no navigation code
- [ ] **Coordinator:** Navigation uses `NavigationPath` via coordinator, not `@Environment`
- [ ] **async/await:** No Combine publishers for CRUD operations
- [ ] **DI:** Dependencies injected via initializer, no global singletons
- [ ] **Logical delete:** Delete sets `isDeleted = true`, does not remove from Realm
- [ ] **iOS 15:** Uses `@ObservableObject` + `@Published`, not `@Observable`
- [ ] **Validation:** Validators are protocol-based, not inline in ViewModel

---

## Change Log

| Date | Change | Justification |
|------|--------|---------------|
| 2026-05-09 | Initial architecture document | Established MVVM+C foundation with feature-first structure, async/await, manual DI, logical delete pattern |
| 2026-05-09 | Added testing strategy: Coordinators YES, Views NO | Coordinators contain testable navigation logic; SwiftUI Views are declarative and verified via manual QA |
| 2026-05-09 | Added architecture doc update policy | Requirement to update this document after every architectural change with justification |
| 2026-05-09 | Added `.gitignore` for iOS + SPM + Realm | Exclude build artifacts, Xcode user data, Realm files, SPM packages from version control |
| 2026-05-09 | **PR 1: Domain Foundation merged** | Domain layer (Models + Validators) with 38 tests. Strict TDD compliance. Base for all subsequent layers. |
| 2026-05-09 | **PR 2A: Data Layer (DTOs + Mappers) merged** | DTOs (UserDTO, AddressDTO, GeoDTO) + UserMapper with 14 tests. iOS 15.6 deployment target fixed for all targets. |
| 2026-05-09 | **PR 2A.1: XCTest migration** | Migrated 11 test files from Swift Testing (iOS 16+) to XCTest (iOS 15.6 compatible) |
| 2026-05-09 | **PR 2B.1: API Layer (Protocol + Endpoint) merged** | APIClientProtocol + UserEndpoint with Alamofire 5.9.0. 7 tests passing. |
| 2026-05-09 | **Fix: PhoneValidator regex + test corrections** | PhoneValidator now supports international (+54) and jsonplaceholder (x56442) formats. All 65 tests passing. |
| 2026-05-09 | **PR 2B.2: APIClient implementation merged** | Alamofire-based APIClient with async/await, error handling (HTTP 404/500, network, decoding), MockURLProtocol for testing. 7 new tests, total 72 tests passing. |
| 2026-05-09 | **PR 3: Presentation Layer merged** | MVVM + Coordinators: UserFlowCoordinator (NavigationView + hidden NavigationLink), UserList/Detail/Create views + ViewModels, LocationManager. iOS 15.6 compatible (@ObservableObject, @Published). TDD disabled for speed. 10 files, 1035 líneas. BUILD SUCCEEDED. |

**Policy:** This document MUST be updated after each architectural change with:
- What changed
- Why it changed (tradeoffs, new constraints, learnings)
- Date of change

---

## Next Steps

- **Implementing a new screen?** → Copy the `UserList/` folder structure as a template
- **Adding a new API endpoint?** → Follow the pattern in `UserEndpoint.swift`
- **Need to test?** → Mock `APIClientProtocol` and `UserRepositoryProtocol` in tests
- **Making architectural changes?** → Update the Change Log above with justification

---

**Document version:** 1.9  
**Last updated:** 2026-05-09  
**Maintainer:** UserVault team
