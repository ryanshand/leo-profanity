# LeoProfanity for Swift

Check a message for words on a list, show a masked preview, or find exactly which words matched. LeoProfanity runs **on device**. The Swift library bundles 253 English entries and has no external dependencies. It makes no network calls and does not log or store your text.

This fork adds Swift to [jojoee/leo-profanity](https://github.com/jojoee/leo-profanity). Looking for npm or TypeScript? [Jump to the original JavaScript documentation](#upstream-javascript-documentation).

```swift
import LeoProfanity

let filter = ProfanityFilter()
let message = "Oh SHIT, not this shit again."

print(filter.check(message))                                   // true
print(filter.badWordsUsed(in: message))                        // ["SHIT", "shit"]
print(filter.clean(message))                                   // Oh ****, not this **** again.
print(filter.clean(message, replacement: "•", keepingFirst: 1)) // Oh S•••, not this s••• again.
```

`check` stops at the first match. `badWordsUsed(in:)` keeps the original spelling, order and repeats. `clean` returns a new string, leaving the input untouched.

## Add LeoProfanity to an app

Use a **Swift 6.0 or later** toolchain. The core library uses the Swift standard library. It builds for iOS, macOS, watchOS, tvOS and visionOS. The manifest leaves minimum OS versions to SwiftPM. The SwiftUI example below targets iOS. The Node.js requirements further down apply only to JavaScript.

### Xcode

1. Choose **File → Add Package Dependencies** and enter `https://github.com/ryanshand/leo-profanity.git`.
2. Select **Branch** and enter `master` to try the current code. Once the Swift tag is published, select **Exact Version** and enter `2.0.0` for a reproducible build.
3. Add the **LeoProfanity** library to your app target. In a Swift file, write `import LeoProfanity`.

### Swift Package Manager

For an existing package, copy the dependency and target product into the corresponding arrays in `Package.swift`. To try a standalone example, use this complete manifest and save the first example above as `Sources/FilterDemo/main.swift`. Run `swift run FilterDemo`.

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FilterDemo",
    dependencies: [
        .package(url: "https://github.com/ryanshand/leo-profanity.git", branch: "master")
    ],
    targets: [
        .executableTarget(
            name: "FilterDemo",
            dependencies: [.product(name: "LeoProfanity", package: "leo-profanity")]
        )
    ]
)
```

After the tag is available, replace `branch: "master"` with `exact: "2.0.0"`. The upstream JavaScript tags predate the Swift manifest.

## Preview a message on device

Add this view to your iOS app and present `MessagePreview()` from your existing SwiftUI view. The editable draft stays in local state. The preview updates as you type, including in airplane mode. This example adds a community rule for spoilers to the default English list.

```swift
import SwiftUI
import LeoProfanity

struct MessagePreview: View {
    @State private var draft = "Spoiler, the butler did it."

    private static let filter: ProfanityFilter = {
        var filter = ProfanityFilter()
        filter.add("spoiler")
        return filter
    }()

    var body: some View {
        Form {
            Section("Draft") {
                TextField("Message", text: $draft)
            }
            Section("Filtered preview") {
                Text(verbatim: Self.filter.clean(draft, replacement: "•"))
            }
        }
    }
}
```

| Draft | Filtered preview |
| --- | --- |
| Spoiler, the butler did it. | •••••••, the butler did it. |
| No spoilers here. | No spoilers here. |
| SPOILER! | SPOILER! |

The view only displays a preview. If you want to save or send the masked text, use the string returned by `clean` in your save or send action. The draft still contains the original input.

## Customize the filter

Start with `ProfanityFilter()` to extend English or `ProfanityFilter(words: [])` for your own rules. Each filter is a `Sendable` value. A copy can have different rules without changing the original.

```swift
import LeoProfanity

var chat = ProfanityFilter(words: [])
chat.add(["spoiler", "leak"])
chat.allow("leak")
print(chat.clean("Spoiler, LEAK.")) // *******, LEAK.

