//
//  User.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Domain model representing a user entity.
/// Conforms to `Identifiable` for SwiftUI integration and `Equatable` for testing.
struct User: Identifiable, Equatable {
    /// Unique identifier for the user
    let id: Int
    
    /// User's full name
    var name: String
    
    /// User's email address
    var email: String
    
    /// User's phone number (optional)
    var phone: String?
    
    /// User's city
    var city: String
    
    /// Latitude coordinate (optional, for location features)
    var latitude: Double?
    
    /// Longitude coordinate (optional, for location features)
    var longitude: Double?
}
