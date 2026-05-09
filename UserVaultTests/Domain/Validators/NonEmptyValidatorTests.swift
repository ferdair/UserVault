//
//  NonEmptyValidatorTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class NonEmptyValidatorTests: XCTestCase {
    
    func testNonEmptyStringPasses() async throws {
        let validator = NonEmptyValidator(message: "Field is required")
        let result = validator.validate("John")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testWhitespaceOnlyStringFails() async throws {
        let validator = NonEmptyValidator(message: "Field is required")
        let result = validator.validate("   ")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.errorMessage, "Field is required")
    }
    
    func testEmptyStringFails() async throws {
        let validator = NonEmptyValidator(message: "Field is required")
        let result = validator.validate("")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.errorMessage, "Field is required")
    }
    
    func testNilStringFails() async throws {
        let validator = NonEmptyValidator(message: "Field is required")
        let result = validator.validate(nil)
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.errorMessage, "Field is required")
    }
    
    func testStringWithLeadingTrailingWhitespaceTrimsAndPasses() async throws {
        let validator = NonEmptyValidator(message: "Field is required")
        let result = validator.validate("  John  ")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testCustomErrorMessageIsReturnedOnFailure() async throws {
        let validator = NonEmptyValidator(message: "Name is required")
        let result = validator.validate("")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.errorMessage, "Name is required")
    }
}
