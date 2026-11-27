import Foundation

struct WordProgress: Codable, Hashable {
    var masteryLevel: Int = 0 // 0: new, 1: learning, 2: familiar, 3: mastered
    var correctCount: Int = 0
    var wrongCount: Int = 0
    var inMistakeBook: Bool = false
    var lastPracticed: Date?
}

enum PetType: String, Codable, CaseIterable, Identifiable {
    case mochiBunny
    case puddingCat
    case ollieOwl
    case starryUnicorn

    var id: String { rawValue }

    var name: String {
        switch self {
        case .mochiBunny: return "糯米兔"
        case .puddingCat: return "布丁猫"
        case .ollieOwl: return "奥利猫头鹰"
        case .starryUnicorn: return "星光独角兽"
        }
    }

    var emoji: String {
        switch self {
        case .mochiBunny: return "🐰"
        case .puddingCat: return "🐱"
        case .ollieOwl: return "🦉"
        case .starryUnicorn: return "🦄"
        }
    }

    var unlockCost: Int {
        switch self {
        case .mochiBunny: return 0
        case .puddingCat: return 60
        case .ollieOwl: return 120
        case .starryUnicorn: return 200
        }
    }

    var tagline: String {
        switch self {
        case .mochiBunny: return "软萌元气小兔，最爱陪你读单词！"
        case .puddingCat: return "爱吃草莓蛋糕的聪明小橘猫~"
        case .ollieOwl: return "住在树洞里的英语小博士！"
        case .starryUnicorn: return "带着彩虹魔法的梦幻独角兽！"
        }
    }

    var lines: [String] {
        switch self {
        case .mochiBunny:
            return [
                "You are amazing! 今天也要加油哦！",
                "多听两遍发音，单词记得更牢~",
                "一起去星语岛冒险吧！✨",
                "Good job! 你越来越棒啦！"
            ]
        case .puddingCat:
            return [
                "喵~ 学完这组单词，请我吃小饼干吧！",
                "Every day is a sunny day with you!",
                "拼词小达人就是你呀！🌟",
                "喵呜！连击的感觉太棒啦！"
            ]
        case .ollieOwl:
            return [
                "Hoo-hoo! 我在 tree hole 里等你背单词呢！",
                "Keep going! 坚持每天学5分钟就超厉害！",
                "注意区分核心词和课标词哦~",
                "你的发音越来越标准啦！👏"
            ]
        case .starryUnicorn:
            return [
                "Sparkle! 魔法星光送给爱学习的你！",
                "You shine brighter than the stars! 🦄",
                "挑战单元闯关赛，收集3颗大星星吧！",
                "Believe in yourself! 你是最棒的！"
            ]
        }
    }
}

enum PetAccessory: String, Codable, CaseIterable, Identifiable {
    case none
    case ribbon
    case crown
    case sunflower
    case sunglasses
    case gradCap

    var id: String { rawValue }

    var name: String {
        switch self {
        case .none: return "原味萌态"
        case .ribbon: return "粉色蝴蝶结"
        case .crown: return "闪耀小皇冠"
        case .sunflower: return "向日葵花饰"
        case .sunglasses: return "酷酷墨镜"
        case .gradCap: return "学霸博士帽"
        }
    }

    var emoji: String {
        switch self {
        case .none: return "✨"
        case .ribbon: return "🎀"
        case .crown: return "👑"
        case .sunflower: return "🌻"
        case .sunglasses: return "🕶️"
        case .gradCap: return "🎓"
        }
    }

    var unlockCost: Int {
        switch self {
        case .none: return 0
        case .ribbon: return 25
        case .sunflower: return 40
        case .sunglasses: return 55
        case .crown: return 80
        case .gradCap: return 100
        }
    }
}

struct PetSnack: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let cost: Int
    let xpGain: Int
    let moodGain: Int
    let reaction: String

    static let allSnacks: [PetSnack] = [
        PetSnack(id: "cookie", name: "蜂蜜小饼干", emoji: "🍯", cost: 10, xpGain: 15, moodGain: 12, reaction: "好香甜呀！Make honey~ 🐝"),
        PetSnack(id: "juice", name: "魔法鲜果汁", emoji: "🧃", cost: 15, xpGain: 22, moodGain: 18, reaction: "咕嘟咕嘟，能量满满！⚡"),
        PetSnack(id: "cake", name: "草莓奶油蛋糕", emoji: "🍰", cost: 25, xpGain: 40, moodGain: 25, reaction: "哇！最喜欢吃蛋糕啦！💖"),
        PetSnack(id: "chocolate", name: "星星巧克力", emoji: "🍫", cost: 35, xpGain: 60, moodGain: 35, reaction: "太幸福了！学习更有动力啦！🌟")
    ]
}

struct PetState: Codable {
    var activePet: PetType = .mochiBunny
    var unlockedPets: Set<PetType> = [.mochiBunny]
    var activeAccessory: PetAccessory = .none
    var unlockedAccessories: Set<PetAccessory> = [.none]
    var xp: Int = 0
    var mood: Int = 88
    var feedCount: Int = 0

    var level: Int {
        switch xp {
        case 0..<50: return 1
        case 50..<150: return 2
        case 150..<320: return 3
        case 320..<600: return 4
        default: return 5
        }
    }

    var stageTitle: String {
        switch level {
        case 1: return "元气宝宝"
        case 2: return "小小探险家"
        case 3: return "魔法学徒"
        case 4: return "英语小达人"
        default: return "星语小公主"
        }
    }

    var nextLevelXP: Int {
        switch level {
        case 1: return 50
        case 2: return 150
        case 3: return 320
        case 4: return 600
        default: return 600
        }
    }

    var currentLevelBaseXP: Int {
        switch level {
        case 1: return 0
        case 2: return 50
        case 3: return 150
        case 4: return 320
        default: return 320
        }
    }

    var levelProgress: Double {
        if level >= 5 { return 1.0 }
        let span = max(1, nextLevelXP - currentLevelBaseXP)
        return min(1.0, max(0.0, Double(xp - currentLevelBaseXP) / Double(span)))
    }
}

struct UserProfile: Codable {
    var nickname: String = "小星宝"
    var avatarEmoji: String = "👧🏻"
    var stars: Int = 30
    var totalStarsEarned: Int = 30
    var streakDays: Int = 1
    var lastActiveDayKey: String = ""
    var dailyQuestCompletedDayKey: String = ""
    var maxCombo: Int = 0
    var spellingWins: Int = 0
    var matchingWins: Int = 0
    var bubbleWins: Int = 0
    var unitBestStars: [String: Int] = [:]
    var wordProgress: [String: WordProgress] = [:]
    var pet: PetState = PetState()
    var accentCode: String = "en-GB"
    var speechRate: Double = 0.45
    var soundEnabled: Bool = true
    var hapticsEnabled: Bool = true
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let emoji: String
    let colorHex: String
    let isUnlocked: Bool
}
