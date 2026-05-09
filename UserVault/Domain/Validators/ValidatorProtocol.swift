//
//  ValidatorProtocol.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Protocol defining the contract for field validators.
/// Validators are pure functions — no state, no UI dependencies.
protocol ValidatorProtocol {
    /// Validates the given input string.
    /// - Parameter input: The string to validate (may be nil)
    /// - Returns: A `ValidationResult` indicating success or failure
    func validate(_ input: String?) -> ValidationResult
}
