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

    // MARK: - Local State

    @State private var showDeleteConfirmation = false
    @State private var userToDelete: User?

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
            } else if !viewModel.isLoading && viewModel.users.isEmpty {
                emptySection
            } else {
                usersSection
            }
        }
        .background(PullToRefresh(
            isRefreshing: $viewModel.isRefreshing,
            onRefresh: { Task { await viewModel.refresh() } }
        ))
        .navigationTitle("Users")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    coordinator.goToCreate()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Create User")
                .disabled(viewModel.isLoading || viewModel.isRefreshing)
            }
        }
        .alert("Error", isPresented: errorBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("Delete User", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                if let user = userToDelete {
                    Task { await viewModel.deleteUser(id: user.id) }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            if let user = userToDelete {
                Text("Are you sure you want to delete \"\(user.name)\"? This action cannot be undone.")
            }
        }
        .task {
            await viewModel.loadUsers()
        }
        .onChange(of: coordinator.showCreateUser) { showing in
            if !showing {
                Task { await viewModel.refresh() }
            }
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
                        userToDelete = user
                        showDeleteConfirmation = true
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

// MARK: - Pull-to-Refresh (iOS 15.6 Compatible)

/// Adds a `UIRefreshControl` to the underlying `UITableView` of a SwiftUI `List`.
/// Required because `.refreshable` is iOS 16+.
private struct PullToRefresh: UIViewRepresentable {
    @Binding var isRefreshing: Bool
    let onRefresh: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(isRefreshing: $isRefreshing, onRefresh: onRefresh)
    }

    func makeUIView(context: Context) -> UIView {
        UIView()
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard let tableView = findTableView(from: uiView) else { return }

        // Lazily create the refresh control.
        if tableView.refreshControl == nil {
            let refreshControl = UIRefreshControl()
            refreshControl.addTarget(
                context.coordinator,
                action: #selector(Coordinator.handleRefresh),
                for: .valueChanged
            )
            tableView.refreshControl = refreshControl
            context.coordinator.refreshControl = refreshControl
        }

        // Sync isRefreshing binding with the UIRefreshControl.
        if isRefreshing {
            if !(tableView.refreshControl?.isRefreshing ?? false) {
                tableView.refreshControl?.beginRefreshing()
            }
        } else {
            tableView.refreshControl?.endRefreshing()
        }
    }

    /// Walks up the view hierarchy from the background view to locate the
    /// `UITableView` backing the SwiftUI `List`.
    private func findTableView(from view: UIView) -> UITableView? {
        var current: UIView? = view.superview
        while let parent = current {
            if let found = searchSubviews(for: UITableView.self, in: parent) {
                return found
            }
            current = parent.superview
        }
        return nil
    }

    private func searchSubviews<T: UIView>(for type: T.Type, in view: UIView) -> T? {
        for subview in view.subviews {
            if let match = subview as? T {
                return match
            }
            if let found = searchSubviews(for: type, in: subview) {
                return found
            }
        }
        return nil
    }

    final class Coordinator: NSObject {
        @Binding var isRefreshing: Bool
        let onRefresh: () -> Void
        weak var refreshControl: UIRefreshControl?

        init(isRefreshing: Binding<Bool>, onRefresh: @escaping () -> Void) {
            self._isRefreshing = isRefreshing
            self.onRefresh = onRefresh
        }

        @objc func handleRefresh() {
            onRefresh()
        }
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
