//
//  UserListViewModel.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Owns business logic for the user list screen.
//

import Foundation
import Combine

/// ViewModel for the user list screen.
/// Fetches users from the repository and exposes them as `@Published`.
/// Handles delete operations and coordinates loading/error states.
final class UserListViewModel: ObservableObject {

    // MARK: - Published State

    @Published var users: [User] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let repository: UserRepositoryProtocol

    // MARK: - Init

    init(repository: UserRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Public API

    /// Loads users from the repository.
    /// Called on appear and on pull-to-refresh.
    @MainActor
    func loadUsers() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            users = try await repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Deletes a user by ID (logical delete via repository).
    /// Removes the user from the local array optimistically.
    /// - Parameter id: The user's unique identifier.
    @MainActor
    func deleteUser(id: Int) async {
        do {
            try await repository.delete(id: id)
            users.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
