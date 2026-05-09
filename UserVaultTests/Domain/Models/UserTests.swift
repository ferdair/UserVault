//
//  UserTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class UserTests: XCTestCase {
    
    func testUserCanBeCreatedWithAllProperties() async throws {
        let user = User(
            id: 1,
            name: "John Doe",
            email: "john@example.com",
            phone: "+1-555-123-4567",
            city: "New York",
            latitude: 40.7128,
            longitude: -74.0060
        )
        
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.name, "John Doe")
        XCTAssertEqual(user.email, "john@example.com")
        XCTAssertEqual(user.phone, "+1-555-123-4567")
        XCTAssertEqual(user.city, "New York")
        XCTAssertEqual(user.latitude, 40.7128)
        XCTAssertEqual(user.longitude, -74.0060)
    }
    
    func testUserCanBeCreatedWithNilPhone() async throws {
        let user = User(
            id: 1,
            name: "Jane Doe",
            email: "jane@example.com",
            phone: nil,
            city: "Boston",
            latitude: nil,
            longitude: nil
        )
        
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.name, "Jane Doe")
        XCTAssertEqual(user.email, "jane@example.com")
        XCTAssertNil(user.phone)
        XCTAssertEqual(user.city, "Boston")
        XCTAssertNil(user.latitude)
        XCTAssertNil(user.longitude)
    }
    
    func testUserConformsToEquatable() async throws {
        let user1 = User(
            id: 1,
            name: "John Doe",
            email: "john@example.com",
            phone: nil,
            city: "New York",
            latitude: nil,
            longitude: nil
        )
        
        let user2 = User(
            id: 1,
            name: "John Doe",
            email: "john@example.com",
            phone: nil,
            city: "New York",
            latitude: nil,
            longitude: nil
        )
        
        let user3 = User(
            id: 2,
            name: "John Doe",
            email: "john@example.com",
            phone: nil,
            city: "New York",
            latitude: nil,
            longitude: nil
        )
        
        XCTAssertEqual(user1, user2)
        XCTAssertNotEqual(user1, user3)
    }
    
    func testUserConformsToIdentifiable() async throws {
        let user = User(
            id: 42,
            name: "Test User",
            email: "test@example.com",
            phone: nil,
            city: "Test City",
            latitude: nil,
            longitude: nil
        )
        
        XCTAssertEqual(user.id, 42)
    }
}
