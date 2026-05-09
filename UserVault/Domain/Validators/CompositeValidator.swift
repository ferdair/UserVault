//
//  CompositeValidator.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Composes multiple validators to run in sequence.
/// Returns the first failure encountered, or success if all validators pass.
struct CompositeValidator: ValidatorProtocol {
    /// Array of validators to run in sequence
    private let validators: [ValidatorProtocol]
    
    /// Creates a composite validator with multiple validators.
    /// - Parameter validators: Array of validators to compose
    init(validators: [ValidatorProtocol]) {
        self.validators = validators
    }
    
    /// Runs all validators in sequence and returns the first failure.
    /// - Parameter input: The string to validate
    /// - Returns: `.success` if all pass, `.failure` with first error message
    func validate(_ input: String?) -> ValidationResult {
        for validator in validators {
            let result = validator.validate(input)
            if !result.isValid {
                return result
            }
        }
        
        return .success
    }
}
