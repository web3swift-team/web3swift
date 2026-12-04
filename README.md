# web3swift
**web3swift** is an iOS toolbelt for interaction with the Ethereum network.

## Social media
[Join our discord](https://discord.gg/ZgABSCGNWF) or [Telegram](https://t.me/web3swift) if you need support or want to contribute to web3swift development!

![matter-github-swift](https://github.com/web3swift-team/web3swift/blob/develop/web3swift-logo.png)
[![Web3swift CI](https://github.com/web3swift-team/web3swift/actions/workflows/macOS-tests.yml/badge.svg)](https://github.com/web3swift-team/web3swift/actions)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg?style=flat)](https://developer.apple.com/swift/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE.md)
[![Stackoverflow](https://img.shields.io/badge/stackoverflow-ask-blue.svg)](https://stackoverflow.com/questions/tagged/web3swift)

---

<!-- MarkdownTOC -->

- [Core features](#core-features)
- [Installation](#installation)
    - [Swift Package Manager](#swift-package-manager)
    - [CocoaPods (final release)](#cocoapods-final-release)
- [Example usage](#example-usage)
    - [Send Ether](#send-ether)
    - [Contract read method](#contract-read-method)
    - [Write Transaction and call smart contract method](#write-transaction-and-call-smart-contract-method)
    - [Sending network request to a node](#sending-network-request-to-a-node)
- [Build from source](#build-from-source)
    - [SPM](#spm)
- [Requirements](#requirements)
- [Documentation](#documentation)
- [Projects that are using web3swift](#projects-that-are-using-web3swift)
- [Support](#support)
- [Contribute](#contribute)
    - [Contribution](#contribution)
- [Credits](#credits)
- [Security Disclosure](#security-disclosure)
- [License](#license)

<!-- /MarkdownTOC -->



## Core features

- [x] :zap: Swift implementation of [web3.js](https://github.com/ethereum/web3.js/) functionality
- [x] :thought_balloon: Interaction with remote node via **JSON RPC**
- [x] 🔐 Local **keystore management** (`geth` compatible)
- [x] 🤖 Smart-contract **ABI parsing**
- [x] 🔓**ABI decoding** (V2 is supported with return of structures from public functions. Part of 0.4.22 Solidity compiler)
- [x] 🕸Ethereum Name Service **(ENS) support** - a secure & decentralised way to address resources both on and off the blockchain using simple, human-readable names
- [x] :arrows_counterclockwise: **Smart contracts interactions** (read/write)
- [x]  ⛩ **Infura support**
- [x] ⚒  **Parsing TxPool** content into native values (ethereum addresses and transactions) - easy to get pending transactions
- [x] 🖇 **Event loops** functionality
- [x] 🕵️‍♂️ Possibility to **add or remove "middleware" that intercepts**, modifies and even **cancel transaction** workflow on stages "before assembly", "after assembly" and "before submission"
- [x] ✅**Literally following the standards** (BIP, EIP, etc):
    - [x] **[BIP32](https://github.com/bitcoin/bips/blob/master/bip-0032.mediawiki) (HD Wallets), [BIP39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki) (Seed phrases), [BIP44](https://github.com/bitcoin/bips/blob/master/bip-0044.mediawiki) (Key generation prefixes)**
- [x] **[EIP-20](https://github.com/ethereum/EIPs/blob/master/EIPS/eip-20.md)** (Standard interface for tokens - ERC-20), **[EIP-67](https://github.com/ethereum/EIPs/issues/67)** (Standard URI scheme), **[EIP-155](https://github.com/ethereum/EIPs/blob/master/EIPS/eip-155.md)** (Replay attacks protection), **[EIP-2718](https://github.com/ethereum/EIPs/blob/master/EIPS/eip-2718.md)** (Typed Transaction Envelope), **[EIP-1559](https://github.com/ethereum/EIPs/blob/master/EIPS/eip-1559.md)** (Gas Fee market change)
    - [x] **And many others**: EIP-165, EIP-681, EIP-721, EIP-777, EIP-820, EIP-888, EIP-1155, EIP-1376, EIP-1400, EIP-1410, EIP-1594, EIP-1633, EIP-1643, EIP-1644, EIP-4361 ([SIWE](https://eips.ethereum.org/EIPS/eip-4361)), ST-20
- [x] **RLP encoding**
- [x] Base58 encoding scheme
- [x] Formatting to and from Ethereum Units
- [x] Comprehensive Unit and Integration Test Coverage

## Installation

### Swift Package Manager
Swift Package Manager (SPM) is the supported way to install current and future releases. In Xcode, choose **File → Add Package Dependencies**, enter `https://github.com/web3swift-team/web3swift.git`, select a version, and add the `web3swift` product to your app target.

Once you have your Swift package set up, adding `web3swift` as a dependency is as easy as adding it to the `dependencies` value of your `Package.swift`.
```swift
dependencies: [
    .package(url: "https://github.com/web3swift-team/web3swift.git", from: "3.3.4")
]
```

Add `.product(name: "web3swift", package: "web3swift")` to your target's dependencies. See Apple's [Xcode package guide](https://developer.apple.com/documentation/xcode/adding-package-dependencies-to-your-app).

To migrate an existing CocoaPods project, remove `web3swift` and any direct `Web3Core` dependency from the Podfile, run `pod install`, and add the SPM package as described above. Keep other pods in the Podfile if the app still needs them. The Swift imports remain `web3swift` and `Web3Core`. Check other dependencies for a transitive dependency on the old `Web3Core` pod to avoid duplicate modules.


## Example usage
In the imports section:

```swift
import web3swift
import Web3Core
```

### WKWebView browser resources

Apps that previously injected `browser.js` or `browser.min.js` must supply their own maintained JavaScript provider. The bundled scripts included elliptic 6.4.0, which is affected by an [upstream signing advisory](https://github.com/indutny/elliptic/security/advisories/GHSA-vjh7-7g9h-fjfh). The native `Bridge` API and `wk.bridge.min.js` remain available for messaging. Apps using the Swift signing API can continue using it directly.

### CocoaPods (final release)

Version **3.3.4 is the final CocoaPods release**. Future features, fixes, and releases will be distributed through Swift Package Manager only. Existing CocoaPods users can remain on 3.3.4 while planning their migration. The following configuration installs both pods directly from the release tag, independently of the CocoaPods trunk registry:

[CocoaPods](http://cocoapods.org) is a dependency manager for Cocoa projects. You can install it with the following command:

```bash
$ sudo gem install cocoapods
```

To integrate web3swift into your Xcode project using CocoaPods, specify it in your `Podfile`:

```ruby
source 'https://cdn.cocoapods.org/'
platform :ios, '13.0'

target '<Your Target Name>' do
    use_frameworks!
    pod 'web3swift-Core', :git => 'https://github.com/web3swift-team/web3swift.git', :tag => '3.3.4'
    pod 'web3swift', :git => 'https://github.com/web3swift-team/web3swift.git', :tag => '3.3.4'
end

# BigInt 5.2.0 declares macOS 10.9 even though its Data APIs require 10.10.
# Build the pod for the minimum platforms supported by web3swift.
post_install do |installer|
    installer.pods_project.targets.select { |target| target.name == 'BigInt' }.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
            config.build_settings['MACOSX_DEPLOYMENT_TARGET'] = '10.15'
        end
    end
end
```

Then, run the following command:
```bash
$ pod install
```

The `web3swift` pod depends on `web3swift-Core`, which provides the `Web3Core` module. When upgrading from an older version, remove direct dependencies on the old `Web3Core` pod to avoid duplicate modules.

> The installation above fetches both podspecs from Git. See the [CocoaPods Trunk read-only plan](https://blog.cocoapods.org/CocoaPods-Specs-Repo/) for the registry policy.

### Send Ether
```swift
let transaction: CodableTransaction = .emptyTransaction
transaction.from = from ?? transaction.sender // `sender` one is if you have private key of your wallet address, so public key e.g. your wallet address could be interpreted
transaction.value = value
transaction.gasLimitPolicy = .manual(78423)
transaction.gasPricePolicy = .manual(20000000000)
web3.eth.send(transaction)
```

### Contract read method
```swift
let contract = web3.contract(Web3.Utils.erc20ABI, at: receipt.contractAddress!)!
let readOp = contract.createReadOperation("name")!
readOp.transaction.from = EthereumAddress("0xe22b8979739D724343bd002F9f432F5990879901")
let response = try await readTX.callContractMethod()
```

### Write Transaction and call smart contract method
```swift
let abiString = "[]" // some ABI string
let bytecode = Data.fromHex("") // some ABI bite sequence
let contract = web3.contract(abiString, at: nil, abiVersion: 2)!
let parameters: [Any] = [...]
let deployOp = contract.prepareDeploy(bytecode: bytecode, constructor: contract.contract.constructor, parameters: parameters)!
deployOp.transaction.from = "" // your address
deployOp.transaction.gasLimitPolicy = .manual(3000000)
let result = try await deployTx.writeToChain(password: "web3swift")
```

### Sending network request to a node
```swift
func feeHistory(blockCount: UInt, block: BlockNumber, percentiles:[Double]) async throws -> Web3.Oracle.FeeHistory {
    let requestCall: APIRequest = .feeHistory(blockCount, block, percentiles)
    let response: APIResponse<Web3.Oracle.FeeHistory> = try await APIRequest.sendRequest(with: web3.provider, for: requestCall) /// explicitly declaring `Result` type is **required**.
    return response.result
}
```
## Build from source
### SPM
```bash
git clone https://github.com/web3swift-team/web3swift.git
cd web3swift
swift build
```

## Requirements
- iOS 13.0 / macOS 10.15
- Xcode 15.0
- Swift 5.9

## Documentation
See [Example usage](#example-usage), the [FAQ](https://github.com/web3swift-team/web3swift/wiki/FAQ), and the documentation comments in the public API. DocC hosting is tracked in [#693](https://github.com/web3swift-team/web3swift/issues/693).

## Projects that are using web3swift
Please take a look at [Our customers](https://github.com/web3swift-team/web3swift/wiki/Our-Customers) wiki page.

## Support

**[Join our discord](https://discord.gg/8bHCNmhS7x) and [Telegram](https://t.me/web3swift) if you need support or want to contribute to web3swift development!**

- If you **need help**, please take a look at our [FAQ](https://github.com/web3swift-team/web3swift/wiki/FAQ "") or [open an issue](https://github.com/web3swift-team/web3swift/issues).
- If you'd like to **see web3swift best practices**, check [Projects that using web3swift](https://github.com/web3swift-team/web3swift/wiki/Our-Customers).
- If you **found a bug**, [open an issue](https://github.com/web3swift-team/web3swift/issues).

## Development

The local integration tests and CI use [Anvil](https://www.getfoundry.sh/introduction/installation/). After installing Foundry, start Anvil in one terminal:

```bash
anvil --port 8545
```

From the repository root, run the local suite in another terminal:

```bash
swift test --filter localTests
```

The remote suite requires internet access and runs separately. See the [contribution guide](CONTRIBUTION.md#tests) for CI and provider settings.

### Before you commit

Install [pre-commit](https://pre-commit.com) and run `pre-commit install` from the repository root to enable repository checks. CI also runs SwiftLint.

## Contribute

Find or open an [issue](https://github.com/web3swift-team/web3swift/issues), then submit changes in a [pull request](https://github.com/web3swift-team/web3swift/pulls) targeting `develop`. See the [contribution guide](CONTRIBUTION.md) for the test commands and PR checklist.

- Ether wallet address: `0x6A3738c6299f45c31697aceA647D49EdCC9C28A4`

<img src="https://raw.githubusercontent.com/skywinder/web3swift/develop/img/Ether-donations.jpeg" width="300" />

## Credits

- Alex Vlasov, [@shamatar](https://github.com/shamatar) - for the initial implementation
- Petr Korolev, [@skywinder](https://github.com/skywinder) - bootstrap and continuous support
- Anton Grigorev, [@baldyash](https://github.com/BaldyAsh) - core contributor, who use it and making a lot of improvements
- Yaroslav Yashin [@yaroslavyaroslav](https://github.com/yaroslavyaroslav) - core contributor of 3.0.0 and later releases.
- Thanks to [web3swift's growing list of contributors](https://github.com/web3swift-team/web3swift/graphs/contributors).

## Security Disclosure

If you believe you have identified a security vulnerability with web3swift, you should report it as soon as possible via email to [web3swift@oxor.io](mailto:web3swift@oxor.io). Please do not post it to a public issue tracker.

## License

web3swift is available under the Apache License 2.0 license. See the [LICENSE](LICENSE.md) for details.
