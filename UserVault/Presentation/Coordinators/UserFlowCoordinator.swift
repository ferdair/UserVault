//
//  UserFlowCoordinator.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Owns navigation flow for all user-facing screens.
//

import SwiftUI
import Combine

/// Owns navigation-trigger methods and state for programmatic navigation.
/// Dependencies are injected via initializer (manual DI).
/// iOS 15.6 compatible: uses `@Published` Bool/Optional state with
/// `NavigationView` + hidden `NavigationLink(isActive:)` triggers.
/// Marked @MainActor because it owns UI navigation state and depends on
/// @MainActor-isolated LocationManager.
@MainActor
final class UserFlowCoordinator: ObservableObject {

    // MARK: - Navigation State

    /// The user selected for detail navigation.
    @Published var selectedUser: User?

    /// Controls whether the detail screen is pushed.
    @Published var showDetail = false

    /// Controls whether the create-user screen is pushed.
    @Published var showCreateUser = false

    // MARK: - Dependencies

    let repository: UserRepositoryProtocol
    let locationManager: LocationManager

    // MARK: - Init

    init(
        repository: UserRepositoryProtocol,
        locationManager: LocationManager
    ) {
        self.repository = repository
        self.locationManager = locationManager
    }

    // MARK: - Navigation Actions

    /// Pushes the UserDetail screen onto the navigation stack.
    /// Sets `selectedUser` first so the destination view receives the correct user.
    func goToDetail(_ user: User) {
        selectedUser = user
        showDetail = true
    }

    /// Pushes the CreateUser screen onto the navigation stack.
    func goToCreate() {
        showCreateUser = true
    }

    /// Pops the currently active screen.
    /// Priority: pops Create first (deeper), then Detail.
    func goBack() {
        if showCreateUser {
            showCreateUser = false
        } else if showDetail {
            showDetail = false
            selectedUser = nil
        }
    }

    /// Returns to the root (UserList) screen by dismissing all pushed screens.
    func goToRoot() {
        showCreateUser = false
        showDetail = false
        selectedUser = nil
    }
}