chat.disallow("leak")
chat.remove("spoiler")
print(chat.clean("Spoiler, LEAK.")) // Spoiler, ****.

chat.addDictionary("games", words: ["boss", "ending"])
print(chat.clean("Boss ending"))    // **** ******
chat.remove("boss")
print(chat.clean("Boss ending"))    // Boss ******
chat.loadDictionary("games")
print(chat.clean("Boss ending"))    // **** ******
chat.reset()
print(chat.words.count)             // 253
```

- **Active words.** Inspect `words`, edit with `add` and `remove`, or empty with `clearList()`. Entries are lowercased and deduplicated. Empty entries are ignored.
- **Exceptions.** `allow` skips words in all three operations. `disallow` removes exceptions. The `allowlist` survives dictionary changes and `reset()`. Use `clearAllowlist()` to clear it.
- **Named lists.** `addDictionary` saves and activates a snapshot. `dictionary("games")` reads it without switching. `removeDictionary("games")` deletes the snapshot while keeping active words. Unknown names fall back to English. `reset()` loads `"en"`. Supply your own lists for other languages.

## What matches?

Matching ignores case and compares **whole tokens**. Whitespace (including tabs and line breaks), commas and periods separate tokens. Other punctuation stays attached. With `spoiler` on the list, `Spoiler,` matches, while `spoilers`, `spoiler!` and `spoiler-free` pass through.

Masking repeats the replacement once per hidden Swift `Character`. An empty replacement uses `*`. The visible prefix keeps its original case and is limited to the word length. These Unicode and whitespace rules [differ slightly from upstream](docs/Swift.md#usage).

A word list can miss disguised spellings, phrases and context, and can flag harmless uses. Test your own examples before using the result to block posts. Run `swift test` in this repository to check the Swift implementation and its dictionary against the upstream JSON.

## License and attribution

The Swift port and upstream code use the [MIT license](LICENSE). Copyright (c) 2017 Nathachai Thongniran. Keep the full copyright and permission notice when redistributing the software.

The English dictionary reproduces upstream’s adaptation of the [Shutterstock / LDNOOBW list](https://github.com/LDNOOBW/List-of-Dirty-Naughty-Obscene-and-Otherwise-Bad-Words) under [CC BY 4.0](docs/CC-BY-4.0.txt). This port converts JSON to Swift literals without changing entries. Include the [dictionary attribution and license](docs/Swift.md#attribution-and-redistribution) in redistributions, including app acknowledgments.

---

## Upstream JavaScript documentation

[![npm version](https://badge.fury.io/js/leo-profanity.svg)](https://badge.fury.io/js/leo-profanity)
[![Download - npm](https://img.shields.io/npm/dt/leo-profanity.svg)](https://www.npmjs.com/package/leo-profanity)
[![License - npm](https://img.shields.io/npm/l/leo-profanity.svg)](http://opensource.org/licenses/MIT)
[![install size](https://packagephobia.com/badge?p=leo-profanity)](https://packagephobia.com/result?p=leo-profanity)
[![semantic-release](https://img.shields.io/badge/%20%20%F0%9F%93%A6%F0%9F%9A%80-semantic--release-e10079.svg?style=flat-square)](https://github.com/semantic-release/semantic-release)
[![Mutation testing badge](https://img.shields.io/endpoint?style=flat&url=https%3A%2F%2Fbadge-api.stryker-mutator.io%2Fgithub.com%2Fjojoee%2Fleo-profanity%2Fmaster)](https://dashboard.stryker-mutator.io/reports/github.com/jojoee/leo-profanity/master)

[![continuous integration](https://github.com/jojoee/leo-profanity/actions/workflows/continuous-integration.yml/badge.svg)](https://github.com/jojoee/leo-profanity/actions/workflows/continuous-integration.yml)
[![release](https://github.com/jojoee/leo-profanity/actions/workflows/release.yml/badge.svg)](https://github.com/jojoee/leo-profanity/actions/workflows/release.yml)
[![runnable](https://github.com/jojoee/leo-profanity/actions/workflows/runnable.yml/badge.svg)](https://github.com/jojoee/leo-profanity/actions/workflows/runnable.yml)
[![codecov](https://codecov.io/gh/jojoee/leo-profanity/branch/master/graph/badge.svg)](https://codecov.io/gh/jojoee/leo-profanity)

Profanity filter, based on "Shutterstock" dictionary. [Demo page](https://jojoee.github.io/leo-profanity/), [API document page](https://jojoee.github.io/leo-profanity/doc/LeoProfanity.html)

## Requirements

Node.js 18 or higher. TypeScript definitions included.

## Installation

```
// npm
npm install leo-profanity
npm install leo-profanity --no-optional # install only English bad word dictionary

