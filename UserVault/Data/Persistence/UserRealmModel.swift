//
//  UserRealmModel.swift
//  UserVault
//
//  PR 2C — Realm Persistence Layer
//  RED phase: Skeleton only. Full properties will be verified by tests.
//

import Foundation
import RealmSwift

/// Realm object representing a persisted user.
/// Uses logical delete via `isDeleted` flag instead of physical removal.
class UserRealmModel: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: Int
    @Persisted var name: String = ""
    @Persisted var email: String = ""
    @Persisted var phone: String?
    @Persisted var city: String = ""
    @Persisted var latitude: Double?
    @Persisted var longitude: Double?
    @Persisted var isDeleted: Bool = false
}
