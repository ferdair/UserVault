//
//  CreateUserView.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Form for creating a new user with optional location capture.
//

import SwiftUI
import RealmSwift

/// Displays a form to create a new user.
/// On successful creation, navigates back via the coordinator.
struct CreateUserView: View {

    // MARK: - Environment

    @ObservedObject var coordinator: UserFlowCoordinator
    @StateObject private var viewModel: CreateUserViewModel

    // MARK: - Init

    init(coordinator: UserFlowCoordinator) {
        self.coordinator = coordinator
        _viewModel = StateObject(
            wrappedValue: CreateUserViewModel(
                repository: coordinator.repository,
                locationManager: coordinator.locationManager
            )
        )
    }

    // MARK: - Body

    var body: some View {
        Form {
            personalInfoSection
            locationSection
            actionsSection
        }
        .navigationTitle("New User")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: errorBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.userCreated) { created in
            if created { coordinator.goBack() }
        }
    }

    // MARK: - Personal Info Section

    private var personalInfoSection: some View {
        Section("Personal Information") {
            TextField("Name", text: $viewModel.name)
                .textContentType(.name)

            TextField("Email", text: $viewModel.email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)

            TextField("Phone (optional)", text: $viewModel.phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)

            TextField("City", text: $viewModel.city)
                .textContentType(.addressCity)
        }
    }

    // MARK: - Location Section

    private var locationSection: some View {
        Section {
            Toggle("Capture current location", isOn: $viewModel.captureLocation)
        } footer: {
            Text("Saves your GPS coordinates with this user record.")
        }
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        Section {
            Button {
                Task { await viewModel.createUser() }
            } label: {
                HStack {
                    Spacer()
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Create User")
                    }
                    Spacer()
                }
            }
            .disabled(!viewModel.isFormValid || viewModel.isLoading)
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
        CreateUserView(coordinator: UserFlowCoordinator(
            repository: UserRepository(configuration: Realm.Configuration(inMemoryIdentifier: "preview")),
            locationManager: LocationManager()
        ))
    }
    .navigationViewStyle(.stack)
}
