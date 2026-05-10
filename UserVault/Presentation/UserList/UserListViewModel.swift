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
    @Published var isRefreshing = false
    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let repository: UserRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(repository: UserRepositoryProtocol) {
        self.repository = repository

        // Listen for cross-view refresh triggers (e.g., user created on another screen).
        NotificationCenter.default.publisher(for: .userCreated)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { await self?.refresh() }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public API

    /// Loads users from the repository.
    /// Called on appear (shows fullscreen loading) and on pull-to-refresh
    /// (shows refresh spinner via `refresh()`).
    @MainActor
    func loadUsers() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            users = try await repository.fetchAll()
        } catch {
            errorMessage = error.userFriendlyMessage
        }
    }

    /// Refreshes users for pull-to-refresh.
    /// Uses `isRefreshing` instead of `isLoading` so the UI shows
    /// the refresh spinner rather than a fullscreen overlay.
    @MainActor
    func refresh() async {
        isRefreshing = true
        errorMessage = nil
        defer { isRefreshing = false }

        do {
            users = try await repository.fetchAll()
        } catch {
            errorMessage = error.userFriendlyMessage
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
            errorMessage = error.userFriendlyMessage
        }
    }
}
