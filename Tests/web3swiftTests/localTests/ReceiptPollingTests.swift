import Foundation
import XCTest
import Web3Core
@testable import web3swift

final class ReceiptPollingTests: XCTestCase {
    private let txHash = Data(repeating: 0xab, count: 32)

    private func provider(_ path: String) async throws -> Web3HttpProvider {
        let url = try XCTUnwrap(URL(string: "https://receipt.invalid/" + path))
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [ReceiptProtocol.self]
        let session = URLSession(configuration: config)
        addTeardownBlock { session.invalidateAndCancel() }
        return try await Web3HttpProvider(url: url, network: .Mainnet, session: session)
    }

    func testNullReceiptPreservesRequestedHash() async throws {
        let web3 = Web3(provider: try await provider("pending"))
        let receipt = try await web3.eth.transactionReceipt(txHash)
        XCTAssertEqual(receipt.status, .notYetProcessed)
        XCTAssertEqual(receipt.transactionHash, txHash)
    }

    func testPendingThenMined() async throws {
        for outcome in ["ok", "failed"] {
            let rpc = try await provider("pending")
            let poller = TransactionPollingTask(transactionHash: txHash, web3Instance: Web3(provider: rpc))
            var delays = [UInt64]()
            let receipt = try await poller.wait { delay in
                guard delays.isEmpty else { throw Web3Error.dataError }
                delays.append(delay)
                rpc.url = rpc.url.deletingLastPathComponent().appendingPathComponent(outcome)
            }
            XCTAssertEqual(delays, [1_000_000_000])
            XCTAssertEqual(receipt.status, outcome == "ok" ? .ok : .failed)
            XCTAssertEqual(receipt.transactionHash, txHash)
        }
    }

    func testBackoffUsesSeconds() {
        let second: UInt64 = 1_000_000_000
        XCTAssertEqual(TransactionPollingTask.delayNanoseconds(elapsedNanoseconds: 10 * second), second)
        XCTAssertEqual(TransactionPollingTask.delayNanoseconds(elapsedNanoseconds: 10 * second + 1), 5 * second)
        XCTAssertEqual(TransactionPollingTask.delayNanoseconds(elapsedNanoseconds: 120 * second), 5 * second)
        XCTAssertEqual(TransactionPollingTask.delayNanoseconds(elapsedNanoseconds: 120 * second + 1), 60 * second)
    }

    func testCancellationStopsPolling() async throws {
        let web3 = Web3(provider: try await provider("pending"))
        let poller = TransactionPollingTask(transactionHash: txHash, web3Instance: web3)
        let task = Task {
            var didSleep = false
            return try await poller.wait { _ in
                guard !didSleep else { throw Web3Error.dataError }
                didSleep = true
                withUnsafeCurrentTask { $0?.cancel() }
            }
        }
        do {
            _ = try await task.value
            XCTFail("Expected cancellation")
        } catch is CancellationError {
            // Expected.
        }
    }

    func testMissingResultAndMalformedReceiptThrow() async throws {
        for path in ["missing", "malformed"] {
            let web3 = Web3(provider: try await provider(path))
            do {
                _ = try await web3.eth.transactionReceipt(txHash)
                XCTFail("Expected a decoding error for \(path)")
            } catch is DecodingError {
                // Only an explicit null represents an unavailable receipt.
            }
        }
    }

    func testRPCErrorIsPropagated() async throws {
        let web3 = Web3(provider: try await provider("error"))
        do {
            _ = try await TransactionPollingTask(transactionHash: txHash, web3Instance: web3).wait()
            XCTFail("Expected the node error")
        } catch Web3Error.nodeError {
            // Expected.
        }
    }
}

private final class ReceiptProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "receipt.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        let payload: String
        switch url.lastPathComponent {
        case "pending": payload = #","result":null"#
        case "missing": payload = ""
        case "malformed": payload = #","result":{"blockNumber":null}"#
        case "error": payload = #","error":{"code":-32603,"message":"RPC failure"}"#
        case "ok", "failed":
            let status = url.lastPathComponent == "ok" ? "0x1" : "0x0"
            let txHash = "0x" + String(repeating: "ab", count: 32)
            payload = """
            ,"result":{"transactionHash":"\(txHash)","blockHash":"\(txHash)","blockNumber":"0x1","transactionIndex":"0x0",
            "cumulativeGasUsed":"0x5208","gasUsed":"0x5208","logs":[],"status":"\(status)"}
            """
        default:
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        let data = Data(#"{"jsonrpc":"2.0","id":1\#(payload)}"#.utf8)
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
