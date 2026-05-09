//
//  EmailValidator.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Validates email format using RFC 5322 simplified regex pattern.
struct EmailValidator: ValidatorProtocol {
    /// Regex pattern for email validation
    private let pattern = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
    
    /// Localized error message for required email
    private let requiredMessage: String
    
    /// Localized error message for invalid email format
    private let invalidMessage: String
    
    /// Creates an email validator with optional custom error messages.
    /// - Parameters:
    ///   - requiredMessage: Message when email is empty/nil (defaults to localized "Email is required")
    ///   - invalidMessage: Message when email format is invalid (defaults to localized "Invalid email format")
    init(
        requiredMessage: String = "user.validation.email.required".localized,
        invalidMessage: String = "user.validation.email.invalid".localized
    ) {
        self.requiredMessage = requiredMessage
        self.invalidMessage = invalidMessage
    }
    
    /// Validates email format.
    /// - Parameter input: The email string to validate
    /// - Returns: `.success` if valid, `.failure` with error message if invalid
    func validate(_ input: String?) -> ValidationResult {
        guard let email = input, !email.isEmpty else {
            return .failure(field: "email", message: requiredMessage)
        }
        
        let predicate = NSPredicate(format: "SELF MATCHES %@", pattern)
        guard predicate.evaluate(with: email) else {
            return .failure(field: "email", message: invalidMessage)
        }
        
        return .success
    }
}
