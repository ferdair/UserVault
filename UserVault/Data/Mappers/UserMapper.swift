//
//  UserMapper.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

/// Static mapper for converting between DTO and Domain representations of User.
/// Realm mapping methods will be added in task 2.8 when UserRealmModel is created.
/// All mapping functions are pure — no side effects, deterministic for same input.
struct UserMapper {
    
    // MARK: - DTO → Domain
    
    /// Converts an API UserDTO to a domain User entity.
    /// - Parameter dto: The DTO from the API response
    /// - Returns: A domain User entity
    static func toDomain(_ dto: UserDTO) -> User {
        let city = dto.address.city
        let latString = dto.address.geo.lat
        let lngString = dto.address.geo.lng
        let latitude = Double(latString)
        let longitude = Double(lngString)
        
        return User(
            id: dto.id,
            name: dto.name,
            email: dto.email,
            phone: dto.phone,
            city: city,
            latitude: latitude,
            longitude: longitude
        )
    }
    
    // MARK: - Domain → DTO
    
    /// Converts a domain User entity to an API UserDTO.
    /// - Parameter user: The domain User entity
    /// - Returns: A UserDTO ready for API serialization
    static func toDTO(_ user: User) -> UserDTO {
        let geo: GeoDTO = {
            let lat = user.latitude.map { String($0) } ?? "0"
            let lng = user.longitude.map { String($0) } ?? "0"
            return GeoDTO(lat: lat, lng: lng)
        }()
        
        let address = AddressDTO(
            street: "",
            suite: "",
            city: user.city,
            zipcode: "",
            geo: geo
        )
        
        return UserDTO(
            id: user.id,
            name: user.name,
            username: "",
            email: user.email,
            phone: user.phone ?? "",
            address: address
        )
    }
}
