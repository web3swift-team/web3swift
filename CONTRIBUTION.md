# Contribution guide
## Version convention
We’re conforming [default versions convention](https://semver.org/).
So in the `1.0.0` version, each position means the following:
- 1.\*.* — **major release**. Includes breaking changes. As the result, your old code will break with the new version;
- \*.1.* — **minor release**. Added one or more new features to the lib and no breaking changes were introduced. Everything will work as expected, no changes are required in your projects;
- \*.*.1 — **patch release**. Fixed one or more bugs, performed code refactoring, updated documentation or did something with the existing code base that doesn’t include new features nor breaks current ones.

Discuss significant changes in an issue or pull request before implementation, and identify urgent fixes clearly.

## Distribution and future releases
Swift Package Manager is the supported distribution method for new development and releases. CocoaPods 3.3.4 is the final CocoaPods release; do not publish future pod versions. Keep the 3.3.4 tag available for existing installations. Update `Package.swift`, the changelog, and tests when changing dependencies or public behavior, and tag the reviewed release commit for SPM consumers.

## Choosing a task

Check the [open issues](https://github.com/web3swift-team/web3swift/issues?q=is%3Aissue+is%3Aopen) for existing work. Discuss significant changes in an issue before opening a pull request against `develop`.

## Code style

Follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/) and the repository's [SwiftLint configuration](.swiftlint.yml). Keep changes focused, document public APIs, and explain the reason for each change in the PR.

## Tests

- Put deterministic tests and integrations that use a local Anvil node in `Tests/web3swiftTests/localTests`. See the [development setup](README.md#development) to start Anvil and run the local suite.
- Put tests that reach external services in `Tests/web3swiftTests/remoteTests`. Run them with `swift test --filter remoteTests`. Set `ETHERSCAN_API_KEY` to include live Etherscan and `WEB3SWIFT_ETHEREUM_RPC_URL` to override the ENS test provider.
- The [Swift Package Manager workflow](.github/workflows/macOS-tests.yml) runs the local suite for PRs and includes the remote suite when triggered manually. The [CocoaPods workflow](.github/workflows/cocoapods.yml) is retained for manual checks of the final CocoaPods release.

## Good PR checklist
### Code
- [ ] All new functionality is covered by unit tests;
- [ ] All changes are focused on something specific, e.g. 1 feature 1 PR, 1 file refactored in 1 PR (depends on how much was refactored, etc.);
- [ ] No redundant files are added (build cache, Xcode breakpoints settings and so on);
- [ ] Documentation is added or updated. Refactoring a function with no documentation - add documentation. Fixing a bug - updated documentation to reflect changes correctly.

### Info
- [ ] Short and understandable PR title;
- [ ] Link the relevant issue when applicable.
- [ ] PR description filled with detailed explanation of what was changed and reasons for the changes made.

### Codestyle
- [ ] All public method have `///` styled comments;
- [ ] All magic or nonintuitive internal code parts are clearly explained with additional in inline comments;
- [ ] No commented out code is left in a PR.
