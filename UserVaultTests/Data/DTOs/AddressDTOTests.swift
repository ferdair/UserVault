//
//  AddressDTOTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation
import XCTest
@testable import UserVault

final class AddressDTOTests: XCTestCase {
    
    func testAddressDTODecodesFromJSON() async throws {
        let json = """
        {
            "street": "Kulas Light",
            "suite": "Apt. 556",
            "city": "Gwenborough",
            "zipcode": "92998-3874",
            "geo": {
                "lat": "-37.3159",
                "lng": "81.1496"
            }
        }
        """.data(using: .utf8)!
        
        let decoder = JSONDecoder()
        let address = try decoder.decode(AddressDTO.self, from: json)
        
        XCTAssertEqual(address.street, "Kulas Light")
        XCTAssertEqual(address.suite, "Apt. 556")
        XCTAssertEqual(address.city, "Gwenborough")
        XCTAssertEqual(address.zipcode, "92998-3874")
        XCTAssertEqual(address.geo.lat, "-37.3159")
        XCTAssertEqual(address.geo.lng, "81.1496")
    }
    
    func testAddressDTOEncodesToJSON() async throws {
        let geo = GeoDTO(lat: "-37.3159", lng: "81.1496")
        let address = AddressDTO(
            street: "Kulas Light",
            suite: "Apt. 556",
            city: "Gwenborough",
            zipcode: "92998-3874",
            geo: geo
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(address)
        let json = String(data: data, encoding: .utf8)!
        
        XCTAssertTrue(json.contains("Kulas Light"))
        XCTAssertTrue(json.contains("Gwenborough"))
    }
    
    func testAddressDTOConformsToEquatable() async throws {
        let geo1 = GeoDTO(lat: "-37.3159", lng: "81.1496")
        let geo2 = GeoDTO(lat: "-37.3159", lng: "81.1496")
        let geo3 = GeoDTO(lat: "40.7128", lng: "-74.0060")
        
        let address1 = AddressDTO(street: "Street", suite: "Suite", city: "City", zipcode: "12345", geo: geo1)
        let address2 = AddressDTO(street: "Street", suite: "Suite", city: "City", zipcode: "12345", geo: geo2)
        let address3 = AddressDTO(street: "Street", suite: "Suite", city: "City", zipcode: "12345", geo: geo3)
        
        XCTAssertEqual(address1, address2)
        XCTAssertNotEqual(address1, address3)
    }
}
