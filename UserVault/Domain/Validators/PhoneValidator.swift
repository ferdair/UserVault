//
//  PhoneValidator.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Validates phone number format.
/// Phone field is OPTIONAL — empty/nil values pass validation.
struct PhoneValidator: ValidatorProtocol {
    /// Regex pattern for phone validation
    /// Supports: +1-555-123-4567, (555) 123-4567, +54 9 11 1234 5678, 5551234567
    /// Also supports jsonplaceholder format: 1-770-736-8031 x56442 (extension with 'x')
    /// Flexible pattern: digits, spaces, dashes, parentheses, dots, plus sign, and optional extension
    private let pattern = #"^[\+]?[(]?[0-9]{1,3}[)]?[-\s\.]?[0-9]{1,4}[-\s\.]?[0-9]{1,4}[-\s\.]?[0-9]{1,4}[-\s\.]?[0-9]{1,9}(\s?[xX]\s?[0-9]{1,6})?$"#
    
    /// Localized error message for invalid phone format
    private let invalidMessage: String
    
    /// Creates a phone validator with optional custom error message.
    /// - Parameter invalidMessage: Message when phone format is invalid (defaults to localized "Invalid phone format")
    init(invalidMessage: String = "user.validation.phone.invalid".localized) {
        self.invalidMessage = invalidMessage
    }
    
    /// Validates phone format. Empty/nil values pass (optional field).
    /// - Parameter input: The phone string to validate
    /// - Returns: `.success` if empty or valid format, `.failure` if invalid format
    func validate(_ input: String?) -> ValidationResult {
        // Phone is optional — empty/nil passes
        guard let phone = input, !phone.isEmpty else {
            return .success
        }
        
        let predicate = NSPredicate(format: "SELF MATCHES %@", pattern)
        guard predicate.evaluate(with: phone) else {
            return .failure(field: "phone", message: invalidMessage)
        }
        
        return .success
    }
}
