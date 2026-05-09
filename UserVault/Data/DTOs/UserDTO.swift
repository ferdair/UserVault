//
//  UserDTO.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Data Transfer Object representing a user from the jsonplaceholder API.
/// Matches the full API response structure exactly for reliable decoding:
/// https://jsonplaceholder.typicode.com/users
struct UserDTO: Codable, Equatable {
    /// Unique user identifier
    let id: Int

    /// User's full name
    let name: String

    /// User's unique username handle
    let username: String

    /// User's email address
    let email: String

    /// User's phone number
    let phone: String

    /// User's address (always present in API response)
    let address: AddressDTO
}
