# Security policy

## Report a vulnerability privately

Email [web3swift@oxor.io](mailto:web3swift@oxor.io) if you suspect a security issue in web3swift or a dependency as used by the library. Please keep details out of public issues, pull requests, discussions and community chats while maintainers investigate.

The following details help maintainers reproduce and assess the issue.

- The affected web3swift version or commit, installation method, Swift version and OS.
- The affected API, expected behavior, observed behavior and potential impact.
- Minimal steps to reproduce with synthetic data on a disposable local chain, such as Anvil.
- Redacted diagnostics and any workaround you have verified.

**Never send private keys, recovery phrases, passwords, keystore files, API tokens or signed transactions that could be broadcast.** Remove credentials from URLs, headers, logs, screenshots and crash reports. If reproduction requires sensitive material, describe the conditions instead.

## Update your app

Use [Swift Package Manager](README.md#installation) for current releases. The final CocoaPods version was 3.3.4 and does not receive subsequent fixes. Check the [changelog](CHANGELOG.md) and [published releases](https://github.com/web3swift-team/web3swift/releases) for fixes and migration steps. Verify the version your app actually resolves in `Package.resolved`.

See the [integration checklist](README.md#security) for RPC trust, key handling and transaction approval.
