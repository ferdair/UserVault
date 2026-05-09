//
//  ValidationError.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Represents a single validation error for a specific field.
/// Conforms to `Equatable` for testing and comparison.
struct ValidationError: Equatable {
    /// The field name that failed validation (e.g., "email", "name", "phone")
    let field: String
    
    /// Human-readable error message describing the validation failure
    let message: String
}
