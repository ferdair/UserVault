//
//  EmailValidatorTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class EmailValidatorTests: XCTestCase {
    
    func testValidStandardEmailPasses() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user@example.com")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidEmailWithSubdomainPasses() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user@mail.example.com")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidEmailWithPlusSignPasses() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user+tag@example.com")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testInvalidEmailWithoutAtSymbolFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate("invalid-email")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testInvalidEmailWithoutDomainFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user@")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testInvalidEmailWithoutTLDFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user@example")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testEmptyEmailFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate("")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testNilEmailFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate(nil)
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testEmailWithSpacesFails() async throws {
        let validator = EmailValidator()
        let result = validator.validate("user @example.com")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
}
