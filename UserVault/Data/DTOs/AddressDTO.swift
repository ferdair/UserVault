//
//  AddressDTO.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// DTO representing a user's address from the API.
struct AddressDTO: Codable, Equatable {
    let street: String
    let suite: String
    let city: String
    let zipcode: String
    let geo: GeoDTO
}
