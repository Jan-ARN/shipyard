# Profile: mac-app

For native macOS apps and menu-bar tools. Reference: the project at `REFERENCE_MAC_APP` in the shipyard config (`${XDG_CONFIG_HOME:-~/.config}/shipyard/config`), if set (Swift Package, unit tests with fakes, `SECURITY.md`).

## Stack

Swift Package Manager, Swift 6 strict concurrency, XCTest or Swift Testing, `build.sh` that builds, ad-hoc signs and installs.

## Layout

```
Package.swift
Sources/<ToolName>/        app entry and UI only
Sources/<ToolName>Core/    logic, testable without UI
Tests/<ToolName>CoreTests/
build.sh
check.sh                   swift build && swift test
SECURITY.md                only if the app handles secrets or privileges
```

Keep UI files under about 300 lines; a 956-line `AppUI.swift` is the counterexample. No `*.before-<x>` backup files; that is what git is for.

## Security defaults

- Secrets in the keychain with the narrowest access control; never in UserDefaults or plist files.
- Anything reachable from other processes (XPC, local HTTP, URL schemes) validates its caller.

## Check and CI

`./check.sh`. CI on `macos-latest` with checkout pinned to a SHA resolved at scaffold time, then `./check.sh`.
