//
//  UserRepository.swift
//  UserVault
//
//  PR 2C — Realm Persistence Layer
//  PR 4 — Hybrid API + Realm strategy with retry + offline fallback.
//

import Foundation
import RealmSwift

/// Realm-backed implementation of `UserRepositoryProtocol` with API hybrid strategy.
///
/// **Strategy** (per `docs/architecture.md`):
/// - **Fetch**: Try API first → cache to Realm → return all Realm users. On failure: serve from Realm.
/// - **Save** (negative ID): Save directly to Realm (jsonplaceholder is fake — POSTs don't persist).
/// - **Save** (positive ID): Save to Realm locally (jsonplaceholder is read-only).
/// - **Delete**: Try DELETE on API → always do local logical delete.
///
/// Uses logical delete pattern: `delete(id:)` sets `isDeleted = true`.
/// Records remain in Realm for audit trail purposes.
final class UserRepository: UserRepositoryProtocol {

    // MARK: - Dependencies

    private let configuration: Realm.Configuration
    private let realm: Realm
    private let apiClient: APIClientProtocol?

    // MARK: - Init

    /// Creates a new repository with the given Realm configuration and optional API client.
    /// - Parameters:
    ///   - configuration: Realm configuration. Defaults to `RealmConfiguration.default`.
    ///   - apiClient: API client for network operations. When `nil`, operates in offline-only mode.
    init(
        configuration: Realm.Configuration = RealmConfiguration.default,
        apiClient: APIClientProtocol? = nil
    ) {
        self.configuration = configuration
        // Force-unwrap is acceptable here: if Realm cannot be opened, the app cannot function.
        // In tests, this uses an in-memory Realm which never fails.
        self.realm = try! Realm(configuration: configuration)
        self.apiClient = apiClient
    }

    // MARK: - UserRepositoryProtocol

    /// Fetches all users with hybrid strategy: API first, Realm fallback.
    /// On API success, caches results to Realm and merges with locally-created users
    /// (negative IDs) that haven't been synced to the API yet.
    /// On API failure, serves cached users from Realm.
    func fetchAll() async throws -> [User] {
        if let client = apiClient {
            do {
                let dtos: [UserDTO] = try await retry {
                    try await client.request(.getUsers)
                }
                let apiUsers = dtos.map(UserMapper.toDomain)
                try cacheAll(apiUsers)
            } catch {
                // API failed — fall through to Realm
            }
        }

        // Return ALL non-deleted users from Realm.
        // API users were already cached via cacheAll() (UPSERT by primary key),
        // and locally-created users (negative IDs) are preserved in Realm.
        // No manual merge needed — Realm is the single source of truth.
        let results = realm.objects(UserRealmModel.self).filter("isDeleted == false")
        return results.map(UserMapper.toDomain)
    }

    /// Fetches a single user with hybrid strategy: API first, Realm fallback.
    /// - Parameter id: The user's unique identifier.
    /// - Returns: The `User` if found, `nil` otherwise.
    func fetchOne(id: Int) async throws -> User? {
        if let client = apiClient {
            do {
                let dto: UserDTO = try await retry {
                    try await client.request(.getUser(id: id))
                }
                let user = UserMapper.toDomain(dto)
                try realm.write {
                    let model = UserMapper.toRealm(user)
                    realm.add(model, update: .modified)
                }
                return user
            } catch {
                // API failed — fall through to Realm
            }
        }
        // Offline fallback
        guard let model = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id),
              !model.isDeleted else {
            return nil
        }
        return UserMapper.toDomain(model)
    }

    /// Saves a user to the local Realm store.
    /// - Local-only users (negative ID): saved directly to Realm — jsonplaceholder is fake,
    ///   POSTs are not persisted server-side.
    /// - Users from API (positive ID): saved locally only — jsonplaceholder is read-only.
    /// - Parameter user: The domain `User` entity to persist.
    func save(_ user: User) async throws {
        // Local-only users (negative ID): save directly to Realm.
        // jsonplaceholder is a fake API — it doesn't persist POST/PUT requests.
        // Calling the API would return a mock response with id: 101 that
        // overwrites our local user and gets lost on the next fetchAll().
        if user.id < 0 {
            try realm.write {
                let model = UserMapper.toRealm(user)
                realm.add(model, update: .modified)
            }
            return
        }

        // Users from API (positive ID): save locally only.
        // jsonplaceholder is read-only — POST/PUT are ignored server-side.
        try realm.write {
            let model = UserMapper.toRealm(user)
            realm.add(model, update: .modified)
        }
    }

    /// Performs a logical delete with API attempt.
    /// - Tries DELETE on API (best-effort, jsonplaceholder ignores it).
    /// - Always performs local logical delete (offline-first).
    /// - Parameter id: The user's unique identifier.
    func delete(id: Int) async throws {
        // Best-effort API delete
        if let client = apiClient {
            _ = try? await retry {
                try await client.request(.deleteUser(id: id)) as EmptyDTO
            }
        }
        // Always do local logical delete (offline-first)
        guard let model = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id) else {
            return
        }
        try realm.write {
            model.isDeleted = true
        }
    }

    // MARK: - Private Helpers

    /// Caches an array of domain users to Realm, creating or updating records by primary key.
    /// - Parameter users: Users to cache in Realm.
    private func cacheAll(_ users: [User]) throws {
        try realm.write {
            for user in users {
                let model = UserMapper.toRealm(user)
                realm.add(model, update: .modified)
            }
        }
    }

    /// Retries an async operation with exponential backoff.
    /// - Parameters:
    ///   - maxAttempts: Maximum number of attempts (default: 3).
    ///   - operation: The async operation to retry.
    /// - Returns: The operation's result on success.
    /// - Throws: The last error if all attempts fail.
    private func retry<T>(
        maxAttempts: Int = 3,
        _ operation: @escaping () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        for attempt in 1...maxAttempts {
            do {
                return try await operation()
            } catch {
                lastError = error
                if attempt < maxAttempts {
                    // Exponential backoff: 2s, 4s, 6s
                    let delaySeconds = UInt64(attempt) * 2
                    try? await Task.sleep(nanoseconds: delaySeconds * 1_000_000_000)
                }
            }
        }
        throw lastError!
    }
}

// MARK: - EmptyDTO

/// Empty decodable type used for API responses with no meaningful body (e.g., DELETE).
private struct EmptyDTO: Decodable {}
