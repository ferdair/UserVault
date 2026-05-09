//
//  UserEndpointTests.swift
//  UserVaultTests
//
//  PR 2B.1 — API Protocol + UserEndpoint
//  Strict TDD: Tests written BEFORE implementation.
//

import XCTest
@testable import UserVault

final class UserEndpointTests: XCTestCase {

    // MARK: - getUsers

    func testGetUsersPath() async throws {
        let endpoint = UserEndpoint.getUsers
        XCTAssertEqual(endpoint.path, "/users")
    }

    func testGetUsersMethod() async throws {
        let endpoint = UserEndpoint.getUsers
        XCTAssertEqual(endpoint.method, "GET")
    }

    func testGetUsersHeaders() async throws {
        let endpoint = UserEndpoint.getUsers
        XCTAssertEqual(endpoint.headers?["Content-Type"], "application/json")
    }

    // MARK: - getUser(id:)

    func testGetUserPathWithId() async throws {
        let endpoint = UserEndpoint.getUser(id: 42)
        XCTAssertEqual(endpoint.path, "/users/42")
    }

    func testGetUserPathWithDifferentId() async throws {
        let endpoint = UserEndpoint.getUser(id: 7)
        XCTAssertEqual(endpoint.path, "/users/7")
    }

    func testGetUserMethod() async throws {
        let endpoint = UserEndpoint.getUser(id: 1)
        XCTAssertEqual(endpoint.method, "GET")
    }

    func testGetUserHeaders() async throws {
        let endpoint = UserEndpoint.getUser(id: 1)
        XCTAssertEqual(endpoint.headers?["Content-Type"], "application/json")
    }
}