// yarn
yarn add leo-profanity
yarn add leo-profanity --ignore-optional # install only English bad word dictionary

// Bower
bower install leo-profanity
// dictionary/default.json

// githack
<script src="https://raw.githack.com/jojoee/bahttext/master/src/index.js"></script>
const filter = LeoProfanity
filter.clearList()
filter.add(["boobs", "butt"])
```

## Example usage for npm

```javascript
// support languages: en, fr, ru

const filter = require('leo-profanity');

// output: I have ****, etc.
filter.clean('I have boob, etc.');

// replace current dictionary with the french
filter.loadDictionary('fr');

// create new dictionary
filter.addDictionary('th', ['หนึ่ง', 'สอง', 'สาม', 'สี่', 'ห้า']);
```

### TypeScript

```typescript
import filter from 'leo-profanity';

// Basic usage
filter.clean('I have boob'); // 'I have ****'

// With options object
filter.clean('I have boob', { replaceKey: '+', nbLetters: 2 }); // 'I have bo++'
```

### Whitelist

Exclude specific words from being filtered:

```javascript
const filter = require('leo-profanity');

// Add words to whitelist
filter.addWhitelist('ass');
filter.addWhitelist(['boob', 'butt']);

// These words will not be filtered
filter.clean('I have ass'); // 'I have ass'
filter.check('I have ass'); // false

// Remove from whitelist
filter.removeWhitelist('ass');

// Clear all whitelisted words
filter.clearWhitelist();

// Get all whitelisted words
filter.getWhitelist(); // []
```

### Options Object

The `clean()` method supports an options object:

```javascript
const filter = require('leo-profanity');

// Traditional positional parameters
filter.clean('I have boob', '+', 2); // 'I have bo++'

// Options object (recommended)
filter.clean('I have boob', { replaceKey: '+', nbLetters: 2 }); // 'I have bo++'

// Partial options
filter.clean('I have boob', { replaceKey: '-' }); // 'I have ----'
filter.clean('I have boob', { nbLetters: 2 }); // 'I have bo**'
```

See more here [LeoProfanity - Documentation](https://jojoee.github.io/leo-profanity/doc/LeoProfanity.html)

## Algorithm

This project decide to split it into 2 parts,  `Sanitize` and `Filter`
and these below is a interesting algorithms.

### Sanitize

```
Attempt 1 (1.1): Convert all into lowercase string
Example:
- "SomeThing" to "something"
Advantage:
- Simple to understand
- Simple to implement
Disadvantage or Caution:
- Will ignore "case sensitive" word

Attempt 2 (1.2): Turn "similar-like" symbol to alphabet
Example:
- "@" to "a"
- "5" or "$" to "s"
- "@ss" to "ass"
- "b00b" to "boob"
- "a$$a$$in" to "assassin"
Advantage:
- Detect some trick words
Disadvantage or Caution:
- False positive
- Subjective, which depends on each person think about the symbol
- Limit user imagination (user cannot play with word)
  e.g. "joe@ssociallife.com"
  e.g. user want to try something funny like "a$$a$$in"

