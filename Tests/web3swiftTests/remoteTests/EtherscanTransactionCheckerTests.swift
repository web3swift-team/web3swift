import XCTest
import Web3Core

final class EtherscanLiveTests: XCTestCase {
    private let address = "0xAb5801a7D398351b8bE11C439e05C5B3259aeC9B"

    func testLiveEtherscan() async throws {
        guard let key = ProcessInfo.processInfo.environment["ETHERSCAN_API_KEY"], !key.isEmpty else {
            throw XCTSkip("Set ETHERSCAN_API_KEY to run the live Etherscan test")
        }
        let checker = EtherscanTransactionChecker(urlSession: URLSession.shared, apiKey: key)
        let result = try await checker.hasTransactions(ethereumAddress: XCTUnwrap(EthereumAddress(address)))
        XCTAssertTrue(result)
    }

}
