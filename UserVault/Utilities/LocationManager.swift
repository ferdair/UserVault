//
//  LocationManager.swift
//  UserVault
//
//  PR 3 — Presentation Layer
//  Wraps CLLocationManager for async/await location capture.
//

import Foundation
import Combine
import CoreLocation

/// Manages location services and exposes the user's current coordinates.
/// Follows iOS 15.6 patterns with @MainActor + async/await.
@MainActor
final class LocationManager: NSObject, ObservableObject {

    // MARK: - Published State

    @Published private(set) var currentLocation: CLLocation?
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var error: Error?

    // MARK: - Dependencies

    private let locationManager: CLLocationManager

    /// Async stream continuation for `requestLocation()`.
    private var continuation: CheckedContinuation<CLLocation, Error>?

    // MARK: - Init

    init(locationManager: CLLocationManager = CLLocationManager()) {
        self.locationManager = locationManager
        super.init()
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    // MARK: - Public API

    /// Requests one-time location authorization and returns the current location.
    /// - Returns: The current `CLLocation` with coordinates.
    /// - Throws: `LocationError` if authorization is denied or location unavailable.
    func requestLocation() async throws -> CLLocation {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            switch authorizationStatus {
            case .notDetermined:
                locationManager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                locationManager.requestLocation()
            case .denied, .restricted:
                continuation.resume(throwing: LocationError.authorizationDenied)
                self.continuation = nil
            @unknown default:
                locationManager.requestWhenInUseAuthorization()
            }
        }
    }

    /// Returns the latitude/longitude as a tuple if available. Nil otherwise.
    var coordinates: (latitude: Double, longitude: Double)? {
        guard let location = currentLocation else { return nil }
        return (location.coordinate.latitude, location.coordinate.longitude)
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            // If we have a pending request, trigger the location fetch
            if continuation != nil {
                manager.requestLocation()
            }
        case .denied, .restricted:
            continuation?.resume(throwing: LocationError.authorizationDenied)
            continuation = nil
        case .notDetermined:
            break // Wait for user response
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        continuation?.resume(returning: location)
        continuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        self.error = error
        continuation?.resume(throwing: error)
        continuation = nil
    }
}

// MARK: - LocationError

enum LocationError: LocalizedError {
    case authorizationDenied

    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return "Location access denied. Please enable it in Settings."
        }
    }
}
