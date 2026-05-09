//
//  ContentView.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Root view that sets up NavigationView and the UserFlowCoordinator.
//

import SwiftUI
import RealmSwift

/// Root container view. Holds the coordinator as a `@StateObject`
/// and uses hidden `NavigationLink(isActive:)` triggers for iOS 15.6
/// programmatic navigation driven by the coordinator.
struct ContentView: View {

    // MARK: - State

    @StateObject var coordinator: UserFlowCoordinator

    // MARK: - Init

    init(coordinator: UserFlowCoordinator) {
        _coordinator = StateObject(wrappedValue: coordinator)
    }

    // MARK: - Body

    var body: some View {
        NavigationView {
            ZStack {
                // Hidden NavigationLinks for coordinator-driven navigation.
                // EmptyView label keeps them invisible; `isActive` bindings
                // sync with the coordinator so setting showDetail/showCreateUser
                // pushes the corresponding screen.
                detailLink
                createLink

                UserListView(coordinator: coordinator)
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Navigation Links

    /// Programmatic link to UserDetailView.
    /// Wraps the optional `selectedUser` safely — the destination is only
    /// resolved when `isActive` becomes true and `selectedUser` is set.
    private var detailLink: some View {
        Group {
            // iOS 15.6: avoid `if let` inside ViewBuilder — requires
            // buildIf(Content?) which is iOS 16+. Use boolean guard
            // with safe force-unwrap instead.
            if coordinator.selectedUser != nil {
                NavigationLink(
                    destination: UserDetailView(user: coordinator.selectedUser!, coordinator: coordinator),
                    isActive: $coordinator.showDetail,
                    label: { EmptyView() }
                )
            }
        }
    }

    /// Programmatic link to CreateUserView.
    private var createLink: some View {
        NavigationLink(
            destination: CreateUserView(coordinator: coordinator),
            isActive: $coordinator.showCreateUser,
            label: { EmptyView() }
        )
    }
}

// MARK: - Previews

#Preview {
    ContentView(coordinator: UserFlowCoordinator(
        repository: UserRepository(configuration: Realm.Configuration(inMemoryIdentifier: "preview")),
        locationManager: LocationManager()
    ))
}
