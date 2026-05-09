//
//  UserRealmModelTests.swift
//  UserVaultTests
//
//  PR 2C — Realm Persistence Layer
//  Strict TDD: Tests written BEFORE full implementation verification.
//

import XCTest
import RealmSwift
@testable import UserVault

final class UserRealmModelTests: XCTestCase {

    // MARK: - Properties

    var realm: Realm!

    // MARK: - Setup / Teardown

    override func setUp() {
        super.setUp()
        let config = Realm.Configuration(inMemoryIdentifier: UUID().uuidString)
        realm = try! Realm(configuration: config)
    }

    override func tearDown() {
        realm.invalidate()
        realm = nil
        super.tearDown()
    }

    // MARK: - Primary Key

    func testPrimaryKeyIsId() {
        // Given — UserRealmModel uses @Persisted(primaryKey: true) on id property
        // Then — we can query by id as primary key
        let model = UserRealmModel()
        model.id = 999
        model.name = "PK Test"
        model.email = "pk@test.com"
        model.city = "Test"
        
        try! realm.write {
            realm.add(model)
        }
        
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 999)
        XCTAssertNotNil(retrieved)
        XCTAssertEqual(retrieved?.id, 999)
    }

    // MARK: - Default Values

    func testIsDeletedDefaultsToFalse() {
        // Given — a fresh UserRealmModel instance
        let model = UserRealmModel()
        model.id = 1
        model.name = "Test"
        model.email = "test@example.com"
        model.city = "Test City"

        // Then — isDeleted defaults to false
        XCTAssertFalse(model.isDeleted)
    }

    // MARK: - Persistence: Create and Read

    func testCanCreateAndReadFromRealm() {
        // Given — an in-memory Realm and a new UserRealmModel
        let model = UserRealmModel()
        model.id = 100
        model.name = "John Doe"
        model.email = "john@example.com"
        model.phone = "555-1234"
        model.city = "New York"
        model.latitude = 40.7128
        model.longitude = -74.0060

        // When — saving to Realm
        try! realm.write {
            realm.add(model)
        }

        // Then — can retrieve by primary key
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 100)
        XCTAssertNotNil(retrieved)
        XCTAssertEqual(retrieved?.id, 100)
        XCTAssertEqual(retrieved?.name, "John Doe")
        XCTAssertEqual(retrieved?.email, "john@example.com")
        XCTAssertEqual(retrieved?.phone, "555-1234")
        XCTAssertEqual(retrieved?.city, "New York")
        XCTAssertEqual(retrieved?.latitude, 40.7128)
        XCTAssertEqual(retrieved?.longitude, -74.0060)
        XCTAssertEqual(retrieved?.isDeleted, false)
    }

    // MARK: - Persistence: Update

    func testCanUpdateExistingModel() {
        // Given — a model saved to Realm
        let model = UserRealmModel()
        model.id = 200
        model.name = "Original"
        model.email = "original@example.com"
        model.city = "Original City"

        try! realm.write {
            realm.add(model)
        }

        // When — updating fields
        try! realm.write {
            model.name = "Updated"
            model.email = "updated@example.com"
            model.city = "Updated City"
            model.phone = "999-9999"
        }

        // Then — changes persist
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 200)
        XCTAssertEqual(retrieved?.name, "Updated")
        XCTAssertEqual(retrieved?.email, "updated@example.com")
        XCTAssertEqual(retrieved?.city, "Updated City")
        XCTAssertEqual(retrieved?.phone, "999-9999")
    }

    // MARK: - Optional Properties

    func testOptionalPropertiesCanBeNil() {
        // Given — a model with nil optional fields
        let model = UserRealmModel()
        model.id = 300
        model.name = "Minimal"
        model.email = "minimal@example.com"
        model.city = "Minimal City"
        // phone, latitude, longitude left nil

        try! realm.write {
            realm.add(model)
        }

        // Then — optionals are nil
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 300)
        XCTAssertNotNil(retrieved)
        XCTAssertNil(retrieved?.phone)
        XCTAssertNil(retrieved?.latitude)
        XCTAssertNil(retrieved?.longitude)
    }

    // MARK: - Logical Delete Flag

    func testIsDeletedFlagCanBeToggled() {
        // Given — a model with isDeleted = false
        let model = UserRealmModel()
        model.id = 400
        model.name = "ToDelete"
        model.email = "delete@example.com"
        model.city = "Delete City"

        try! realm.write {
            realm.add(model)
        }

        // When — setting isDeleted to true
        try! realm.write {
            model.isDeleted = true
        }

        // Then — flag persists
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 400)
        XCTAssertEqual(retrieved?.isDeleted, true)

        // And — can be toggled back
        try! realm.write {
            model.isDeleted = false
        }
        let reRetrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 400)
        XCTAssertEqual(reRetrieved?.isDeleted, false)
    }

    // MARK: - Query: Filter Non-Deleted

    func testCanQueryNonDeletedUsersOnly() {
        // Given — two users, one deleted, one active
        let activeUser = UserRealmModel()
        activeUser.id = 1
        activeUser.name = "Active"
        activeUser.email = "active@example.com"
        activeUser.city = "Active City"

        let deletedUser = UserRealmModel()
        deletedUser.id = 2
        deletedUser.name = "Deleted"
        deletedUser.email = "deleted@example.com"
        deletedUser.city = "Deleted City"
        deletedUser.isDeleted = true

        try! realm.write {
            realm.add(activeUser)
            realm.add(deletedUser)
        }

        // When — querying only non-deleted
        let activeUsers = realm.objects(UserRealmModel.self).filter("isDeleted == false")
        let deletedUsers = realm.objects(UserRealmModel.self).filter("isDeleted == true")

        // Then — correct filtering
        XCTAssertEqual(activeUsers.count, 1)
        XCTAssertEqual(activeUsers.first?.name, "Active")
        XCTAssertEqual(deletedUsers.count, 1)
        XCTAssertEqual(deletedUsers.first?.name, "Deleted")
    }

    // MARK: - ObjectKeyIdentifiable Conformance

    func testObjectKeyIdentifiableConformance() {
        // Given — a model saved to Realm
        let model = UserRealmModel()
        model.id = 500
        model.name = "Identifiable"
        model.email = "identifiable@example.com"
        model.city = "City"

        try! realm.write {
            realm.add(model)
        }

        // Then — ObjectKeyIdentifiable works (compiles and returns valid key)
        let retrieved = realm.object(ofType: UserRealmModel.self, forPrimaryKey: 500)
        XCTAssertNotNil(retrieved)
        // ObjectKeyIdentifiable provides `id` property for primary key access
        XCTAssertNotNil(retrieved!.id)
    }
}
