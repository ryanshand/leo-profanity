/// An offline, whole-token filter. Copies can be configured independently.
public struct ProfanityFilter: Sendable {
    public private(set) var words: [String] = []
    public private(set) var allowlist: Set<String> = []
    private var lookup: Set<String> = []
    private var dictionaries = ["en": englishWords]

    /// Starts with English. Pass an empty array to start without active words.
    public init(words: [String]? = nil) {
        add(words ?? englishWords)
    }

    public mutating func add(_ word: String) {
        let key = word.lowercased()
        if !key.isEmpty, lookup.insert(key).inserted {
            words.append(key)
        }
    }

    public mutating func add(_ entries: [String]) {
        for entry in entries { add(entry) }
    }

    public mutating func remove(_ word: String) {
        remove([word])
    }

    public mutating func remove(_ entries: [String]) {
        lookup.subtract(entries.map { $0.lowercased() })
        words.removeAll { !lookup.contains($0) }
    }

    public mutating func clearList() {
        words.removeAll()
        lookup.removeAll()
    }

    public mutating func allow(_ entries: String...) {
        allowlist.formUnion(entries.map { $0.lowercased() })
    }

    public mutating func disallow(_ entries: String...) {
        allowlist.subtract(entries.map { $0.lowercased() })
    }

    public mutating func clearAllowlist() {
        allowlist.removeAll()
    }

    /// Unknown names fall back to English.
    public func dictionary(_ name: String = "en") -> [String] {
        dictionaries[name] ?? dictionaries["en"] ?? englishWords
    }

    public mutating func loadDictionary(_ name: String = "en") {
        clearList()
        add(dictionary(name))
    }

    /// Registers a snapshot and activates it immediately.
    public mutating func addDictionary(_ name: String, words entries: [String]) {
        clearList()
        add(entries)
        dictionaries[name] = words
    }

    /// Leaves the active list intact. Removing an English override restores the default.
    public mutating func removeDictionary(_ name: String) {
        dictionaries.removeValue(forKey: name)
    }

    public mutating func reset() {
        loadDictionary()
    }

    public func check(_ text: String) -> Bool {
        matches(in: text).next() != nil
    }

    /// Returns original spellings, including repeats, in encounter order.
    public func badWordsUsed(in text: String) -> [String] {
        matches(in: text).map { String(text[$0]) }
    }

    /// Repeats the replacement once per hidden Swift Character.
    public func clean(_ text: String, replacement: String = "*", keepingFirst count: Int = 0) -> String {
        let mask = replacement.isEmpty ? "*" : replacement
        var output = ""
        var cursor = text.startIndex
        for range in matches(in: text) {
            let token = text[range]
            let visible = min(max(count, 0), token.count)
            output += text[cursor..<range.lowerBound]
            output += token.prefix(visible)
            output += String(repeating: mask, count: token.count - visible)
            cursor = range.upperBound
        }
        output += text[cursor...]
        return output
    }

    private func matches(in text: String) -> AnyIterator<Range<String.Index>> {
        var remaining = text[...]
        return AnyIterator {
            while !remaining.isEmpty {
                let token = remaining.prefix { !$0.isWhitespace && $0 != "." && $0 != "," }
                remaining = remaining[token.endIndex...].dropFirst()
                guard !token.isEmpty else { continue }
                let key = token.lowercased()
                if lookup.contains(key), !allowlist.contains(key) {
                    return token.startIndex..<token.endIndex
                }
            }
            return nil
        }
    }
}
