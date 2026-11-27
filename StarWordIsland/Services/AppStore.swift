import Foundation
import SwiftUI

enum GameKind {
    case bubble
    case spelling
    case matching
    case challenge
}

@MainActor
final class AppStore: ObservableObject {
    let repository = VocabularyRepository()
    let speech = SpeechManager()
    let sound = SoundEffectManager()

    @Published var profile: UserProfile {
        didSet { saveProfile() }
    }

    private let storageKey = "star_word_island_profile_v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = UserProfile()
        }
        refreshDailyStreak()
    }

    // MARK: - Persistence & Streak

    private func saveProfile() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    var todayKey: String {
        Self.dayKey(for: Date())
    }

    var isDailyQuestDoneToday: Bool {
        profile.dailyQuestCompletedDayKey == todayKey
    }

    private static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    func refreshDailyStreak() {
        let today = todayKey
        if profile.lastActiveDayKey.isEmpty {
            profile.lastActiveDayKey = today
            profile.streakDays = 1
            return
        }
        if profile.lastActiveDayKey == today {
            return
        }
        let yesterday = Self.dayKey(for: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())
        if profile.lastActiveDayKey == yesterday {
            profile.streakDays += 1
        } else {
            profile.streakDays = 1
        }
        profile.lastActiveDayKey = today
    }

    // MARK: - Speech & Sound Shortcuts

    func speakWord(_ text: String, slow: Bool = false) {
        speech.speak(text, accent: profile.accentCode, slow: slow, baseRate: profile.speechRate)
    }

    func playTap() {
        sound.playTap(soundEnabled: profile.soundEnabled, hapticsEnabled: profile.hapticsEnabled)
    }

    func playCorrect(combo: Int) {
        sound.playCorrect(combo: combo, soundEnabled: profile.soundEnabled, hapticsEnabled: profile.hapticsEnabled)
    }

    func playWrong() {
        sound.playWrong(soundEnabled: profile.soundEnabled, hapticsEnabled: profile.hapticsEnabled)
    }

    func playVictory() {
        sound.playVictory(soundEnabled: profile.soundEnabled, hapticsEnabled: profile.hapticsEnabled)
    }

    func playPetHappy() {
        sound.playPetHappy(soundEnabled: profile.soundEnabled, hapticsEnabled: profile.hapticsEnabled)
    }

    // MARK: - Learning Progress

    func progress(for wordId: String) -> WordProgress {
        profile.wordProgress[wordId] ?? WordProgress()
    }

    func recordAnswer(wordId: String, isCorrect: Bool, combo: Int = 1) {
        var wp = profile.wordProgress[wordId] ?? WordProgress()
        wp.lastPracticed = Date()
        if isCorrect {
            wp.correctCount += 1
            wp.masteryLevel = min(3, wp.masteryLevel + 1)
            if wp.inMistakeBook && wp.correctCount >= wp.wrongCount + 1 {
                wp.inMistakeBook = false
            }
            if combo > profile.maxCombo {
                profile.maxCombo = combo
            }
        } else {
            wp.wrongCount += 1
            wp.masteryLevel = max(0, wp.masteryLevel - 1)
            wp.inMistakeBook = true
        }
        profile.wordProgress[wordId] = wp
    }

    func markWordMastered(wordId: String) {
        var wp = profile.wordProgress[wordId] ?? WordProgress()
        wp.masteryLevel = 3
        wp.correctCount += 1
        wp.inMistakeBook = false
        wp.lastPracticed = Date()
        profile.wordProgress[wordId] = wp
    }

    func addWordToMistakeBook(wordId: String) {
        var wp = profile.wordProgress[wordId] ?? WordProgress()
        wp.inMistakeBook = true
        wp.masteryLevel = min(wp.masteryLevel, 1)
        wp.lastPracticed = Date()
        profile.wordProgress[wordId] = wp
    }

    func earnStars(_ amount: Int) {
        guard amount > 0 else { return }
        profile.stars += amount
        profile.totalStarsEarned += amount
    }

    func completeGame(unitId: String?, kind: GameKind, starsEarned: Int, coinsEarned: Int) {
        earnStars(coinsEarned)
        switch kind {
        case .bubble:
            profile.bubbleWins += 1
        case .spelling:
            profile.spellingWins += 1
        case .matching:
            profile.matchingWins += 1
        case .challenge:
            if let unitId {
                let prev = profile.unitBestStars[unitId] ?? 0
                if starsEarned > prev {
                    profile.unitBestStars[unitId] = starsEarned
                }
            }
        }
    }

    func completeDailyQuest(coinsEarned: Int) {
        if !isDailyQuestDoneToday {
            profile.dailyQuestCompletedDayKey = todayKey
        }
        earnStars(coinsEarned)
    }

    // MARK: - Queries

    func masteredCount(in section: UnitSection) -> Int {
        section.words.filter { progress(for: $0.id).masteryLevel >= 2 }.count
    }

    var totalMasteredUnitWords: Int {
        repository.unitWords.filter { progress(for: $0.id).masteryLevel >= 2 }.count
    }

    var totalMasteredAllWords: Int {
        repository.allWords.filter { progress(for: $0.id).masteryLevel >= 2 }.count
    }

    func mistakeWords() -> [WordItem] {
        repository.allWords.filter { progress(for: $0.id).inMistakeBook }
    }

    func wordsForDailyQuest() -> [WordItem] {
        let pool = repository.unitWords
        let mistakes = pool.filter { progress(for: $0.id).inMistakeBook }.shuffled()
        let unlearned = pool.filter { progress(for: $0.id).masteryLevel < 2 && !progress(for: $0.id).inMistakeBook }.shuffled()
        let review = pool.filter { progress(for: $0.id).masteryLevel >= 2 }.shuffled()
        let combined = mistakes + unlearned + review
        var seen = Set<String>()
        var result: [WordItem] = []
        for w in combined where !seen.contains(w.id) {
            seen.insert(w.id)
            result.append(w)
            if result.count == 5 { break }
        }
        return result
    }

    // MARK: - Pet Actions

    @discardableResult
    func feedPet(snack: PetSnack) -> (success: Bool, leveledUp: Bool) {
        guard profile.stars >= snack.cost else { return (false, false) }
        let oldLevel = profile.pet.level
        profile.stars -= snack.cost
        profile.pet.xp += snack.xpGain
        profile.pet.mood = min(100, profile.pet.mood + snack.moodGain)
        profile.pet.feedCount += 1
        playPetHappy()
        return (true, profile.pet.level > oldLevel)
    }

    @discardableResult
    func buyOrSelectPet(_ pet: PetType) -> Bool {
        if profile.pet.unlockedPets.contains(pet) {
            profile.pet.activePet = pet
            playTap()
            return true
        }
        guard profile.stars >= pet.unlockCost else { return false }
        profile.stars -= pet.unlockCost
        profile.pet.unlockedPets.insert(pet)
        profile.pet.activePet = pet
        playVictory()
        return true
    }

    @discardableResult
    func buyOrSelectAccessory(_ accessory: PetAccessory) -> Bool {
        if profile.pet.unlockedAccessories.contains(accessory) {
            profile.pet.activeAccessory = accessory
            playTap()
            return true
        }
        guard profile.stars >= accessory.unlockCost else { return false }
        profile.stars -= accessory.unlockCost
        profile.pet.unlockedAccessories.insert(accessory)
        profile.pet.activeAccessory = accessory
        playPetHappy()
        return true
    }

    // MARK: - Achievements

    func achievements() -> [Achievement] {
        let masteredUnits = totalMasteredUnitWords
        let clearedUnits = repository.units.filter { (profile.unitBestStars[$0.id] ?? 0) >= 1 }.count
        let threeStarUnits = repository.units.filter { (profile.unitBestStars[$0.id] ?? 0) >= 3 }.count
        return [
            Achievement(id: "first_word", title: "初露锋芒", subtitle: "掌握第 1 个单词", emoji: "🌱", colorHex: "34C789", isUnlocked: totalMasteredAllWords >= 1),
            Achievement(id: "twenty_words", title: "单词小能手", subtitle: "掌握 20 个单元单词", emoji: "📘", colorHex: "4DA6FF", isUnlocked: masteredUnits >= 20),
            Achievement(id: "sixty_words", title: "词汇小百科", subtitle: "掌握 60 个单元单词", emoji: "📚", colorHex: "8B7BFF", isUnlocked: masteredUnits >= 60),
            Achievement(id: "all_unit_words", title: "四年级学霸", subtitle: "掌握全部 128 个单元词", emoji: "👑", colorHex: "FFB830", isUnlocked: masteredUnits >= repository.unitWords.count && !repository.unitWords.isEmpty),
            Achievement(id: "combo_5", title: "五连击魔法", subtitle: "达成 5 次连续答对", emoji: "🔥", colorHex: "FF6B8B", isUnlocked: profile.maxCombo >= 5),
            Achievement(id: "combo_12", title: "无敌连击星", subtitle: "达成 12 次连续答对", emoji: "⚡", colorHex: "FF8533", isUnlocked: profile.maxCombo >= 12),
            Achievement(id: "bubble_master", title: "泡泡小精灵", subtitle: "完成 3 次听音捉泡泡", emoji: "🫧", colorHex: "38BDF8", isUnlocked: profile.bubbleWins >= 3),
            Achievement(id: "spelling_pro", title: "拼写魔法师", subtitle: "完成 3 次魔法拼词屋", emoji: "🔤", colorHex: "A855F7", isUnlocked: profile.spellingWins >= 3),
            Achievement(id: "matching_ace", title: "闪电小侦探", subtitle: "完成 3 次闪电连连看", emoji: "🧩", colorHex: "10B981", isUnlocked: profile.matchingWins >= 3),
            Achievement(id: "unit_clear_4", title: "半程探险家", subtitle: "通关 4 个单元闯关赛", emoji: "🗺️", colorHex: "F59E0B", isUnlocked: clearedUnits >= 4),
            Achievement(id: "three_star_8", title: "满星大满贯", subtitle: "8 个单元全部拿满 3 星", emoji: "🌟", colorHex: "EC4899", isUnlocked: threeStarUnits >= 8),
            Achievement(id: "pet_lover", title: "暖心饲养员", subtitle: "给宠物喂食 5 次零食", emoji: "🍓", colorHex: "FB7185", isUnlocked: profile.pet.feedCount >= 5)
        ]
    }

    func resetAllProgress() {
        profile = UserProfile()
        refreshDailyStreak()
    }
}
