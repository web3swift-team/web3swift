//
//  TransactionPollingTask.swift
//
//  Created by JeneaVranceanu on 10.03.2023.
//

import Foundation
import Web3Core

/// Monitors a transaction's state on blockchain until transaction is completed successfully or not.
final public class TransactionPollingTask {

    public let transactionHash: Data

    private let web3Instance: Web3

    public init(transactionHash: Data, web3Instance: Web3) {
        self.transactionHash = transactionHash
        self.web3Instance = web3Instance
    }

    /// Poll until a receipt succeeds or fails, the caller cancels, or the provider throws.
    public func wait() async throws -> TransactionReceipt {
        try await wait { try await Task.sleep(nanoseconds: $0) }
    }

    func wait(sleep: (UInt64) async throws -> Void) async throws -> TransactionReceipt {
        let start = DispatchTime.now().uptimeNanoseconds
        while true {
            try Task.checkCancellation()
            let receipt = try await web3Instance.eth.transactionReceipt(transactionHash)
            guard receipt.status == .notYetProcessed else { return receipt }

            let elapsed = DispatchTime.now().uptimeNanoseconds - start
            try await sleep(Self.delayNanoseconds(elapsedNanoseconds: elapsed))
        }
    }

    static func delayNanoseconds(elapsedNanoseconds: UInt64) -> UInt64 {
        let second: UInt64 = 1_000_000_000
        if elapsedNanoseconds > 120 * second { return 60 * second }
        if elapsedNanoseconds > 10 * second { return 5 * second }
        return second
    }
}
