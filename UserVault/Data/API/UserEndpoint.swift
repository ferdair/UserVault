//
//  UserEndpoint.swift
//  UserVault
//
//  PR 2B.1 — API Protocol + UserEndpoint
//  Defines API endpoints for user CRUD operations.
//

import Foundation

enum UserEndpoint {
    case getUsers
    case getUser(id: Int)
}

// MARK: - Path

extension UserEndpoint {
    var path: String {
        switch self {
        case .getUsers:
            return "/users"
        case .getUser(let id):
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
