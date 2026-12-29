# LeoProfanity for Swift

The root Package.swift exports the LeoProfanity library for Swift 6.0 or later.
The original JavaScript implementation, examples, dictionary and notices remain
in this fork. SwiftPM builds only the Swift targets.

## Installation

For local development, add the checkout as a local package in Xcode or use
`.package(path: "../leo-profanity-swift")` with package identity
`leo-profanity-swift` in the consuming target.

To use the public branch now, follow the [SwiftPM example](../README.md#swift-package-manager). Once tag `2.0.0` is published, pin it in your manifest's dependencies.

```swift
.package(url: "https://github.com/ryanshand/leo-profanity.git", exact: "2.0.0")
```

Add the library to your target's dependencies.

```swift
.product(name: "LeoProfanity", package: "leo-profanity")
```

In Xcode, choose Add Package Dependencies, enter the same URL, select Exact
Version 2.0.0 once available, and link LeoProfanity. The Swift sources live on the
`swift-package` branch. Upstream JavaScript tags may lack the manifest.

## Usage

```swift
import LeoProfanity

var filter = ProfanityFilter()
filter.add(["spoiler", "example"])
filter.allow("example")
let found = filter.check("Spoiler, example") // true
let masked = filter.clean("Spoiler, example", keepingFirst: 1) // S******, example
let matches = filter.badWordsUsed(in: "Spoiler, SPOILER") // ["Spoiler", "SPOILER"]
filter.disallow("example")
filter.remove("spoiler")
filter.addDictionary("local", words: ["sample"])
filter.loadDictionary("en")
filter.removeDictionary("local")
```

- An instance starts with English. Use `ProfanityFilter(words: [])` for a blank
  list. Inspect `words`, edit with `add` or `remove`, empty with `clearList()`,
  and reload English with `reset()`. Copies have independent state.
- `dictionary(_:)` reads a snapshot. Registering activates it. Active edits
  leave snapshots unchanged. Unknown names fall back to English. Removing a
  snapshot leaves active words intact. Removing an English override restores
  the built-in fallback. The allowlist persists until edited or cleared with
  `clearAllowlist()`. Optional third-party French and Russian lists are excluded.
- Matching uses whole tokens separated by whitespace, commas or periods.
  Other punctuation stays attached. All operations recognize tabs and newlines,
  unlike upstream check. Entries are lowercased, deduplicated in input order
  and empty entries ignored. There is no phrase or obfuscation detection.
- Masking counts Swift Characters instead of UTF-16 units, preserves original
  prefix casing and clamps the visible count to the token length. An empty
  replacement defaults to an asterisk. Review false positives and missed
  matches before using this for moderation. Do not claim complete protection.

## Build and review

Run `swift build` and `swift test` at the repository root. No Node tools,
external packages, credentials, entitlements, App Store configuration or
runtime network access are required. No text is logged or persisted.
The English array in Sources/LeoProfanity/English.swift mirrors
dictionary/default.json. After dictionary updates, copy the JSON array into
the Swift initializer, check Swift string escaping and rerun the parity test.

Before publishing, review the inherited GitHub Actions workflows. The upstream
release workflow runs semantic-release following successful master CI.
SwiftPM requires no npm release or token.

## Attribution and redistribution

Adapted from [jojoee/leo-profanity](https://github.com/jojoee/leo-profanity/tree/fd3c68e5f0415cdb103210109a775f4a2dd9bd90).
The Swift code uses the same [MIT license](../LICENSE).
Copyright (c) 2017 Nathachai Thongniran. Retain the full license and notice.

The English list is the upstream adaptation of the
[Shutterstock / LDNOOBW word list](https://github.com/LDNOOBW/List-of-Dirty-Naughty-Obscene-and-Otherwise-Bad-Words)
([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)).
This port converts the upstream JSON to Swift literals without changing the words.
Include this attribution, source, changes and [license](CC-BY-4.0.txt)
with redistributions of the data, including in app acknowledgments.
