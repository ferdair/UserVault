//
//  ValidationErrorTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class ValidationErrorTests: XCTestCase {
    
    func testValidationErrorCanBeCreatedWithFieldAndMessage() async throws {
        let error = ValidationError(field: "email", message: "Invalid email format")
        
        XCTAssertEqual(error.field, "email")
        XCTAssertEqual(error.message, "Invalid email format")
    }
    
    func testValidationErrorConformsToEquatable() async throws {
        let error1 = ValidationError(field: "email", message: "Invalid format")
        let error2 = ValidationError(field: "email", message: "Invalid format")
        let error3 = ValidationError(field: "email", message: "Required")
        let error4 = ValidationError(field: "phone", message: "Invalid format")
        
        XCTAssertEqual(error1, error2)
        XCTAssertNotEqual(error1, error3)
        XCTAssertNotEqual(error1, error4)
    }
    
    func testValidationErrorCanRepresentDifferentFields() async throws {
        let emailError = ValidationError(field: "email", message: "Invalid format")
        let nameError = ValidationError(field: "name", message: "Required")
        let phoneError = ValidationError(field: "phone", message: "Invalid format")
        
        XCTAssertEqual(emailError.field, "email")
        XCTAssertEqual(nameError.field, "name")
        XCTAssertEqual(phoneError.field, "phone")
    }
    
    func testValidationErrorMessageIsPreserved() async throws {
        let error = ValidationError(field: "city", message: "City is required for this operation")
        
        XCTAssertEqual(error.message, "City is required for this operation")
    }
}
