//
//  PhoneValidatorTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class PhoneValidatorTests: XCTestCase {
    
    func testEmptyPhonePasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testNilPhonePasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate(nil)
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidUSPhoneFormatPasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("+1-555-123-4567")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidInternationalPhoneFormatPasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("+54-9-11-1234-5678")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidPhoneWithoutCountryCodePasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("555-123-4567")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidPhoneWithSpacesPasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("+1 555 123 4567")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidPhoneWithParenthesesPasses() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("(555) 123-4567")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testValidJsonPlaceholderFormatPasses() async throws {
        // jsonplaceholder uses format: "1-770-736-8031 x56442"
        let validator = PhoneValidator()
        let result = validator.validate("1-770-736-8031 x56442")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testPhoneWithOnlyLettersFails() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("abcdefghij")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
    
    func testPhoneWithSpecialCharactersFails() async throws {
        let validator = PhoneValidator()
        let result = validator.validate("555-123-4567!")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
    }
}
