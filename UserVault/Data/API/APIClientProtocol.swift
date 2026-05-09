//
//  APIClientProtocol.swift
//  UserVault
//
//  PR 2B.1 — API Protocol + UserEndpoint
//  Protocol contract for API communication (Alamofire-backed implementation in PR 2B.2).
//

import Foundation

protocol APIClientProtocol {
    /// Base URL of the JSON API.
    var baseURL: String { get }

    /// Performs an API request for the given endpoint and decodes the response.
    /// - Parameter endpoint: The `UserEndpoint` defining path, method, and headers.
    /// - Returns: A decoded instance of `T`.
    func request<T: Decodable>(_ endpoint: UserEndpoint) async throws -> T
}
