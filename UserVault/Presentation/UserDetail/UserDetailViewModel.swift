//
//  UserDetailViewModel.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Owns business logic for viewing a single user's details.
//

import Foundation
import Combine

/// ViewModel for the user detail screen.
/// Receives the user to display and handles edit/delete operations.
final class UserDetailViewModel: ObservableObject {

    // MARK: - Published State

    @Published var user: User
    @Published var isEditing = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isDeleted = false
    @Published var showSuccess = false
    @Published var successMessage: String?

    // MARK: - Editable Bindings

    @Published var editableName: String
    @Published var editableEmail: String
    @Published var editablePhone: String
    @Published var editableCity: String

    // MARK: - Dependencies

    private let repository: UserRepositoryProtocol

    // MARK: - Init

    init(user: User, repository: UserRepositoryProtocol) {
        self.user = user
        self.repository = repository

        // Initialize editable fields from user
        self.editableName = user.name
        self.editableEmail = user.email
        self.editablePhone = user.phone ?? ""
        self.editableCity = user.city
    }

    // MARK: - Computed Properties

    /// Whether coordinates are available for this user.
    var hasCoordinates: Bool {
        user.latitude != nil && user.longitude != nil
    }

    /// Formatted latitude string (e.g., "37.7749").
    var latitudeText: String? {
        user.latitude.map { String(format: "%.4f", $0) }
    }

    /// Formatted longitude string (e.g., "-122.4194").
    var longitudeText: String? {
        user.longitude.map { String(format: "%.4f", $0) }
    }

    /// Whether the phone field has content.
    var hasPhone: Bool {
        !(user.phone?.isEmpty ?? true)
    }

    // MARK: - Public Actions

    /// Enters edit mode, copying current values to editable fields.
    func enterEditMode() {
        editableName = user.name
        editableEmail = user.email
        editablePhone = user.phone ?? ""
        editableCity = user.city
        isEditing = true
    }

    /// Cancels editing and reverts to original values.
    func cancelEditing() {
        isEditing = false
    }

    /// Saves the current editable values back to the user.
    @MainActor
    func saveChanges() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let updatedUser = User(
            id: user.id,
            name: editableName,
            email: editableEmail,
            phone: editablePhone.isEmpty ? nil : editablePhone,
            city: editableCity,
            latitude: user.latitude,
            longitude: user.longitude
        )

        do {
            try await repository.save(updatedUser)
            user = updatedUser
            isEditing = false
            successMessage = "User updated successfully."
            showSuccess = true
        } catch {
            errorMessage = error.userFriendlyMessage
        }
    }

    /// Deletes the current user (logical delete).
    /// Sets `isDeleted = true` so the view can dismiss/navigate back.
    @MainActor
    func deleteUser() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await repository.delete(id: user.id)
            isDeleted = true
        } catch {
            errorMessage = error.userFriendlyMessage
        }
    }
}
