# Profile: mac-app

For native macOS apps and menu-bar tools. Reference: the project at `REFERENCE_MAC_APP` in the shipyard config (`${XDG_CONFIG_HOME:-~/.config}/shipyard/config`), if set (Swift Package, unit tests with fakes, `SECURITY.md`).

## Stack

Swift Package Manager, Swift 6 strict concurrency, XCTest or Swift Testing, SwiftLint, `build.sh` that builds, ad-hoc signs and installs.

## Layout

```
Package.swift
Sources/<ToolName>/        app entry and UI only
Sources/<ToolName>Core/    logic, testable without UI
Tests/<ToolName>CoreTests/
build.sh
check.sh                   from files/: swiftlint, swift build, swift test
.swiftlint.yml             from files/
SECURITY.md                only if the app handles secrets or privileges
```

Keep UI files under about 300 lines; a 956-line `AppUI.swift` is the counterexample. No `*.before-<x>` backup files; that is what git is for.

## Security defaults

- Secrets in the keychain with the narrowest access control; never in UserDefaults or plist files.
- Anything reachable from other processes (XPC, local HTTP, URL schemes) validates its caller.

## Check and CI

`./check.sh` runs SwiftLint (`strict: true`, so warnings fail), then builds and tests. It does not install SwiftLint; it stops with a message if `swiftlint` is not on PATH. Locally that means the user installs it (`brew install swiftlint`); ask before running that.

CI on a macOS runner image whose readme lists SwiftLint (`macos-15` does as of Dec 2026; check before choosing another), with checkout pinned to a SHA resolved at scaffold time, then `./check.sh`.
