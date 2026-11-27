import Foundation

final class VocabularyRepository {
    let grade: String
    let publisher: String
    let units: [UnitSection]
    let appendixSections: [UnitSection]

    var allSections: [UnitSection] {
        units + appendixSections
    }

    var unitWords: [WordItem] {
        units.flatMap(\.words)
    }

    var allWords: [WordItem] {
        allSections.flatMap(\.words)
    }

    init() {
        guard let url = Bundle.main.url(forResource: "en_word_list_4_last", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode(RawWordList.self, from: data) else {
            self.grade = "四年级上学期"
            self.publisher = "上海教育出版社"
            self.units = []
            self.appendixSections = []
            return
        }

        self.grade = raw.grade
        self.publisher = raw.publisher

        self.units = raw.units.map { rawUnit in
            let meta = UnitMetadata.unitTable[rawUnit.unit] ?? UnitMetadata(
                unitCode: rawUnit.unit,
                englishTitle: rawUnit.unit,
                chineseTitle: rawUnit.unit,
                subtitle: "",
                iconEmoji: "📘",
                gradientStartHex: "FF85A1",
                gradientEndHex: "FFB3C6",
                accentHex: "FF5C8A"
            )
            let items = rawUnit.words.map { rawWord -> WordItem in
                let info = WordEnrichmentData.lookup(unitId: rawUnit.unit, word: rawWord.word)
                return WordItem(
                    id: "\(rawUnit.unit)::\(rawWord.word)",
                    word: rawWord.word,
                    meaning: rawWord.meaning,
                    isCore: rawWord.isCore,
                    isStar: rawWord.isStar,
                    unitId: rawUnit.unit,
                    unitTitle: "\(rawUnit.unit) · \(meta.chineseTitle)",
                    emoji: info.emoji,
                    phonetic: info.phonetic,
                    exampleEn: info.exampleEn,
                    exampleZh: info.exampleZh,
                    isAppendix: false
                )
            }
            return UnitSection(
                id: rawUnit.unit,
                unitCode: meta.unitCode,
                englishTitle: meta.englishTitle,
                chineseTitle: meta.chineseTitle,
                subtitle: meta.subtitle,
                iconEmoji: meta.iconEmoji,
                gradientStartHex: meta.gradientStartHex,
                gradientEndHex: meta.gradientEndHex,
                accentHex: meta.accentHex,
                isAppendix: false,
                words: items
            )
        }

        let appendixPairs: [(String, [RawAppendixWord])] = [
            ("proper_nouns", raw.appendix.properNouns),
            ("months", raw.appendix.months),
            ("cardinal_numbers", raw.appendix.cardinalNumbers),
            ("ordinal_numbers", raw.appendix.ordinalNumbers)
        ]

        self.appendixSections = appendixPairs.map { key, list in
            let meta = UnitMetadata.appendixTable[key]!
            let unitId = "appendix.\(key)"
            let items = list.map { rawWord -> WordItem in
                let info = WordEnrichmentData.lookup(unitId: key, word: rawWord.word)
                return WordItem(
                    id: "\(unitId)::\(rawWord.word)",
                    word: rawWord.word,
                    meaning: rawWord.meaning,
                    isCore: false,
                    isStar: false,
                    unitId: unitId,
                    unitTitle: meta.chineseTitle,
                    emoji: info.emoji,
                    phonetic: info.phonetic,
                    exampleEn: info.exampleEn,
                    exampleZh: info.exampleZh,
                    isAppendix: true
                )
            }
            return UnitSection(
                id: unitId,
                unitCode: meta.unitCode,
                englishTitle: meta.englishTitle,
                chineseTitle: meta.chineseTitle,
                subtitle: meta.subtitle,
                iconEmoji: meta.iconEmoji,
                gradientStartHex: meta.gradientStartHex,
                gradientEndHex: meta.gradientEndHex,
                accentHex: meta.accentHex,
                isAppendix: true,
                words: items
            )
        }
    }
}
