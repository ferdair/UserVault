//
//  Error+UserFriendly.swift
//  UserVault
//
//  PR 5 — Polish and UI Refinements
//  Maps technical errors to user-friendly messages for alerts.
//

import Foundation

extension Error {

    /// Returns a user-friendly description suitable for display in UI alerts.
    /// Maps known error types (APIClientError, LocationError, URLError) to
    /// human-readable messages and falls back to a generic message for
    /// unexpected errors.
    var userFriendlyMessage: String {
        // Check APIClientError first — our own domain errors.
        if let apiError = self as? APIClientError {
            switch apiError {
            case .invalidURL:
                return "The request could not be completed. Please try again."
            case .httpError(let statusCode):
                if statusCode == 404 {
                    return "The requested data could not be found. It may have been deleted."
                } else if statusCode >= 500 {
                    return "The server encountered an error. Please try again later."
                } else {
                    return "Something went wrong (error \(statusCode)). Please try again."
                }
            case .networkError:
                return "No internet connection. Please check your network and try again."
            case .decodingError:
                return "Unexpected response from the server. Please try again."
            }
        }

        // Check LocationError for location-specific messages.
        if let locationError = self as? LocationError {
            return locationError.errorDescription ?? "Location services unavailable."
        }

        // Check URLError for network-specific user-friendly messages.
        let nsError = self as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorTimedOut:
                return "The request timed out. Please check your connection and try again."
            case NSURLErrorNotConnectedToInternet,
                 NSURLErrorNetworkConnectionLost:
                return "No internet connection. Please check your network and try again."
            case NSURLErrorCannotConnectToHost:
                return "Unable to connect to the server. Please try again later."
            case NSURLErrorDNSLookupFailed:
                return "Unable to reach the server. Please check your internet connection."
            default:
                break
            }
        }

        // Fallback: use localizedDescription but guard against overly technical messages.
        let raw = localizedDescription
        if raw.count > 120 || raw.contains("0x") {
            return "Something went wrong. Please try again."
        }
        return raw
    }
}
