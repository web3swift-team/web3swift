import Foundation
import XCTest
import Web3Core
@testable import web3swift

final class ChainIDTests: XCTestCase {
    private func provider(_ value: String, network: Networks? = nil) async throws -> Web3HttpProvider {
        let url = try XCTUnwrap(URL(string: "https://chain-id.invalid/" + value))
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [ChainIDProtocol.self]
        let session = URLSession(configuration: config)
        addTeardownBlock { session.invalidateAndCancel() }
        return try await Web3HttpProvider(url: url, network: network, session: session)
    }

    func testSigningChainDiffersFromNetworkID() async throws {
        let detected = try await provider("0x7a69")
        XCTAssertEqual(detected.network, .Custom(networkID: 31337))
        let networkID: String = try await APIRequest.sendRequest(with: detected, for: .getNetwork).result
        XCTAssertEqual(networkID, "1")
    }

    func testExplicitNetworkSkipsDiscovery() async throws {
        let explicit = try await provider("offline", network: .Goerli)
        XCTAssertEqual(explicit.network, .Goerli)
    }

    func testKnownAndLargeChainIDs() async throws {
        let mainnet = try await provider("0x1")
        XCTAssertEqual(mainnet.network, .Mainnet)
        let large = try await provider("0x10000000000000000")
        XCTAssertEqual(large.network?.chainID, 1 << 64)
    }

    func testMalformedChainIDDoesNotFallBackToNetworkID() async throws {
        for value in ["1", "0x", "0x01", "0xgg", "0x" + String(repeating: "f", count: 65)] {
            do {
                _ = try await provider(value)
                XCTFail("Accepted invalid chain ID")
            } catch Web3Error.processingError {
                // Expected.
            }
        }
    }
}

private final class ChainIDProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "chain-id.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            let url = try XCTUnwrap(request.url)
            XCTAssertNotEqual(url.lastPathComponent, "offline")
            var body = request.httpBody
            if let stream = request.httpBodyStream {
                stream.open()
                defer { stream.close() }
                var buffer = [UInt8](repeating: 0, count: 1024)
                let count = stream.read(&buffer, maxLength: buffer.count)
                body = Data(buffer.prefix(max(0, count)))
            }
            let json = try JSONSerialization.jsonObject(with: XCTUnwrap(body)) as? [String: Any]
            let method = try XCTUnwrap(json?["method"] as? String)
            XCTAssertTrue(["net_version", "eth_chainId"].contains(method))
            let value = method == "net_version" ? "1" : url.lastPathComponent
            let data = Data(#"{"jsonrpc":"2.0","id":1,"result":"\#(value)"}"#.utf8)
            let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
