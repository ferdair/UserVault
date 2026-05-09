//
//  GeoDTO.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// DTO representing geographic coordinates from the API.
struct GeoDTO: Codable, Equatable {
    let lat: String
    let lng: String
}
