import Foundation
import XCTest
import Web3Core
@testable import web3swift

final class PolicyResolverNonceTests: XCTestCase {
    func testPendingIgnoresLatestCallBlock() async throws {
        try await check(.pending, callOnBlock: .latest, expected: "pending")
    }

    func testEarliestIgnoresMissingCallBlock() async throws {
        try await check(.earliest, callOnBlock: nil, expected: "earliest")
    }

    func testDefaultLatestIgnoresHistoricalCallBlock() async throws {
        try await check(Policies.auto.noncePolicy, callOnBlock: .exact(123), expected: "latest")
    }

    func testExactSkipsRPC() async throws {
        try await check(.exact(42), callOnBlock: .pending, expected: "offline")
    }

    private func check(_ policy: NoncePolicy, callOnBlock: BlockNumber?, expected: String) async throws {
        let url = try XCTUnwrap(URL(string: "https://nonce.invalid/" + expected))
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [NonceProtocol.self]
        let session = URLSession(configuration: config)
        defer { session.invalidateAndCancel() }
        let provider = try await Web3HttpProvider(url: url, network: .Mainnet, session: session)
        var tx = CodableTransaction(type: .legacy, to: EthereumAddress.contractDeploymentAddress())
        tx.from = try XCTUnwrap(EthereumAddress(NonceProtocol.account))
        tx.callOnBlock = callOnBlock
        let policies = Policies(noncePolicy: policy, gasLimitPolicy: .manual(100_000), gasPricePolicy: .manual(1))
        try await PolicyResolver(provider: provider).resolveAll(for: &tx, with: policies)
        XCTAssertEqual(tx.nonce, expected == "offline" ? 42 : 7)
        XCTAssertEqual(tx.callOnBlock?.description, callOnBlock?.description)
    }
}

private final class NonceProtocol: URLProtocol {
    static let account = "0x1111111111111111111111111111111111111111"

    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "nonce.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            let url = try XCTUnwrap(request.url)
            XCTAssertNotEqual(url.lastPathComponent, "offline", "An exact nonce must not query the node")
            let stream = try XCTUnwrap(request.httpBodyStream ?? request.httpBody.map(InputStream.init(data:)))
            stream.open()
            defer { stream.close() }
            let json = try JSONSerialization.jsonObject(with: stream) as? [String: Any]
            XCTAssertEqual(json?["method"] as? String, "eth_getTransactionCount")
            XCTAssertEqual(json?["params"] as? [String], [Self.account, url.lastPathComponent])
            let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
            let data = Data(#"{"jsonrpc":"2.0","id":1,"result":"0x7"}"#.utf8)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
