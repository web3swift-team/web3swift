# web3swift

<img src="web3swift-logo.png" alt="" width="210" align="right">

[![Swift Package Manager](https://github.com/web3swift-team/web3swift/actions/workflows/macOS-tests.yml/badge.svg?branch=develop)](https://github.com/web3swift-team/web3swift/actions/workflows/macOS-tests.yml)
[![Release](https://img.shields.io/github/v/release/web3swift-team/web3swift)](https://github.com/web3swift-team/web3swift/releases/latest)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue)](LICENSE.md)

**web3swift** is a Swift library for Ethereum and EVM-compatible networks on iOS and macOS. Use `async`/`await` to query a node, call smart contracts, and submit transactions. You can read chain data without creating a wallet.

[Installation](#installation) · [Quick start](#quick-start) · [Security](#security) · [Upgrading](#upgrading) · [Development](#development) · [Changelog](CHANGELOG.md)

## Installation

Use **Swift Package Manager**. The [package manifest](Package.swift) declares Swift tools 5.9, iOS 13 and macOS 10.15 as minimums.

In Xcode, choose **File → Add Package Dependencies**, enter `https://github.com/web3swift-team/web3swift.git` and add the **web3swift** product to your app target.

For a Swift package, add this entry to the package's `dependencies` array in `Package.swift`.

```swift
.package(url: "https://github.com/web3swift-team/web3swift.git", from: "3.4.1")
```

Add this entry to your **target's** `dependencies` array.

```swift
.product(name: "web3swift", package: "web3swift")
```

The product includes both modules. Import `web3swift` for the client and `Web3Core` for types such as `EthereumAddress` and `CodableTransaction`.

## Quick start

### Read a balance on a local chain

Start [Anvil](https://getfoundry.sh/anvil/) on the same Mac with `anvil --host 127.0.0.1 --port 8545 --chain-id 31337`. Its default accounts are public test fixtures. Never use them for real funds.

Run this in a Swift executable's `main.swift` or call `readLocalBalance()` from an async context in your app.

```swift
import Foundation
import web3swift
import Web3Core

enum ExampleError: Error {
    case invalidURL, unexpectedChain, noLocalAccount
}

func readLocalBalance() async throws {
    guard let url = URL(string: "http://127.0.0.1:8545") else {
        throw ExampleError.invalidURL
    }
    let provider = try await Web3HttpProvider(url: url, network: nil)
    guard provider.network?.chainID == 31337 else {
        throw ExampleError.unexpectedChain
    }

    let web3 = Web3(provider: provider)
    guard let account = try await web3.eth.ownedAccounts().first else {
        throw ExampleError.noLocalAccount
    }
    let balance = try await web3.eth.getBalance(for: account, onBlock: .latest)
    print("Balance: \(balance) wei")
}

try await readLocalBalance()
```

On a fresh default Anvil node, the example prints `Balance: 10000000000000000000000 wei`. Hosted nodes usually expose no accounts. For a remote read, use a trusted HTTPS endpoint, check the expected chain ID and pass a validated public `EthereumAddress` to `getBalance` directly.

### Read an ERC-20 contract

With the same imports, pass a connected `Web3` client and the token contract's address on that chain. This uses `eth_call` and requires no signature. Some tokens omit the optional `name()` method or return a different type.

```swift
func tokenName(web3: Web3, address: EthereumAddress) async throws -> String {
    guard let contract = web3.contract(Web3.Utils.erc20ABI, at: address),
          let operation = contract.createReadOperation("name") else {
        throw Web3Error.inputError(desc: "Could not create the name() call")
    }

    let result = try await operation.callContractMethod()
    guard let name = result["0"] as? String else {
        throw Web3Error.processingError(desc: "Expected a string from name()")
    }
    return name
}
```

The key `"0"` selects the first return value. See [ERC-20 tests](Tests/web3swiftTests/localTests/ERC20Tests.swift) for a local deployment and a `balanceOf` call.

### Find the API you need

| Task | Start here |
| --- | --- |
| Query blocks, logs, fees and receipts | [`web3.eth`](Sources/web3swift/EthereumAPICalls/Ethereum/IEth.swift) |
| Encode calls, deploy contracts and decode results | [Contract operations](Sources/web3swift/Web3/Web3+Contract.swift) and [ABI](Sources/Web3Core/EthereumABI) |
| Work with ERC-20, ERC-721 and ERC-1155 | [Token wrappers](Sources/web3swift/Tokens) |
| Build legacy and EIP-1559 transactions | [Transaction types](Sources/Web3Core/Transaction) and [tests](Tests/web3swiftTests/localTests/TransactionsTests.swift) |
| Manage V3 and HD keystores or sign EIP-712 data | [Keystores](Sources/Web3Core/KeystoreManager) and [`Web3Signer`](Sources/web3swift/Web3/Web3+Signing.swift) |
| Parse payment links with ENS address resolution | [EIP-681 tests](Tests/web3swiftTests/localTests/EIP681Tests.swift) |

## Security

**Report suspected vulnerabilities privately** using [SECURITY.md](SECURITY.md). Keep sensitive details out of public issues, pull requests and community chats.

### Before signing

1. **Check the chain.** With `network: nil`, [Web3HttpProvider](Sources/web3swift/Web3/Web3+HttpProvider.swift) queries [`eth_chainId`](https://eips.ethereum.org/EIPS/eip-695). Compare it with a chain ID from trusted app configuration. An explicit network skips discovery. A matching response alone cannot authenticate the node. `net_version` identifies the peer network and can differ from the signing chain.
2. **Review the final transaction.** Show the signer, chain, destination, amount, calldata and fees. For token approvals, show the spender and allowance. Verify resolved ENS addresses and treat payment links and web view messages as untrusted input.
3. **Keep amounts exact.** Use integer wei for ETH and integer base units for tokens. Avoid `Double`. For [EIP-1559](https://eips.ethereum.org/EIPS/eip-1559), review both fee caps and the gas limit. Estimates can change before inclusion.
4. **Protect secrets.** Keep private keys, recovery phrases, passwords and RPC credentials out of source control, logs, analytics and crash reports. Use protected storage such as [Keychain Services](https://developer.apple.com/documentation/security/keychain-services) for app secrets. Never send a recovery phrase or private key to an RPC provider.

### Signing and submission

[`WriteOperation.writeToChain`](Sources/web3swift/Operations/WriteOperation.swift) resolves transaction policies before submission. Review the policies you allow it to apply.

| Call | What happens |
| --- | --- |
| `writeToChain(password:)` | Signs locally using the attached keystore manager, then broadcasts via `eth_sendRawTransaction`. |
| `writeToChain(password:sendRaw:)` with `sendRaw: false` | Skips local signing and asks the node to send via `eth_sendTransaction`. Use only with a node you control, such as local Anvil. |
| `web3.eth.send(raw:)` | Submits transaction bytes you already signed. |

A transaction hash alone does not establish success. Check the receipt status and wait for the confirmations your app requires before treating the operation as complete.

## Upgrading

- **SwiftPM 3.4.1** changed chain discovery and automatic EIP-1559 fee caps. If a node lacks `eth_chainId`, use a trusted explicit network and verify the endpoint independently. See the [changelog](CHANGELOG.md) for compatibility and security fixes.
- **WKWebView** users upgrading from 3.3.x should replace `browser.js` and `browser.min.js` with a maintained provider. The removed scripts bundled a version of elliptic affected by a [signing advisory](https://github.com/indutny/elliptic/security/advisories/GHSA-vjh7-7g9h-fjfh). [`Bridge`](Sources/web3swift/Browser/Bridge.swift) and `wk.bridge.min.js` remain available for messaging.
- **CocoaPods** stopped at [3.3.4](https://github.com/web3swift-team/web3swift/blob/3.3.4/README.md#cocoapods-final-release). To receive subsequent fixes, remove `web3swift`, `web3swift-Core` and any old `Web3Core` entries from your Podfile, run `pod install`, then [add the Swift package](#installation). Check transitive dependencies for duplicate modules. The Swift imports stay the same.

## Development

Clone the repository and build on macOS.

```sh
git clone https://github.com/web3swift-team/web3swift.git
cd web3swift
swift build
```

Start a fresh local Anvil node as in the [quick start](#quick-start). The integration tests send transactions to this disposable chain. In another terminal, run the local suite from the repository root.

```sh
swift test --filter localTests
```

[PR checks](.github/workflows/macOS-tests.yml) run SwiftLint and the local suite. The remote suite contacts external providers and runs separately. See the [contribution guide](CONTRIBUTION.md#tests) for provider settings and the PR checklist. Run `pre-commit install` to enable the [repository hooks](.pre-commit-config.yaml). Open pull requests against `develop`.

## Community

Browse the [FAQ](https://github.com/web3swift-team/web3swift/wiki/FAQ) and [projects using web3swift](https://github.com/web3swift-team/web3swift/wiki/Our-Customers). Ask questions on [Stack Overflow](https://stackoverflow.com/questions/tagged/web3swift), [Discord](https://discord.gg/ZgABSCGNWF) or [Telegram](https://t.me/web3swift). For non-sensitive bugs, [open an issue](https://github.com/web3swift-team/web3swift/issues/new/choose) with a minimal, redacted example.

The project accepts ETH donations at `0x6A3738c6299f45c31697aceA647D49EdCC9C28A4`.

## Credits and license

Alex Vlasov ([@shamatar](https://github.com/shamatar)) wrote the initial implementation. Petr Korolev ([@skywinder](https://github.com/skywinder)), Anton Grigorev ([@baldyash](https://github.com/BaldyAsh)), Yaroslav Yashin ([@yaroslavyaroslav](https://github.com/yaroslavyaroslav)) and [many other contributors](https://github.com/web3swift-team/web3swift/graphs/contributors) have developed and maintained the library.

Licensed under the [Apache License 2.0](LICENSE.md).
