//
//  ValidationResult.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Represents the outcome of a validation operation.
/// Contains a validity flag and a collection of validation errors.
struct ValidationResult {
    /// Whether the validation passed (true) or failed (false)
    let isValid: Bool
    
    /// Collection of validation errors encountered during validation
    let errors: [ValidationError]
    
    /// Backward compatibility: returns true if validation succeeded
    var isSuccess: Bool { isValid }
    
    /// Backward compatibility: returns the first error message or nil if valid
    var errorMessage: String? { errors.first?.message }
    
    /// Creates a successful validation result with no errors
    static var success: ValidationResult {
        .init(isValid: true, errors: [])
    }
    
    /// Creates a failed validation result with a single error
    /// - Parameters:
    ///   - field: The field that failed validation
    ///   - message: The error message describing the failure
    /// - Returns: A failed validation result
    static func failure(field: String, message: String) -> ValidationResult {
        .init(isValid: false, errors: [ValidationError(field: field, message: message)])
    }
    
    /// Creates a failed validation result with multiple errors
    /// - Parameter errors: Array of validation errors
    /// - Returns: A failed validation result
    static func failure(_ errors: [ValidationError]) -> ValidationResult {
        .init(isValid: false, errors: errors)
    }
    
    /// Backward compatibility: creates a failed validation result with a message
    /// - Parameter message: The error message
    /// - Returns: A failed validation result with one error (field: "text")
    static func failure(_ message: String) -> ValidationResult {
        .init(isValid: false, errors: [ValidationError(field: "text", message: message)])
    }
}
