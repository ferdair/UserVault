//
//  UserMapperTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class UserMapperTests: XCTestCase {

    // MARK: - DTO → Domain Tests

    func testMapFullDTOToDomain() async throws {
        let geo = GeoDTO(lat: "-34.6037", lng: "-58.3816")
        let address = AddressDTO(
            street: "Av. Corrientes 1234",
            suite: "Piso 5",
            city: "Buenos Aires",
            zipcode: "C1043",
            geo: geo
        )
        let dto = UserDTO(
            id: 1,
            name: "Carlos",
            username: "carlosb",
            email: "carlos@example.com",
            phone: "+54-11-5555-1234",
            address: address
        )

        let user = UserMapper.toDomain(dto)

        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.name, "Carlos")
        XCTAssertEqual(user.email, "carlos@example.com")
        XCTAssertEqual(user.phone, "+54-11-5555-1234")
        XCTAssertEqual(user.city, "Buenos Aires")
        XCTAssertEqual(user.latitude, -34.6037)
        XCTAssertEqual(user.longitude, -58.3816)
    }

    func testMapDTOWithMissingPhoneToDomain() async throws {
        // Note: API always provides phone, but test for robustness
        // We can't test nil phone with new non-optional DTO; test empty string instead
        let address = AddressDTO(
            street: "Test St",
            suite: "",
            city: "Test City",
            zipcode: "00000",
            geo: GeoDTO(lat: "0", lng: "0")
        )
        let dto = UserDTO(
            id: 2,
            name: "Ana",
            username: "ana",
            email: "ana@example.com",
            phone: "",
            address: address
        )

        let user = UserMapper.toDomain(dto)

        XCTAssertEqual(user.id, 2)
        XCTAssertEqual(user.name, "Ana")
        XCTAssertEqual(user.email, "ana@example.com")
        XCTAssertEqual(user.phone, "")
        XCTAssertEqual(user.city, "Test City")
    }

    func testMapDTOWithAddressWithInvalidGeoToDomain() async throws {
        let address = AddressDTO(
            street: "123 Main St",
            suite: "Apt 1",
            city: "New York",
            zipcode: "10001",
            geo: GeoDTO(lat: "not-a-number", lng: "also-invalid")
        )
        let dto = UserDTO(
            id: 3,
            name: "Bob",
            username: "bob",
            email: "bob@example.com",
            phone: "555-1234",
            address: address
        )

        let user = UserMapper.toDomain(dto)

        XCTAssertEqual(user.id, 3)
        XCTAssertEqual(user.name, "Bob")
        XCTAssertEqual(user.city, "New York")
        XCTAssertNil(user.latitude)
        XCTAssertNil(user.longitude)
    }

    func testMapGeoCoordinatesStringToDouble() async throws {
        let geo = GeoDTO(lat: "40.7128", lng: "-74.0060")
        let address = AddressDTO(
            street: "Broadway",
            suite: "",
            city: "New York",
            zipcode: "10001",
            geo: geo
        )
        let dto = UserDTO(
            id: 5,
            name: "Geo User",
            username: "geouser",
            email: "geo@example.com",
            phone: "555-0000",
            address: address
        )

        let user = UserMapper.toDomain(dto)

        XCTAssertEqual(user.latitude, 40.7128)
        XCTAssertEqual(user.longitude, -74.0060)
    }

    func testMapInvalidGeoCoordinatesToNil() async throws {
        let geo = GeoDTO(lat: "not-a-number", lng: "also-invalid")
        let address = AddressDTO(
            street: "Bad Data St",
            suite: "",
            city: "Error City",
            zipcode: "00000",
            geo: geo
        )
        let dto = UserDTO(
            id: 6,
            name: "Bad Geo",
            username: "badgeo",
            email: "badgeo@example.com",
            phone: "555-0000",
            address: address
        )

        let user = UserMapper.toDomain(dto)

        XCTAssertNil(user.latitude)
        XCTAssertNil(user.longitude)
    }

    // MARK: - Domain → DTO Tests

    func testMapDomainToDTO() async throws {
        let user = User(
            id: 7,
            name: "Domain User",
            email: "domain@example.com",
            phone: "777-7777",
            city: "Domain City",
            latitude: 12.34,
            longitude: 56.78
        )

        let dto = UserMapper.toDTO(user)

        XCTAssertEqual(dto.id, 7)
        XCTAssertEqual(dto.name, "Domain User")
        XCTAssertEqual(dto.email, "domain@example.com")
        XCTAssertEqual(dto.phone, "777-7777")
        XCTAssertEqual(dto.address.city, "Domain City")
        XCTAssertEqual(dto.address.street, "")
        XCTAssertEqual(dto.address.suite, "")
        XCTAssertEqual(dto.address.zipcode, "")
        XCTAssertEqual(dto.address.geo.lat, "12.34")
        XCTAssertEqual(dto.address.geo.lng, "56.78")
    }

    func testMapDomainUserWithoutCoordinatesToDTO() async throws {
        let user = User(
            id: 8,
            name: "No Coords",
            email: "nocoords@example.com",
            phone: nil,
            city: "Nowhere",
            latitude: nil,
            longitude: nil
        )

        let dto = UserMapper.toDTO(user)

        XCTAssertEqual(dto.id, 8)
        XCTAssertEqual(dto.name, "No Coords")
        XCTAssertEqual(dto.phone, "")
        XCTAssertEqual(dto.address.city, "Nowhere")
        XCTAssertEqual(dto.address.geo.lat, "0")
        XCTAssertEqual(dto.address.geo.lng, "0")
    }

    // MARK: - Bidirectional Mapping (Roundtrip)

    func testRoundtripDTODomainDTO() async throws {
        let originalDTO = UserDTO(
            id: 9,
            name: "Roundtrip",
            username: "roundtrip",
            email: "roundtrip@example.com",
            phone: "999-9999",
            address: AddressDTO(
                street: "Roundtrip St",
                suite: "Apt 9",
                city: "Roundtrip City",
                zipcode: "99999",
                geo: GeoDTO(lat: "10.0", lng: "-20.0")
            )
        )

        let domain = UserMapper.toDomain(originalDTO)
        let backToDTO = UserMapper.toDTO(domain)

        // Core fields should be preserved
        XCTAssertEqual(backToDTO.id, originalDTO.id)
        XCTAssertEqual(backToDTO.name, originalDTO.name)
        XCTAssertEqual(backToDTO.email, originalDTO.email)
        XCTAssertEqual(backToDTO.phone, originalDTO.phone)
        XCTAssertEqual(backToDTO.address.city, originalDTO.address.city)
        
        // Note: street, suite, zipcode are NOT preserved because Domain User doesn't have these fields
        // This is expected behavior - Domain model only keeps city from address
        XCTAssertEqual(backToDTO.address.street, "")
        XCTAssertEqual(backToDTO.address.suite, "")
        XCTAssertEqual(backToDTO.address.zipcode, "")
        
        // Coordinates should be preserved
        XCTAssertEqual(backToDTO.address.geo.lat, originalDTO.address.geo.lat)
        XCTAssertEqual(backToDTO.address.geo.lng, originalDTO.address.geo.lng)
    }
}
