//
//  CreateUserViewModel.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Owns form state, validation, and creation logic for new users.
//

import Foundation
import Combine
import CoreLocation

/// ViewModel for the Create User screen.
/// Manages form fields, validation, and the save operation.
/// Optionally captures the user's current location on creation.
final class CreateUserViewModel: ObservableObject {

    // MARK: - Published State

    @Published var name = ""
    @Published var email = ""
    @Published var phone = ""
    @Published var city = ""
    @Published var captureLocation = false

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userCreated = false

    // MARK: - Dependencies

    private let repository: UserRepositoryProtocol
    private let locationManager: LocationManager

    // MARK: - Init

    init(
        repository: UserRepositoryProtocol,
        locationManager: LocationManager
    ) {
        self.repository = repository
        self.locationManager = locationManager
    }

    // MARK: - Computed Properties

    /// Basic validation: name, email, and city must be non-empty.
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !email.trimmingCharacters(in: .whitespaces).isEmpty
            && !city.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Public Actions

    /// Creates a new user. Captures location if `captureLocation` is enabled.
    @MainActor
    func createUser() async {
        guard isFormValid else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var latitude: Double?
        var longitude: Double?

        // Capture location if requested
        if captureLocation {
            do {
                let location = try await locationManager.requestLocation()
                latitude = location.coordinate.latitude
                longitude = location.coordinate.longitude
            } catch {
                // Location is optional — log but don't block creation
                errorMessage = error.userFriendlyMessage
            }
        }

        // Generate a temporary negative ID for local-only users.
        // In a real app, the API would assign the ID.
        let newUser = User(
            id: Int.random(in: -1_000_000...(-1)),
            name: name.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            phone: phone.trimmingCharacters(in: .whitespaces).isEmpty
                ? nil
                : phone.trimmingCharacters(in: .whitespaces),
            city: city.trimmingCharacters(in: .whitespaces),
            latitude: latitude,
            longitude: longitude
        )

        do {
            try await repository.save(newUser)
            userCreated = true
            NotificationCenter.default.post(name: .userCreated, object: nil)
        } catch {
            errorMessage = error.userFriendlyMessage
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    /// Posted when a new user is successfully created.
    /// Observers (e.g., UserListViewModel) use this to refresh their data.
    static let userCreated = Notification.Name("com.uservault.userCreated")
}
