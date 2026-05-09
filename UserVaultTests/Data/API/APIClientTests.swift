//
//  APIClientTests.swift
//  UserVaultTests
//
//  PR 2B.2 — APIClient with Alamofire
//  Strict TDD: Tests written BEFORE production implementation.
//

import XCTest
import Alamofire
@testable import UserVault

// MARK: - Mock URLProtocol

/// A URLProtocol mock that intercepts all requests and returns pre-configured responses.
/// This enables deterministic unit testing of Alamofire-based networking without real HTTP calls.
private final class MockURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = MockURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

// MARK: - APIClientTests

final class APIClientTests: XCTestCase {

    var mockSession: Session!
    var sut: APIClient!

    override func setUp() {
        super.setUp()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        mockSession = Session(configuration: configuration)
        sut = APIClient(baseURL: "http://test.example.com", session: mockSession)
    }

    override func tearDown() {
        MockURLProtocol.requestHandler = nil
        sut = nil
        mockSession = nil
        super.tearDown()
    }

    // MARK: - Success: getUsers

    func testGetUsersReturnsDecodedArray() async throws {
        // Given — valid JSON array matching jsonplaceholder API structure
        let jsonString = """
        [
          {
            "id": 1,
            "name": "Leanne Graham",
            "username": "Bret",
            "email": "Sincere@april.biz",
            "phone": "1-770-736-8031",
            "address": {
              "street": "Kulas Light",
              "suite": "Apt. 556",
              "city": "Gwenborough",
              "zipcode": "92998-3874",
              "geo": {"lat": "-37.3159", "lng": "81.1496"}
            }
          },
          {
            "id": 2,
            "name": "Ervin Howell",
            "username": "Antonette",
            "email": "Shanna@melissa.tv",
            "phone": "010-692-6593",
            "address": {
              "street": "Victor Plains",
              "suite": "Suite 879",
              "city": "Wisokyburgh",
              "zipcode": "90566-7771",
              "geo": {"lat": "-43.9509", "lng": "-34.4618"}
            }
          }
        ]
        """

        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.url?.path, "/users")
            XCTAssertEqual(request.httpMethod, "GET")
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, jsonString.data(using: .utf8)!)
        }

        // When
        let result = try await sut.request(.getUsers) as [UserDTO]

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].id, 1)
        XCTAssertEqual(result[0].name, "Leanne Graham")
        XCTAssertEqual(result[1].id, 2)
        XCTAssertEqual(result[1].name, "Ervin Howell")
    }

    // MARK: - Success: getUser(id:)

    func testGetUserByIdReturnsSingleUser() async throws {
        // Given — valid JSON for a single user
        let jsonString = """
        {
          "id": 5,
          "name": "Chelsey Dietrich",
          "username": "Kamren",
          "email": "Lucio_Hettinger@annie.ca",
          "phone": "(254)954-1289",
          "address": {
            "street": "Skiles Walks",
            "suite": "Suite 351",
            "city": "Roscoeview",
            "zipcode": "33263",
            "geo": {"lat": "-31.8129", "lng": "62.5342"}
          }
        }
        """

        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.url?.path, "/users/5")
            XCTAssertEqual(request.httpMethod, "GET")
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, jsonString.data(using: .utf8)!)
        }

        // When
        let result = try await sut.request(.getUser(id: 5)) as UserDTO

        // Then
        XCTAssertEqual(result.id, 5)
        XCTAssertEqual(result.name, "Chelsey Dietrich")
        XCTAssertEqual(result.email, "Lucio_Hettinger@annie.ca")
    }

    // MARK: - HTTP Error: 404

    func testRequestThrowsHTTPErrorOn404() async throws {
        // Given — server returns 404 Not Found
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 404,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        // When / Then
        do {
            let _ = try await sut.request(.getUsers) as [UserDTO]
            XCTFail("Expected APIClientError to be thrown")
        } catch let error as APIClientError {
            XCTAssertEqual(error, .httpError(statusCode: 404))
        }
    }

    // MARK: - HTTP Error: 500

    func testRequestThrowsHTTPErrorOn500() async throws {
        // Given — server returns 500 Internal Server Error
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 500,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        // When / Then
        do {
            let _ = try await sut.request(.getUsers) as [UserDTO]
            XCTFail("Expected APIClientError to be thrown")
        } catch let error as APIClientError {
            XCTAssertEqual(error, .httpError(statusCode: 500))
        }
    }

    // MARK: - Network Failure

    func testRequestThrowsNetworkErrorOnConnectionFailure() async throws {
        // Given — network connection is unavailable
        MockURLProtocol.requestHandler = { _ in
            throw URLError(.notConnectedToInternet)
        }

        // When / Then
        do {
            let _ = try await sut.request(.getUsers) as [UserDTO]
            XCTFail("Expected APIClientError to be thrown")
        } catch let error as APIClientError {
            XCTAssertEqual(error, .networkError)
        }
    }

    // MARK: - Decoding Error

    func testRequestThrowsDecodingErrorOnInvalidJSON() async throws {
        // Given — server returns 200 OK but the body is not valid JSON
        let invalidData = "not a json".data(using: .utf8)!

        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, invalidData)
        }

        // When / Then
        do {
            let _ = try await sut.request(.getUsers) as [UserDTO]
            XCTFail("Expected APIClientError to be thrown")
        } catch let error as APIClientError {
            XCTAssertEqual(error, .decodingError)
        }
    }

    // MARK: - Protocol Conformance

    func testDefaultBaseURLMatchesDesign() {
        let defaultClient = APIClient()
        XCTAssertEqual(defaultClient.baseURL, "https://jsonplaceholder.typicode.com")
    }
}
