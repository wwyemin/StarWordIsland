import SwiftUI

enum UnitWordFilter: String, CaseIterable {
    case all = "全部"
    case core = "核心词"
    case star = "课标★"
    case mistake = "错题"
}

enum ActiveUnitGame: Identifiable {
    case flashcards
    case bubble
    case spelling
    case matching
    case boss

    var id: Int {
        switch self {
        case .flashcards: return 1
        case .bubble: return 2
        case .spelling: return 3
        case .matching: return 4
        case .boss: return 5
        }
    }
}

struct UnitHubView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let section: UnitSection

    @State private var activeGame: ActiveUnitGame?
    @State private var filter: UnitWordFilter = .all

    private var filteredWords: [WordItem] {
        switch filter {
        case .all:
            return section.words
        case .core:
            return section.words.filter(\.isCore)
        case .star:
            return section.words.filter(\.isStar)
        case .mistake:
            return section.words.filter { store.progress(for: $0.id).inMistakeBook }
        }
    }

    private var masteredCount: Int {
        store.masteredCount(in: section)
    }

    private var bestStars: Int {
        store.profile.unitBestStars[section.id] ?? 0
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    topHeroCard
                    gameModesSection
                    bossChallengeButton
                    wordListSection
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    store.playTap()
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .bold))
                        Text("返回")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(AppTheme.softText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.white.opacity(0.9)))
                }
            }
            ToolbarItem(placement: .principal) {
                Text(section.unitCode)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
            }
        }
        .fullScreenCover(item: $activeGame) { game in
            switch game {
            case .flashcards:
                FlashcardView(section: section)
                    .environmentObject(store)
            case .bubble:
                BubblePopGameView(section: section)
                    .environmentObject(store)
            case .spelling:
                SpellingGameView(section: section)
                    .environmentObject(store)
            case .matching:
                MatchingGameView(section: section)
                    .environmentObject(store)
            case .boss:
                StarChallengeView(
                    title: "\(section.unitCode) 闯关赛",
                    subtitle: section.chineseTitle,
                    words: section.words,
                    unitId: section.id,
                    questionCount: min(8, max(5, section.words.count)),
                    isDailyQuest: false,
                    isMistakeRescue: false
                )
                .environmentObject(store)
            }
        }
    }

    private var topHeroCard: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 72, height: 72)
                Text(section.iconEmoji)
                    .font(.system(size: 40))
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(section.chineseTitle)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text(section.englishTitle)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))

                HStack(spacing: 10) {
                    Text("已掌握 \(masteredCount)/\(section.words.count)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.white.opacity(0.24)))

                    HStack(spacing: 3) {
                        ForEach(1...3, id: \.self) { star in
                            Image(systemName: star <= bestStars ? "star.fill" : "star")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(star <= bestStars ? Color(hex: "FFF078") : Color.white.opacity(0.45))
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: section.gradientStartHex), Color(hex: section.gradientEndHex)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Color(hex: section.accentHex).opacity(0.25), radius: 12, x: 0, y: 6)
    }

    private var gameModesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🎮 趣味学习游乐场")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                modeCard(emoji: "🃏", title: "魔法点读卡", subtitle: "看图听音·翻卡记词", top: Color(hex: "FF7B9C"), bottom: Color(hex: "E35275")) {
                    activeGame = .flashcards
                }
                modeCard(emoji: "🫧", title: "听音捉泡泡", subtitle: "听英文点中泡泡", top: Color(hex: "54B2FF"), bottom: Color(hex: "2B8BE0")) {
                    activeGame = .bubble
                }
                modeCard(emoji: "🔤", title: "魔法拼词屋", subtitle: "字母拼拼·短语排序", top: Color(hex: "9D86FF"), bottom: Color(hex: "775CE6")) {
                    activeGame = .spelling
                }
                modeCard(emoji: "🧩", title: "闪电连连看", subtitle: "中英配对大考验", top: Color(hex: "3BD192"), bottom: Color(hex: "1EA86E")) {
                    activeGame = .matching
                }
            }
        }
    }

    private func modeCard(emoji: String, title: String, subtitle: String, top: Color, bottom: Color, action: @escaping () -> Void) -> some View {
        Button {
            store.playTap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(emoji)
                    .font(.system(size: 32))
                Text(title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
        .buttonStyle(Bouncy3DButtonStyle(topColor: top, bottomColor: bottom, cornerRadius: 20))
    }

    private var bossChallengeButton: some View {
        Button {
            store.playTap()
            activeGame = .boss
        } label: {
            HStack(spacing: 12) {
                Text("👑")
                    .font(.system(size: 30))
                VStack(alignment: .leading, spacing: 2) {
                    Text("单元闯关赛 · 赢取3颗金星")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("综合听音、释义与拼写，点亮本单元奖杯！")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.92))
                }
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
        }
        .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.sunnyGold, bottomColor: AppTheme.sunnyDark, cornerRadius: 22))
    }

    private var wordListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("📖 本单元词表 (\(section.words.count))")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Spacer()
            }

            if !section.isAppendix {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(UnitWordFilter.allCases, id: \.self) { item in
                            Button {
                                store.playTap()
                                filter = item
                            } label: {
                                Text(item.rawValue)
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundColor(filter == item ? .white : AppTheme.mutedText)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(filter == item ? Color(hex: section.accentHex) : Color.white)
                                    )
                                    .overlay(
                                        Capsule().stroke(AppTheme.softBorder, lineWidth: filter == item ? 0 : 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if filteredWords.isEmpty {
                Text("这里暂时还没有单词哦~")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .softCard()
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(filteredWords) { item in
                        WordRowCard(word: item, mastery: store.progress(for: item.id).masteryLevel, inMistake: store.progress(for: item.id).inMistakeBook) {
                            store.speakWord(item.word)
                        }
                    }
                }
            }
        }
    }
}

struct WordRowCard: View {
    let word: WordItem
    let mastery: Int
    let inMistake: Bool
    let onSpeak: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(word.emoji)
                .font(.system(size: 28))
                .frame(width: 44, height: 44)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(hex: "FFF5F9")))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(word.word)
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                    if word.isCore {
                        WordTagPill(text: "核心", bgColor: Color(hex: "FFEAF1"), fgColor: AppTheme.berryDark)
                    } else if word.isStar {
                        WordTagPill(text: "课标★", bgColor: Color(hex: "FFF4D9"), fgColor: Color(hex: "D98300"))
                    }
                    if inMistake {
                        WordTagPill(text: "需巩固", bgColor: Color(hex: "FFE8E6"), fgColor: Color(hex: "D93B3B"))
                    }
                }

                HStack(spacing: 6) {
                    if !word.phonetic.isEmpty {
                        Text(word.phonetic)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.mutedText)
                    }
                    Text(word.meaning)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.softText.opacity(0.85))
                        .lineLimit(1)
                }
            }

            Spacer()

            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { idx in
                    Circle()
                        .fill(idx < mastery ? AppTheme.mintGreen : Color(hex: "E9E2EE"))
                        .frame(width: 7, height: 7)
                }
            }

            Button(action: onSpeak) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.skyDark)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color(hex: "E8F4FF")))
            }
            .buttonStyle(.plain)
        }
        .softCard(cornerRadius: 18, padding: 12)
    }
}
