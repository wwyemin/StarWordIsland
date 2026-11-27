import Foundation

// MARK: - Raw JSON Models

struct RawWordList: Codable {
    let grade: String
    let publisher: String
    let units: [RawUnit]
    let appendix: RawAppendix
}

struct RawUnit: Codable {
    let unit: String
    let words: [RawWord]
}

struct RawWord: Codable {
    let word: String
    let meaning: String
    let isCore: Bool
    let isStar: Bool

    enum CodingKeys: String, CodingKey {
        case word
        case meaning
        case isCore = "is_core"
        case isStar = "is_star"
    }
}

struct RawAppendix: Codable {
    let properNouns: [RawAppendixWord]
    let months: [RawAppendixWord]
    let cardinalNumbers: [RawAppendixWord]
    let ordinalNumbers: [RawAppendixWord]

    enum CodingKeys: String, CodingKey {
        case properNouns = "proper_nouns"
        case months
        case cardinalNumbers = "cardinal_numbers"
        case ordinalNumbers = "ordinal_numbers"
    }
}

struct RawAppendixWord: Codable {
    let word: String
    let meaning: String
}

// MARK: - App Domain Models

struct WordItem: Identifiable, Hashable {
    let id: String
    let word: String
    let meaning: String
    let isCore: Bool
    let isStar: Bool
    let unitId: String
    let unitTitle: String
    let emoji: String
    let phonetic: String
    let exampleEn: String
    let exampleZh: String
    let isAppendix: Bool

    var isPhraseOrSentence: Bool {
        word.contains(" ")
    }

    var cleanLettersForSpelling: [Character] {
        Array(word)
    }
}

struct UnitSection: Identifiable, Hashable {
    let id: String
    let unitCode: String
    let englishTitle: String
    let chineseTitle: String
    let subtitle: String
    let iconEmoji: String
    let gradientStartHex: String
    let gradientEndHex: String
    let accentHex: String
    let isAppendix: Bool
    let words: [WordItem]

    static func == (lhs: UnitSection, rhs: UnitSection) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct UnitMetadata {
    let unitCode: String
    let englishTitle: String
    let chineseTitle: String
    let subtitle: String
    let iconEmoji: String
    let gradientStartHex: String
    let gradientEndHex: String
    let accentHex: String

    static let unitTable: [String: UnitMetadata] = [
        "Unit 1": UnitMetadata(
            unitCode: "Unit 1",
            englishTitle: "Where do people live?",
            chineseTitle: "城市与乡村",
            subtitle: "City, flat & quiet farm",
            iconEmoji: "🏙️",
            gradientStartHex: "FF85A1",
            gradientEndHex: "FFB3C6",
            accentHex: "FF5C8A"
        ),
        "Unit 2": UnitMetadata(
            unitCode: "Unit 2",
            englishTitle: "Where do animals live?",
            chineseTitle: "动物的家",
            subtitle: "Eagles, owls & honeybees",
            iconEmoji: "🦉",
            gradientStartHex: "6BCBFF",
            gradientEndHex: "9CE0FF",
            accentHex: "3B9EFF"
        ),
        "Unit 3": UnitMetadata(
            unitCode: "Unit 3",
            englishTitle: "How do we use numbers?",
            chineseTitle: "趣味数字",
            subtitle: "Plus, minus & odd numbers",
            iconEmoji: "🔢",
            gradientStartHex: "A08BFF",
            gradientEndHex: "C5B8FF",
            accentHex: "7C62FF"
        ),
        "Unit 4": UnitMetadata(
            unitCode: "Unit 4",
            englishTitle: "What do we buy?",
            chineseTitle: "开心超市",
            subtitle: "Shopping list & yummy treats",
            iconEmoji: "🛒",
            gradientStartHex: "FFB547",
            gradientEndHex: "FFD480",
            accentHex: "F59316"
        ),
        "Unit 5": UnitMetadata(
            unitCode: "Unit 5",
            englishTitle: "How are the seasons different?",
            chineseTitle: "四季魔法",
            subtitle: "Spring, summer, autumn & winter",
            iconEmoji: "🌸",
            gradientStartHex: "FF7BB0",
            gradientEndHex: "FFA8D0",
            accentHex: "F25293"
        ),
        "Unit 6": UnitMetadata(
            unitCode: "Unit 6",
            englishTitle: "What's amazing about plants?",
            chineseTitle: "神奇植物",
            subtitle: "Seeds, roots & sunflowers",
            iconEmoji: "🌻",
            gradientStartHex: "46D39A",
            gradientEndHex: "8BE7B9",
            accentHex: "22B57B"
        ),
        "Unit 7": UnitMetadata(
            unitCode: "Unit 7",
            englishTitle: "How do we keep safe?",
            chineseTitle: "安全出行",
            subtitle: "Green light & crossing the road",
            iconEmoji: "🚦",
            gradientStartHex: "56B4FF",
            gradientEndHex: "8ED1FF",
            accentHex: "2C8DF0"
        ),
        "Unit 8": UnitMetadata(
            unitCode: "Unit 8",
            englishTitle: "What do our grandparents do?",
            chineseTitle: "暖心陪伴",
            subtitle: "Walks, gardening & tai chi",
            iconEmoji: "🏡",
            gradientStartHex: "FF9478",
            gradientEndHex: "FFC0AD",
            accentHex: "F26B4B"
        )
    ]

    static let appendixTable: [String: UnitMetadata] = [
        "proper_nouns": UnitMetadata(
            unitCode: "附录 · 专有名词",
            englishTitle: "Proper Nouns",
            chineseTitle: "专有名词",
            subtitle: "Places & festival",
            iconEmoji: "🗺️",
            gradientStartHex: "5EC8F2",
            gradientEndHex: "9CE1FB",
            accentHex: "29A5D8"
        ),
        "months": UnitMetadata(
            unitCode: "附录 · 月份",
            englishTitle: "Twelve Months",
            chineseTitle: "十二个月份",
            subtitle: "January to December",
            iconEmoji: "📅",
            gradientStartHex: "B388FF",
            gradientEndHex: "D4BCFF",
            accentHex: "8A5CF6"
        ),
        "cardinal_numbers": UnitMetadata(
            unitCode: "附录 · 基数词",
            englishTitle: "Cardinal Numbers",
            chineseTitle: "基数词",
            subtitle: "One to one hundred",
            iconEmoji: "1️⃣",
            gradientStartHex: "4DD29F",
            gradientEndHex: "90E5C3",
            accentHex: "22B07D"
        ),
        "ordinal_numbers": UnitMetadata(
            unitCode: "附录 · 序数词",
            englishTitle: "Ordinal Numbers",
            chineseTitle: "序数词",
            subtitle: "First to thirty-first",
            iconEmoji: "🏅",
            gradientStartHex: "FFB44D",
            gradientEndHex: "FFD48A",
            accentHex: "EB911A"
        )
    ]
}
