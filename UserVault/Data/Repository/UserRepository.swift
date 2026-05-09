//
//  UserRepository.swift
//  UserVault
//
//  PR 2C — Realm Persistence Layer
//  GREEN phase: Full implementation driven by tests.
//

import Foundation
import RealmSwift

/// Realm-backed implementation of `UserRepositoryProtocol`.
/// Uses logical delete pattern: `delete(id:)` sets `isDeleted = true`.
/// Records remain in Realm for audit trail purposes.
final class UserRepository: UserRepositoryProtocol {

    // MARK: - Dependencies

    private let configuration: Realm.Configuration
    private let realm: Realm

    // MARK: - Init

    /// Creates a new repository with the given Realm configuration.
    /// - Parameter configuration: Realm configuration. Defaults to `RealmConfiguration.default`.
    init(configuration: Realm.Configuration = RealmConfiguration.default) {
        self.configuration = configuration
        // Force-unwrap is acceptable here: if Realm cannot be opened, the app cannot function.
        // In tests, this uses an in-memory Realm which never fails.
        self.realm = try! Realm(configuration: configuration)
    }

    // MARK: - UserRepositoryProtocol

    /// Fetches all non-deleted users from Realm, mapped to domain entities.
    func fetchAll() async throws -> [User] {
        let results = realm.objects(UserRealmModel.self).filter("isDeleted == false")
        return results.map(UserMapper.toDomain)
    }

    /// Fetches a single user by primary key.
    /// Returns `nil` if the user does not exist or is logically deleted.
    func fetchOne(id: Int) async throws -> User? {
        guard let model = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id),
              !model.isDeleted else {
            return nil
        }
        return UserMapper.toDomain(model)
    }

    /// Saves a domain User to Realm.
    /// If a user with the same ID already exists, it is updated in place.
    /// If no user with that ID exists, a new record is created.
    func save(_ user: User) async throws {
        try realm.write {
            if let existing = realm.object(ofType: UserRealmModel.self, forPrimaryKey: user.id) {
                // Update existing record — preserves isDeleted if previously set
                UserMapper.toRealm(user, existing: existing)
                realm.add(existing, update: .modified)
            } else {
                // Create new record
                let model = UserMapper.toRealm(user)
                realm.add(model, update: .modified)
            }
        }
    }

    /// Performs a logical delete: sets `isDeleted = true` on the matching record.
    /// If no user exists with the given ID, this is a no-op (idempotent delete).
    func delete(id: Int) async throws {
        guard let model = realm.object(ofType: UserRealmModel.self, forPrimaryKey: id) else {
            return // Idempotent: deleting non-existent user is not an error
        }
        try realm.write {
            model.isDeleted = true
        }
    }
}
