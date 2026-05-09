//
//  UserDTOTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation
import XCTest
@testable import UserVault

final class UserDTOTests: XCTestCase {
    
    func testUserDTODecodesFromJSON() async throws {
        let json = """
        {
            "id": 1,
            "name": "Leanne Graham",
            "username": "Bret",
            "email": "Sincere@april.biz",
            "phone": "1-770-736-0988 x56442",
            "address": {
                "street": "Kulas Light",
                "suite": "Apt. 556",
                "city": "Gwenborough",
                "zipcode": "92998-3874",
                "geo": {
                    "lat": "-37.3159",
                    "lng": "81.1496"
                }
            }
        }
        """.data(using: .utf8)!
        
        let decoder = JSONDecoder()
        let user = try decoder.decode(UserDTO.self, from: json)
        
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.name, "Leanne Graham")
        XCTAssertEqual(user.username, "Bret")
        XCTAssertEqual(user.email, "Sincere@april.biz")
        XCTAssertEqual(user.phone, "1-770-736-0988 x56442")
        XCTAssertEqual(user.address.city, "Gwenborough")
        XCTAssertEqual(user.address.geo.lat, "-37.3159")
    }
    
    func testUserDTOEncodesToJSON() async throws {
        let geo = GeoDTO(lat: "-37.3159", lng: "81.1496")
        let address = AddressDTO(street: "Street", suite: "Suite", city: "City", zipcode: "12345", geo: geo)
        let user = UserDTO(
            id: 1,
            name: "John Doe",
            username: "johnd",
            email: "john@example.com",
            phone: "555-1234",
            address: address
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(user)
        let json = String(data: data, encoding: .utf8)!
        
        XCTAssertTrue(json.contains("John Doe"))
        XCTAssertTrue(json.contains("john@example.com"))
    }
    
    func testUserDTOConformsToEquatable() async throws {
        let geo = GeoDTO(lat: "-37.3159", lng: "81.1496")
        let address = AddressDTO(street: "Street", suite: "Suite", city: "City", zipcode: "12345", geo: geo)
        
        let user1 = UserDTO(id: 1, name: "John", username: "johnd", email: "john@example.com", phone: "555-1234", address: address)
        let user2 = UserDTO(id: 1, name: "John", username: "johnd", email: "john@example.com", phone: "555-1234", address: address)
        let user3 = UserDTO(id: 2, name: "Jane", username: "janed", email: "jane@example.com", phone: "555-5678", address: address)
        
        XCTAssertEqual(user1, user2)
        XCTAssertNotEqual(user1, user3)
    }
}