Attempt 3 (1.3): Replace "." and "," with space to separate words
In some sentence, people usually using "." and "," to connect or end the sentence
Example:
- "I like a55,b00b.t1ts" to "I like a55 b00b t1ts"
Advantage:
- Increase founding possibility e.g. "I like a55,b00b.t1ts"
Disadvantage or Caution:
- Disconnect some words e.g. "john.doe@gmail.com"
```

### Filter

```
Attempt 1 (2.1): Split into array (or using regex)
Using space to split "word string" into "word array" then check by profanity word list
Example:
- "I like ass boob" to ["I", "like", "ass", "boob"]
Advantage:
- Simple to implement
Disadvantage:
- Need proper list of profanity word
- Some "false positive" e.g. Great tit (https://en.wikipedia.org/wiki/Great_tit)

Attempt 2 (2.2): Filter word inside (with or without space)
Detect all alphabet that contain "profanity word"
Example:
- "thistextisfunnyboobsanda55" which contains suspicious words: "boobs", "a55"
Advantage:
- Can detect "un-spaced" profanity word
Disadvantage:
- Many "false positive" e.g. http://www.morewords.com/contains/ass/, Clbuttic mistake (filter mistake)
```

### In Summary
- We don't know all methods that can produce profanity word
  (e.g. how many different ways can you enter a55 ?)
- There have a non-algorithm-based approach to achieve it (yet)
- People will always find a way to connect with each other
  (e.g. [Leet](https://en.wikipedia.org/wiki/Leet))

**So, this project decide to go with 1.1, 1.3 and 2.1.**

(note - you can found other attempts in "Reference" section)

## CMD

```
npm run test.watch
npm run validate
npm run doc.generate

# test npm publish
npm publish --dry-run

# mutation test
npm install -g stryker-cli
stryker init
export STRYKER_DASHBOARD_API_KEY=<the_project_api_token>
echo $STRYKER_DASHBOARD_API_KEY
npx stryker run
```

## Reference
- Inspired by [jwils0n/profanity-filter](https://github.com/jwils0n/profanity-filter)
- Algorithm / Discussion
  - ["similar-like" symbol to alphabet](http://stackoverflow.com/questions/24515/bad-words-filter#answer-24615)
  - [Replace Bad words using Regex](http://stackoverflow.com/questions/3342011/replace-bad-words-using-regex)
  - [Clbuttic](http://www.computerhope.com/jargon/c/clbuttic.htm)
  - [The Clbuttic Mistake](http://thedailywtf.com/articles/The-Clbuttic-Mistake-)
  - [The Clbuttic Mistake: When obscenity filters go wrong](http://www.telegraph.co.uk/news/newstopics/howaboutthat/2667634/The-Clbuttic-Mistake-When-obscenity-filters-go-wrong.html)
  - [Obscenity Filters: Bad Idea, or Incredibly Intercoursing Bad Idea?](https://blog.codinghorror.com/obscenity-filters-bad-idea-or-incredibly-intercoursing-bad-idea/)
  - [How do you implement a good profanity filter?](http://stackoverflow.com/questions/273516/how-do-you-implement-a-good-profanity-filter)
  - [The Untold History of Toontown’s SpeedChat (or BlockChattm from Disney finally arrives)](http://habitatchronicles.com/2007/03/the-untold-history-of-toontowns-speedchat-or-blockchattm-from-disney-finally-arrives/)
  - [Profanity Filter Performance in Java](http://softwareengineering.stackexchange.com/questions/91177/profanity-filter-performance-in-java)
- Resource bad-word list
  - [Bad words list (458 words) by Alejandro U. Alvarez](https://urbanoalvarez.es/blog/2008/04/04/bad-words-list/)
  - DansGuardian - [dansguardian.org](http://dansguardian.org/), [DansGuardian Phraselists](http://contentfilter.futuragts.com/phraselists/)
  - [Seven dirty words](https://en.wikipedia.org/wiki/Seven_dirty_words)
  - [Shutterstock](https://github.com/LDNOOBW/List-of-Dirty-Naughty-Obscene-and-Otherwise-Bad-Words)
  - [MauriceButler/badwords](https://github.com/MauriceButler/badwords)
  - http://www.cs.cmu.edu/~biglou/resources/bad-words.txt
