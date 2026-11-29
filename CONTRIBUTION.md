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
Please take it from the [roadmap](https://hackmd.io/G5znP3xAQY-BVc1X8Y1jSg) or from the [opened issues](https://github.com/skywinder/web3swift/issues?q=is:issue+is:open+sort:updated-desc "").

> If you want to make something completely new and purely magical, please drop us a message somewhere before you start (e.g. in [Discord](https://discord.com/invite/8bHCNmhS7x) in #contributors channel). Some features could be already planned but for a later stages or not planned (purposefuly not willing to include) at all.

## Codestyle guideline
- `swiftlint` check should goes with no warnings.
- Here’s some more detailed and human readable code style [guidelines](https://hackmd.io/8bACoAnTSsKc55Os596yCg) (you can add there some suggestion if you’d like to).
- We use [swift](https://www.swift.org/documentation/api-design-guidelines/) name convention.

## Tests guideline
1. Cover each new public method with tests.
2. If you’re implementing some big feature encapsulate it in Separate file.
3. Choose one of the two directory to add test case:
	* `localTests` — tests which could be ran without needing to connecting to real Ethereum network.
	* `remoteTests` — tests which needing connection to real Ethereum network to be ran.
4. Run `swift test` for the affected tests. Some integration tests require a local Ethereum node; remote tests need network access and configured providers. CI runs local tests for pull requests; run the Swift Package Manager workflow manually to include the remote suite.

## Hacks & tricks & magic
### TestPlans
In ci/cd we’re using Xcode test plans feature to spread tests to local and remote one. So any time you’re adding any new test suit (file) please exclude it from `LocalTests.xctestplan` rather `RemoteTests.xctestplan` depends on what tests group it included.

### Swift package manager
Please add any files unused due build process to `excludeFiles` array in `Package.swift`.

### Carthage
Please do not forget to add & remove all new or dropped files and dependencies in carthage `.xcodeproj` file if you’re working with project anywhere but carthage project.

### CocoaPods
The 3.3.4 podspecs and their tests document the final CocoaPods release. Future changes and releases do not require CocoaPods support. The historical CocoaPods workflow is available for manual runs only.

### GitHub actions
You’re able to use our github actions checks in your fork without needing to make PR to this repo. To get that just add your branch name to the branch list in file on path `.github/actions/ci.yml` to let the magic happening like follow:

```yml
on:
  push:
    branches:
      - master
      - develop
      - hotfix
      - #YOUR_REPO_NAME#
```

> Please remove your branch from this list before making PR.

## Good PR checklist
### Code
- [ ] All new functionality is covered by unit tests;
- [ ] All changes are focused on something specific, e.g. 1 feature 1 PR, 1 file refactored in 1 PR (depends on how much was refactored, etc.);
- [ ] No redundant files are added (build cache, Xcode breakpoints settings and so on);
- [ ] Documentation is added or updated. Refactoring a function with no documentation - add documentation. Fixing a bug - updated documentation to reflect changes correctly.

### Info
- [ ] Short and understandable PR title;
- [ ] Issue or roadmap goal is attached if applicable;
- [ ] PR description filled with detailed explanation of what was changed and reasons for the changes made.

### Codestyle
- [ ] All public method have `///` styled comments;
- [ ] All magic or nonintuitive internal code parts are clearly explained with additional in inline comments;
- [ ] No commented out code is left in a PR.
