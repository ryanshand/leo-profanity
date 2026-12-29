import Foundation
import Testing
import LeoProfanity

@Test func englishMatchesUpstream() throws {
    let url = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("dictionary/default.json")
    let expected = try JSONDecoder().decode([String].self, from: Data(contentsOf: url))
    let filter = ProfanityFilter()
    #expect(filter.words == expected)
    #expect(filter.check("BOOB"))
    #expect(!filter.check("class"))
}

@Test(arguments: ["", ".,.", "   ", "bad!", "notbad", "bad-word", "(bad)", "bad?"])
func noMatch(_ input: String) {
    let filter = ProfanityFilter(words: ["bad"])
    #expect(!filter.check(input))
    #expect(filter.clean(input) == input)
    #expect(filter.badWordsUsed(in: input).isEmpty)
}

@Test func separatorsAndRepeats() {
    let filter = ProfanityFilter(words: ["bad"])
    let input = "OK, BaD..bad\tBAD\r\nbad  ."
    #expect(filter.check("ok\tBAD\nOK"))
    #expect(filter.clean(input) == "OK, ***..***\t***\r\n***  .")
    #expect(filter.badWordsUsed(in: input) == ["BaD", "bad", "BAD", "bad"])
}

@Test func masking() {
    let filter = ProfanityFilter(words: ["bad"])
    #expect(filter.clean("BAD", replacement: "xy", keepingFirst: 1) == "Bxyxy")
    #expect(filter.clean("BAD", replacement: "", keepingFirst: -1) == "***")
    #expect(filter.clean("BAD", keepingFirst: .max) == "BAD")
}

@Test func unicode() {
    let filter = ProfanityFilter(words: ["café", "🧑🏽‍💻"])
    #expect(filter.clean("Cafe\u{301},🧑🏽‍💻") == "****,*")
}

@Test func activeListIsolation() {
    var filter = ProfanityFilter(words: [])
    filter.add("BAD")
    filter.add(["Bad", "", "second"])
    let copy = filter
    filter.remove(["SECOND", "unknown"])
    #expect(filter.words == ["bad"])
    filter.remove("BAD")
    #expect(filter.words.isEmpty)
    #expect(copy.words == ["bad", "second"])
}

@Test func snapshotsAndFallback() {
    var filter = ProfanityFilter()
    let english = filter.words
    filter.addDictionary("custom", words: ["One", "one"])
    #expect(filter.words == ["one"])
    filter.clearList()
    #expect(filter.words.isEmpty)
    filter.loadDictionary("custom")
    filter.removeDictionary("custom")
    #expect(filter.words == ["one"])
    #expect(filter.dictionary("custom") == english)
    filter.loadDictionary("unknown")
    #expect(filter.words == english)
    filter.addDictionary("en", words: ["override"])
    filter.removeDictionary("en")
    filter.reset()
    #expect(filter.words == english)
}

@Test func independentAllowlist() {
    var filter = ProfanityFilter()
    filter.allow("BOOB", "bad")
    filter.reset()
    #expect(!filter.check("boob"))
    filter.addDictionary("custom", words: ["bad", "other"])
    #expect(filter.clean("Bad other") == "Bad *****")
    #expect(filter.badWordsUsed(in: "Bad other") == ["other"])
    filter.disallow("BAD")
    #expect(filter.check("bad"))
    filter.clearAllowlist()
    #expect(filter.allowlist.isEmpty)
}
