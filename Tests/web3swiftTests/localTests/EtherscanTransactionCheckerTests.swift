import XCTest
@testable import Web3Core

final class EtherscanTransactionCheckerTests: XCTestCase {
    private let address = "0xAb5801a7D398351b8bE11C439e05C5B3259aeC9B"

    func testHasTransactionsAndV2Request() async throws {
        let session = try mock(#"{"status":"1","message":"OK","result":[{}]}"#)
        let checker = EtherscanTransactionChecker(urlSession: session, apiKey: "test+key&value")
        let result = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
        XCTAssertTrue(result)
        let url = try XCTUnwrap(session.request?.url)
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(components.host, "api.etherscan.io")
        XCTAssertEqual(components.path, "/v2/api")
        XCTAssertTrue(try XCTUnwrap(components.percentEncodedQuery).contains("test%2Bkey%26value"))
        let query = Dictionary(uniqueKeysWithValues: try XCTUnwrap(components.queryItems).map { ($0.name, $0.value ?? "") })
        XCTAssertEqual(query["chainid"], "1")
        XCTAssertEqual(query["module"], "account")
        XCTAssertEqual(query["action"], "txlist")
        XCTAssertEqual(query["address"]?.lowercased(), address.lowercased())
        XCTAssertEqual(query["offset"], "1")
        XCTAssertEqual(query["apikey"], "test+key&value")
    }

    func testHasNoTransactions() async throws {
        let session = try mock(#"{"status":"0","message":"No transactions found","result":[]}"#)
        let checker = EtherscanTransactionChecker(urlSession: session, apiKey: "test")
        let result = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
        XCTAssertFalse(result)
    }

    func testAPIErrorIsNotTreatedAsEmptyHistory() async throws {
        let session = try mock(#"{"status":"0","message":"NOTOK","result":"Invalid API Key test-secret"}"#)
        let checker = EtherscanTransactionChecker(urlSession: session, apiKey: "test-secret")
        do {
            _ = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
            XCTFail("Expected an API error")
        } catch let EtherscanTransactionCheckerError.api(message) {
            XCTAssertEqual(message, "Invalid API Key [REDACTED]")
        }
    }

    func testNetworkError() async throws {
        let checker = EtherscanTransactionChecker(urlSession: try mock("", status: 500), apiKey: "test")
        do {
            _ = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
            XCTFail("Expected an HTTP error")
        } catch let EtherscanTransactionCheckerError.network(statusCode) {
            XCTAssertEqual(statusCode, 500)
        }
    }

    func testTransportErrorPreservesCodeAndRemovesRequestURL() async throws {
        let session = try mock("")
        session.transportError = URLError(.timedOut, userInfo: [NSURLErrorFailingURLErrorKey: URL(string: "https://example.com/?apikey=test")!])
        let checker = EtherscanTransactionChecker(urlSession: session, apiKey: "test")
        do {
            _ = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
            XCTFail("Expected a timeout")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .timedOut)
            XCTAssertNil(error.failingURL)
            XCTAssertTrue(error.userInfo.isEmpty)
        }
    }

    private func mock(_ json: String, status: Int = 200) throws -> URLSessionMock {
        let response = try XCTUnwrap(HTTPURLResponse(url: XCTUnwrap(URL(string: "https://example.com")), statusCode: status, httpVersion: nil, headerFields: nil))
        return URLSessionMock(response: (Data(json.utf8), response))
    }
}

private final class URLSessionMock: URLSessionProxy {
    let response: (Data, URLResponse)
    var request: URLRequest?
    var transportError: URLError?

    init(response: (Data, URLResponse)) { self.response = response }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        if let transportError { throw transportError }
        self.request = request
        return response
    }
}
