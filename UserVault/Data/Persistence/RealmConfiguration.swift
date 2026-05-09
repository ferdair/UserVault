//
//  RealmConfiguration.swift
//  UserVault
//
//  PR 2C — Realm Persistence Layer
//  WIP: RealmSwift import commented until SPM configuration is fixed
//

import Foundation
// import RealmSwift  // TODO: Uncomment when RealmSwift SPM is working

/// Centralized Realm configuration for the application.
enum RealmConfiguration {
    /// Provides the default Realm configuration for production use.
    /// Schema version should be incremented when model changes.
    static var `default`: Realm.Configuration {
        Realm.Configuration(
            schemaVersion: 1,
            migrationBlock: { migration, oldSchemaVersion in
                // Handle migrations here as schema evolves
            }
        )
    }

    /// Provides an in-memory Realm configuration for unit testing.
    /// Each identifier creates a separate in-memory instance.
    static func inMemory(identifier: String) -> Realm.Configuration {
        Realm.Configuration(
            inMemoryIdentifier: identifier,
            schemaVersion: 1
        )
    }
}
