//
//  UserDetailView.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Displays a single user's details with edit and delete actions.
//

import SwiftUI
import RealmSwift

/// Shows full user information with inline editing support.
/// Navigation is managed by the parent coordinator via `goBack()`.
struct UserDetailView: View {

    // MARK: - Environment

    @ObservedObject var coordinator: UserFlowCoordinator
    @StateObject private var viewModel: UserDetailViewModel

    // MARK: - Local State

    @State private var showDeleteConfirmation = false

    // MARK: - Init

    init(user: User, coordinator: UserFlowCoordinator) {
        self.coordinator = coordinator
        _viewModel = StateObject(
            wrappedValue: UserDetailViewModel(
                user: user,
                repository: coordinator.repository
            )
        )
    }

    // MARK: - Body

    var body: some View {
        Form {
            if viewModel.isEditing {
                editingSection
            } else {
                displaySection
            }

            coordinatesSection

            actionsSection
        }
        .navigationTitle(viewModel.isEditing ? "Edit User" : "User Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // iOS 15.6: conditional ToolbarItem (Optional<ToolbarContent>)
            // conformance is iOS 16+. Keep ToolbarItem unconditional;
            // put the conditional inside it instead.
            ToolbarItem(placement: .navigationBarTrailing) {
                if !viewModel.isEditing {
                    Button("Edit") {
                        viewModel.enterEditMode()
                    }
                }
            }
        }
        .alert("Error", isPresented: errorBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("Success", isPresented: $viewModel.showSuccess) {
            Button("OK") { viewModel.showSuccess = false }
        } message: {
            Text(viewModel.successMessage ?? "")
        }
        .alert("Delete User", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                Task { await viewModel.deleteUser() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete \"\(viewModel.user.name)\"? This action cannot be undone.")
        }
        .onChange(of: viewModel.isDeleted) { deleted in
            if deleted { coordinator.goBack() }
        }
    }

    // MARK: - Display Section

    private var displaySection: some View {
        Section("Information") {
            detailRow(label: "Name", value: viewModel.user.name)
            detailRow(label: "Email", value: viewModel.user.email)
            if viewModel.hasPhone {
                detailRow(label: "Phone", value: viewModel.user.phone ?? "")
            }
            detailRow(label: "City", value: viewModel.user.city)
        }
    }

    // MARK: - Editing Section

    private var editingSection: some View {
        Section("Information") {
            TextField("Name", text: $viewModel.editableName)
            TextField("Email", text: $viewModel.editableEmail)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            TextField("Phone (optional)", text: $viewModel.editablePhone)
                .keyboardType(.phonePad)
            TextField("City", text: $viewModel.editableCity)
        }
    }

    // MARK: - Coordinates Section

    @ViewBuilder
    private var coordinatesSection: some View {
        if viewModel.hasCoordinates {
            Section("Location") {
                // iOS 15.6: avoid `if let` inside ViewBuilder — use
                // nil-check with fallback instead.
                if viewModel.latitudeText != nil {
                    detailRow(label: "Latitude", value: viewModel.latitudeText ?? "")
                }
                if viewModel.longitudeText != nil {
                    detailRow(label: "Longitude", value: viewModel.longitudeText ?? "")
                }
            }
        }
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        Section {
            if viewModel.isEditing {
                Button("Save Changes") {
                    Task { await viewModel.saveChanges() }
                }
                .disabled(viewModel.isLoading)

                Button("Cancel", role: .cancel) {
                    viewModel.cancelEditing()
                }
            } else {
                Button("Delete User", role: .destructive) {
                    showDeleteConfirmation = true
                }
                .disabled(viewModel.isLoading)
            }

            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            }
        }
    }

    // MARK: - Detail Row (iOS 15.6 compatible — no LabeledContent)

    /// Replaces `LabeledContent` (iOS 16+) with a simple HStack for iOS 15.6.
    private func detailRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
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

// MARK: - Previews

#Preview {
    NavigationView {
        UserDetailView(
            user: User(id: 1, name: "Leanne Graham", email: "sincere@april.biz", phone: "1-770-736-8031", city: "Gwenborough", latitude: -37.3159, longitude: 81.1496),
            coordinator: UserFlowCoordinator(
                repository: UserRepository(configuration: Realm.Configuration(inMemoryIdentifier: "preview")),
                locationManager: LocationManager()
            )
        )
    }
    .navigationViewStyle(.stack)
}
