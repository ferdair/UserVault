//
//  APIClient.swift
//  UserVault
//
//  PR 2B.2 — APIClient with Alamofire (RED phase: skeleton only)
//  Tests must compile before GREEN implementation.
//

import Foundation
import Alamofire

// MARK: - Errors

/// Errors thrown by the API client layer.
enum APIClientError: Error, Equatable {
    case invalidURL
    case httpError(statusCode: Int)
    case networkError
    case decodingError
}

// MARK: - APIClient

/// Alamofire-backed implementation of `APIClientProtocol`.
/// Uses `Session` for dependency injection to enable unit testing via `MockURLProtocol`.
final class APIClient: APIClientProtocol {

    // MARK: - Properties

    let baseURL: String
    private let session: Session

    // MARK: - Init

    /// Creates a new API client.
    /// - Parameters:
    ///   - baseURL: Base URL of the JSON API. Defaults to jsonplaceholder.
    ///   - session: Alamofire `Session` for networking. Inject a custom session for testing.
    init(
        baseURL: String = "https://jsonplaceholder.typicode.com",
        session: Session = .default
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    // MARK: - APIClientProtocol

    func request<T: Decodable>(_ endpoint: UserEndpoint) async throws -> T {
        guard let url = URL(string: baseURL + endpoint.path) else {
            throw APIClientError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        if let headers = endpoint.headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }

        do {
            let response = try await session.request(request).validate(statusCode: 200..<300).serializingData().value
            
            do {
                let decoded = try JSONDecoder().decode(T.self, from: response)
                return decoded
            } catch {
                throw APIClientError.decodingError
            }
        } catch let error as AFError {
            if let statusCode = error.responseCode {
                throw APIClientError.httpError(statusCode: statusCode)
            }
            throw APIClientError.networkError
        } catch {
            throw APIClientError.networkError
        }
    }
}
