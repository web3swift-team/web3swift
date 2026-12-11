//
//  Created by Alex Vlasov.
//  Copyright © 2018 Alex Vlasov. All rights reserved.
//

import Foundation
import BigInt
import Web3Core

/// The default http provider.
public class Web3HttpProvider: Web3Provider {
    public var url: URL
    public var network: Networks?
    public var policies: Policies = .auto
    public var attachedKeystoreManager: KeystoreManager?
    public var session: URLSession

    @available(*, deprecated, message: "Will be removed in Web3Swift v4. Please use `init(url: URL, network: Networks?, keystoreManager: KeystoreManager?)` instead as it will throw an error instead of returning `nil` value.")
    public convenience init?(_ httpProviderURL: URL, network net: Networks?, keystoreManager manager: KeystoreManager? = nil) async {
        try? await self.init(url: httpProviderURL, network: net, keystoreManager: manager)
    }

    public convenience init(url: URL, network net: Networks?, keystoreManager manager: KeystoreManager? = nil) async throws {
        try await self.init(url: url, network: net, keystoreManager: manager, session: URLSession(configuration: .default))
    }

    init(url: URL, network net: Networks?, keystoreManager manager: KeystoreManager? = nil, session: URLSession) async throws {
        self.session = session
        guard url.scheme == "http" || url.scheme == "https" else {
            throw Web3Error.inputError(desc: "Web3HttpProvider endpoint must have scheme http or https. Given scheme \(url.scheme ?? "none"). \(url.absoluteString)")
        }

        self.url = url
        if let net = net {
            network = net
        } else {
            // net_version identifies the peer network, which can differ from the signing chain.
            let response: String = try await APIRequest.send("eth_chainId", parameters: [], with: self).result
            let digits = response.dropFirst(2)
            guard response.hasPrefix("0x"), (1...64).contains(digits.count),
                  digits.count == 1 || digits.first != "0",
                  digits.allSatisfy({ $0.isHexDigit }),
                  let chainID = BigUInt(String(digits), radix: 16) else {
                throw Web3Error.processingError(desc: "Invalid eth_chainId quantity.")
            }
            self.network = UInt(exactly: chainID).map(Networks.fromInt) ?? .Custom(networkID: chainID)
        }
        attachedKeystoreManager = manager
    }

    public init(url: URL, network: Networks, keystoreManager: KeystoreManager? = nil) {
        self.url = url
        self.session = URLSession(configuration: .default)
        self.network = network
        self.attachedKeystoreManager = keystoreManager
    }
}
