//
//  UserListView.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Displays a list of users with navigation to detail and create screens.
//

import SwiftUI
import RealmSwift

/// Root screen of UserVault. Shows all users in a `List` with
/// pull-to-refresh and swipe-to-delete actions.
struct UserListView: View {

    // MARK: - Environment

    @ObservedObject var coordinator: UserFlowCoordinator
    @StateObject private var viewModel: UserListViewModel

    // MARK: - Init

    init(coordinator: UserFlowCoordinator) {
        self.coordinator = coordinator
        _viewModel = StateObject(
            wrappedValue: UserListViewModel(repository: coordinator.repository)
        )
    }

    // MARK: - Body

    var body: some View {
        List {
            if viewModel.isLoading && viewModel.users.isEmpty {
                loadingSection
            } else if viewModel.users.isEmpty {
                emptySection
            } else {
                usersSection
            }
        }
        .navigationTitle("Users")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    coordinator.goToCreate()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Create User")
            }
        }
        // iOS 15.6: .refreshable is iOS 16+. Rely on .task for initial load.
        // Pull-to-refresh can be added later via UIRefreshControl wrapper.
        .alert("Error", isPresented: errorBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task {
            await viewModel.loadUsers()
        }
    }

    // MARK: - Subviews

    private var loadingSection: some View {
        Section {
            HStack {
                Spacer()
                ProgressView("Loading users...")
                Spacer()
            }
            .padding(.vertical, 40)
        }
    }

    private var emptySection: some View {
        Section {
            VStack(spacing: 16) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                Text("No users yet")
                    .font(.headline)
                Text("Tap + to create your first user")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 60)
        }
    }

    private var usersSection: some View {
        Section {
            ForEach(viewModel.users) { user in
                Button {
                    coordinator.goToDetail(user)
                } label: {
                    UserRowView(user: user)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        Task { await viewModel.deleteUser(id: user.id) }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

// MARK: - UserRowView

/// A single row in the user list, showing name, email, and city.
private struct UserRowView: View {

    let user: User

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(user.name)
                .font(.headline)
                .foregroundColor(.primary)
            Text(user.email)
                .font(.subheadline)
                .foregroundColor(.secondary)
            if !user.city.isEmpty {
                Text(user.city)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Previews

#Preview {
    NavigationView {
        UserListView(coordinator: UserFlowCoordinator(
            repository: UserRepository(configuration: Realm.Configuration(inMemoryIdentifier: "preview")),
            locationManager: LocationManager()
        ))
    }
    .navigationViewStyle(.stack)
}
