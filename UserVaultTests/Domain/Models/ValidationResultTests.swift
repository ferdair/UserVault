//
//  ValidationResultTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class ValidationResultTests: XCTestCase {
    
    func testValidationResultCanBeCreatedWithValidState() async throws {
        let errors: [ValidationError] = []
        let result = ValidationResult(isValid: true, errors: errors)
        
        XCTAssertTrue(result.isValid)
        XCTAssertTrue(result.errors.isEmpty)
    }
    
    func testValidationResultCanBeCreatedWithErrors() async throws {
        let errors = [
            ValidationError(field: "email", message: "Invalid email format"),
            ValidationError(field: "name", message: "Name is required")
        ]
        let result = ValidationResult(isValid: false, errors: errors)
        
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errors.count, 2)
        XCTAssertEqual(result.errors[0].field, "email")
        XCTAssertEqual(result.errors[1].field, "name")
    }
    
    func testValidationResultWithEmptyErrorsIsValid() async throws {
        let result = ValidationResult(isValid: true, errors: [])
        
        XCTAssertTrue(result.isValid)
        XCTAssertEqual(result.errors.count, 0)
    }
    
    func testValidationResultCanAccumulateMultipleErrors() async throws {
        let errors = [
            ValidationError(field: "email", message: "Invalid format"),
            ValidationError(field: "phone", message: "Invalid format"),
            ValidationError(field: "city", message: "Required")
        ]
        let result = ValidationResult(isValid: false, errors: errors)
        
        XCTAssertFalse(result.isValid)
        XCTAssertEqual(result.errors.count, 3)
    }
}
