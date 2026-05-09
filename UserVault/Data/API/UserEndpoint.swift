//
//  UserEndpoint.swift
//  UserVault
//
//  PR 2B.1 — API Protocol + UserEndpoint
//  PR 4 — Added createUser (POST) + deleteUser (DELETE) endpoints.
//

import Foundation

enum UserEndpoint {
    case getUsers
    case getUser(id: Int)
    case createUser(dto: UserDTO)
    case deleteUser(id: Int)
}

// MARK: - Path

extension UserEndpoint {
    var path: String {
        switch self {
        case .getUsers:
            return "/users"
        case .getUser(let id):
            return "/users/\(id)"
        case .createUser:
            return "/users"
        case .deleteUser(let id):
            return "/users/\(id)"
        }
    }
}

// MARK: - HTTP Method

extension UserEndpoint {
    var method: String {
        switch self {
        case .getUsers, .getUser:
            return "GET"
        case .createUser:
            return "POST"
        case .deleteUser:
            return "DELETE"
        }
    }
}

// MARK: - Headers

extension UserEndpoint {
    var headers: [String: String]? {
        [
            "Content-Type": "application/json"
        ]
    }
}

// MARK: - Body

extension UserEndpoint {
    /// Encoded HTTP body for POST requests. Returns `nil` for GET/DELETE.
    var body: Data? {
        switch self {
        case .createUser(let dto):
            return try? JSONEncoder().encode(dto)
        default:
            return nil
        }
    }
}
