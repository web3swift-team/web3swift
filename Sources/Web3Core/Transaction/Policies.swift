//
//  Policies.swift
//
//
//  Created by Jann Driessen on 01.11.22.
//

import Foundation
import BigInt

public typealias NoncePolicy = BlockNumber

/// Policies for resolving values like:
/// - gas required for transaction execution
/// - gas price
/// - maximum fee per gas (see [EIP-1559](https://eips.ethereum.org/EIPS/eip-1559))
/// - maximum priority fee per gas (see [EIP-1559](https://eips.ethereum.org/EIPS/eip-1559))
public enum ValueResolutionPolicy {
    /// What ever value will be resolved is the one to be applied
    case automatic
    /// Specific value to be applied
    case manual(BigUInt)
}

public struct Policies {
    /// Selects the block tag for eth_getTransactionCount independently of the transaction's callOnBlock.
    /// Use .exact to provide a nonce without querying the node.
    public let noncePolicy: NoncePolicy
    public let gasLimitPolicy: ValueResolutionPolicy
    public let gasPricePolicy: ValueResolutionPolicy
    /// A manual value caps the total fee per gas. An automatic cap includes the estimated base fee and the selected tip.
    public let maxFeePerGasPolicy: ValueResolutionPolicy
    /// An automatic tip cannot exceed a manual total fee cap.
    public let maxPriorityFeePerGasPolicy: ValueResolutionPolicy

    public init(
        noncePolicy: NoncePolicy = .latest,
        gasLimitPolicy: ValueResolutionPolicy = .automatic,
        gasPricePolicy: ValueResolutionPolicy = .automatic,
        maxFeePerGasPolicy: ValueResolutionPolicy = .automatic,
        maxPriorityFeePerGasPolicy: ValueResolutionPolicy = .automatic) {
            self.noncePolicy = noncePolicy
            self.gasLimitPolicy = gasLimitPolicy
            self.gasPricePolicy = gasPricePolicy
            self.maxFeePerGasPolicy = maxFeePerGasPolicy
            self.maxPriorityFeePerGasPolicy = maxPriorityFeePerGasPolicy
        }

    public static let auto = Policies()
}
