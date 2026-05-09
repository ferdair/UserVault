//
//  NonEmptyValidator.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Validates that a text field is not empty.
/// Trims whitespace before checking.
struct NonEmptyValidator: ValidatorProtocol {
    /// Error message to display when validation fails
    private let message: String
    
    /// Creates a non-empty validator with a custom error message.
    /// - Parameter message: The error message to display when field is empty
    init(message: String) {
        self.message = message
    }
    
    /// Validates that the input is not empty or nil.
    /// - Parameter input: The string to validate
    /// - Returns: `.success` if non-empty, `.failure` with message if empty
    func validate(_ input: String?) -> ValidationResult {
        guard let text = input, !text.trimmingCharacters(in: .whitespaces).isEmpty else {
            return .failure(field: "text", message: message)
        }
        
        return .success
    }
}
