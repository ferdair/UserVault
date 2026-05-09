//
//  CompositeValidatorTests.swift
//  UserVaultTests
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import XCTest
@testable import UserVault

final class CompositeValidatorTests: XCTestCase {
    
    func testCompositeValidatorPassesWhenAllPass() async throws {
        let validators: [ValidatorProtocol] = [
            NonEmptyValidator(message: "Required"),
            EmailValidator()
        ]
        let composite = CompositeValidator(validators: validators)
        let result = composite.validate("user@example.com")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testCompositeValidatorFailsOnFirstFailureEmpty() async throws {
        let validators: [ValidatorProtocol] = [
            NonEmptyValidator(message: "Required"),
            EmailValidator()
        ]
        let composite = CompositeValidator(validators: validators)
        let result = composite.validate("")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertEqual(result.errorMessage, "Required")
    }
    
    func testCompositeValidatorFailsOnSecondFailureFormat() async throws {
        let validators: [ValidatorProtocol] = [
            NonEmptyValidator(message: "Required"),
            EmailValidator()
        ]
        let composite = CompositeValidator(validators: validators)
        let result = composite.validate("not-an-email")
        
        XCTAssertFalse(result.isSuccess)
        XCTAssertNotNil(result.errorMessage)
        XCTAssertNotEqual(result.errorMessage, "Required") // Second validator failed
    }
    
    func testCompositeValidatorWithSingleValidatorWorks() async throws {
        let validators: [ValidatorProtocol] = [EmailValidator()]
        let composite = CompositeValidator(validators: validators)
        
        let validResult = composite.validate("user@example.com")
        XCTAssertTrue(validResult.isSuccess)
        
        let invalidResult = composite.validate("invalid")
        XCTAssertFalse(invalidResult.isSuccess)
    }
    
    func testCompositeValidatorWithEmptyArrayPasses() async throws {
        let validators: [ValidatorProtocol] = []
        let composite = CompositeValidator(validators: validators)
        let result = composite.validate("any input")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
    
    func testCompositeValidatorReturnsNilErrorMessageOnSuccess() async throws {
        let validators: [ValidatorProtocol] = [
            NonEmptyValidator(message: "Required"),
            EmailValidator()
        ]
        let composite = CompositeValidator(validators: validators)
        let result = composite.validate("valid@example.com")
        
        XCTAssertTrue(result.isSuccess)
        XCTAssertNil(result.errorMessage)
    }
}
