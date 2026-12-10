import Foundation
import XCTest
import Web3Core
import web3swift

final class PolicyResolverFeeTests: XCTestCase {
    func testAutomaticFeeCapCoversBaseFeeAndTipFromFeeHistory() async throws {
        let tx = try await resolve()
        // The suggested tip exceeds the base fee, as in #834.
        XCTAssertEqual(tx.maxFeePerGas, 2_374)
        XCTAssertEqual(tx.maxPriorityFeePerGas, 2_000)
    }

    func testAutomaticFeeCapIncludesManualTip() async throws {
        let tx = try await resolve(tip: .manual(900))
        XCTAssertEqual(tx.maxFeePerGas, 1_274)
        XCTAssertEqual(tx.maxPriorityFeePerGas, 900)
    }

    func testManualFeeCapLimitsAutomaticTip() async throws {
        let tx = try await resolve(cap: .manual(900))
        XCTAssertEqual(tx.maxFeePerGas, 900)
        XCTAssertEqual(tx.maxPriorityFeePerGas, 900)

        let higherCap = try await resolve(cap: .manual(3_000))
        XCTAssertEqual(higherCap.maxFeePerGas, 3_000)
        XCTAssertEqual(higherCap.maxPriorityFeePerGas, 2_000)
    }

    func testManualFeeCapsRemainExactWithoutFeeHistory() async throws {
        let tx = try await resolve(cap: .manual(900), tip: .manual(600), path: "/no-history")
        XCTAssertEqual(tx.maxFeePerGas, 900)
        XCTAssertEqual(tx.maxPriorityFeePerGas, 600)
    }

    func testRejectsManualTipAboveManualFeeCap() async throws {
        do {
            _ = try await resolve(cap: .manual(400), tip: .manual(900), path: "/no-history")
            XCTFail("Expected an invalid fee cap error")
        } catch Web3Error.valueError {
            // Expected.
        }
    }

    func testAutomaticFeeCapFailsWhenBaseFeeIsUnavailable() async throws {
        do {
            _ = try await resolve(path: "/missing-base")
            XCTFail("Expected a base fee estimation error")
        } catch Web3Error.valueError {
            // Expected.
        }
    }

    func testZeroBaseFeeRemainsValid() async throws {
        let tx = try await resolve(path: "/zero-base")
        XCTAssertEqual(tx.maxFeePerGas, 2_000)
        XCTAssertEqual(tx.maxPriorityFeePerGas, 2_000)
    }

    func testLegacyManualGasPriceDoesNotUseEIP1559Fees() async throws {
        let tx = try await resolve(path: "/no-history", type: .legacy)
        XCTAssertEqual(tx.gasPrice, 700)
        XCTAssertNil(tx.maxFeePerGas)
        XCTAssertNil(tx.maxPriorityFeePerGas)
    }

    private func resolve(cap: ValueResolutionPolicy = .automatic, tip: ValueResolutionPolicy = .automatic,
                         path: String = "/fee-history", type: TransactionType = .eip1559) async throws -> CodableTransaction {
        let url = try XCTUnwrap(URL(string: "https://example.invalid" + path))
        let provider = try await Web3HttpProvider(url: url, network: .Mainnet)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FeeHistoryProtocol.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        provider.session = session

        let address = try XCTUnwrap(EthereumAddress("0xAb5801a7D398351b8bE11C439e05C5B3259aeC9B"))
        var tx = CodableTransaction(type: type, to: address)
        tx.from = address
        let policies = Policies(noncePolicy: .exact(42), gasLimitPolicy: .manual(21_000), gasPricePolicy: .manual(700),
                                maxFeePerGasPolicy: cap, maxPriorityFeePerGasPolicy: tip)
        try await PolicyResolver(provider: provider).resolveAll(for: &tx, with: policies)
        XCTAssertEqual(tx.nonce, 42)
        XCTAssertEqual(tx.gasLimit, 21_000)
        return tx
    }
}

private final class FeeHistoryProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        let baseFees: String
        switch url.path {
        case "/fee-history": baseFees = #""0x176","0x176""#
        case "/zero-base": baseFees = #""0x0","0x0""#
        case "/missing-base": baseFees = ""
        default:
            XCTFail("Unexpected network request for a fully manual policy")
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        let json = """
        {"jsonrpc":"2.0","id":1,"result":{"baseFeePerGas":[\(baseFees)],
        "gasUsedRatio":[0.5],"oldestBlock":"0x1","reward":[["0x64","0x3e8","0x7d0"]]}}
        """
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(json.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
