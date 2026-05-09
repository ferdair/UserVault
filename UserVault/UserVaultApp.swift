//
//  UserVaultApp.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  PR 4 — API integration: APIClient injected into UserRepository.
//  App entry point. Creates dependencies and injects them into ContentView.
//

import SwiftUI

@main
struct UserVaultApp: App {

    // MARK: - Dependencies

    /// The app's entry-point dependencies, created once and injected downward.
    /// `@StateObject` ensures the coordinator lives for the app's lifetime.
    @StateObject private var coordinator: UserFlowCoordinator = {
        let apiClient = APIClient()
        let repository = UserRepository(apiClient: apiClient)
        return UserFlowCoordinator(repository: repository, locationManager: LocationManager())
    }()

    // MARK: - Body

    var body: some Scene {
        WindowGroup {
            ContentView(coordinator: coordinator)
        }
    }
}
