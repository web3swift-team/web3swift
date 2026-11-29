import Foundation
import XCTest
@testable import Web3Core

private final class StubResponseProtocol: URLProtocol {
    static var response: URLResponse!

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        client?.urlProtocol(self, didReceive: Self.response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("{}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

final class APIRequestHTTPResponseTests: XCTestCase {
    func testHTTPStatusAndNonHTTPResponse() async throws {
        let url = URL(string: "https://example.invalid")!
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubResponseProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        let request = URLRequest(url: url)

        StubResponseProtocol.response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
        let data = try await APIRequest.send(uRLRequest: request, with: session)
        XCTAssertEqual(data, Data("{}".utf8))

        for status in [404, 503] {
            StubResponseProtocol.response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
            do {
                _ = try await APIRequest.send(uRLRequest: request, with: session)
                XCTFail("Expected an HTTP error for \(status)")
            } catch Web3Error.clientError(let code) where status == 404 {
                XCTAssertEqual(code, status)
            } catch Web3Error.serverError(let code) where status == 503 {
                XCTAssertEqual(code, status)
            }
        }

        StubResponseProtocol.response = URLResponse(url: url, mimeType: nil, expectedContentLength: 0, textEncodingName: nil)
        do {
            _ = try await APIRequest.send(uRLRequest: request, with: session)
            XCTFail("Expected a connection error for a non-HTTP response")
        } catch Web3Error.connectionError {
            // Expected.
        } catch let error as URLError where error.code == .badServerResponse {
            // The compatibility URLSession implementation rejects non-HTTP responses earlier.
        }
    }
}
