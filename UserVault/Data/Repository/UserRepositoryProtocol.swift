//
//  UserRepositoryProtocol.swift
//  UserVault
//
//  PR 2C — Realm Persistence Layer
//  Protocol defining the user repository contract.
//

import Foundation

/// Protocol for persisting and retrieving User entities.
/// All methods use async/await for consistency with the data layer.
protocol UserRepositoryProtocol {
    /// Fetches all non-deleted users from local persistence.
    /// - Returns: Array of `User` domain entities (isDeleted=false only).
    func fetchAll() async throws -> [User]

    /// Fetches a single user by ID.
    /// - Parameter id: The user's unique identifier.
    /// - Returns: The `User` if found, `nil` otherwise.
    func fetchOne(id: Int) async throws -> User?

    /// Saves a user to local persistence. Creates or updates based on ID.
    /// - Parameter user: The domain `User` entity to persist.
    func save(_ user: User) async throws

    /// Performs a logical delete by setting `isDeleted = true`.
    /// - Parameter id: The user's unique identifier.
    func delete(id: Int) async throws
}
