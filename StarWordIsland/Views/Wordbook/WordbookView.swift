import SwiftUI

enum WordbookFilter: String, CaseIterable {
    case all = "全部"
    case mistakes = "错题本"
    case mastered = "已掌握"
    case core = "核心词"
    case star = "课标★"
}

struct WordbookView: View {
    @EnvironmentObject private var store: AppStore

    @State private var searchText: String = ""
    @State private var filter: WordbookFilter = .all
    @State private var selectedWord: WordItem?
    @State private var showMistakeRescue: Bool = false

    private var mistakeList: [WordItem] {
        store.mistakeWords()
    }

    private var filteredWords: [WordItem] {
        let base: [WordItem]
        switch filter {
        case .all:
            base = store.repository.allWords
        case .mistakes:
            base = mistakeList
        case .mastered:
            base = store.repository.allWords.filter { store.progress(for: $0.id).masteryLevel >= 2 }
        case .core:
            base = store.repository.allWords.filter(\.isCore)
        case .star:
            base = store.repository.allWords.filter(\.isStar)
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return base }
        return base.filter {
            $0.word.lowercased().contains(query) || $0.meaning.lowercased().contains(query)
        }
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 14) {
                headerRow
                searchField
                filterBar

                if !mistakeList.isEmpty {
                    rescueButton
                }

                ScrollView(showsIndicators: false) {
                    if filteredWords.isEmpty {
                        emptyPlaceholder
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(filteredWords) { word in
                                Button {
                                    store.playTap()
                                    selectedWord = word
                                    store.speakWord(word.word)
                                } label: {
                                    WordRowCard(
                                        word: word,
                                        mastery: store.progress(for: word.id).masteryLevel,
                                        inMistake: store.progress(for: word.id).inMistakeBook
                                    ) {
                                        store.speakWord(word.word)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            Spacer(minLength: 96)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
        }
        .sheet(item: $selectedWord) { word in
            WordDetailSheet(word: word)
                .environmentObject(store)
                .presentationDetents([.medium])
        }
        .fullScreenCover(isPresented: $showMistakeRescue) {
            StarChallengeView(
                title: "错题大营救",
                subtitle: "消灭错题，拿回金星！",
                words: mistakeList,
                unitId: nil,
                questionCount: min(8, mistakeList.count),
                isDailyQuest: false,
                isMistakeRescue: true
            )
            .environmentObject(store)
        }
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("📖 魔法词库本")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text("全册共 \(store.repository.allWords.count) 词 · 已掌握 \(store.totalMasteredAllWords) 词")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }
            Spacer()
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.mutedText)
            TextField("搜索英文单词或中文意思...", text: $searchText)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.softText)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.mutedText)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.softBorder, lineWidth: 1))
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WordbookFilter.allCases, id: \.self) { item in
                    let isSelected = filter == item
                    let title: String = item == .mistakes ? "错题本 (\(mistakeList.count))" : item.rawValue
                    Button {
                        store.playTap()
                        filter = item
                    } label: {
                        Text(title)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(isSelected ? .white : AppTheme.mutedText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(isSelected ? AppTheme.skyBlue : Color.white))
                            .overlay(Capsule().stroke(AppTheme.softBorder, lineWidth: isSelected ? 0 : 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var rescueButton: some View {
        Button {
            store.playTap()
            showMistakeRescue = true
        } label: {
            HStack {
                Text("🚀 一键消灭错题 (\(mistakeList.count) 词)")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Text("开始复习 →")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.95))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.berryPink, bottomColor: AppTheme.berryDark, cornerRadius: 18))
    }

    private var emptyPlaceholder: some View {
        VStack(spacing: 10) {
            Text(filter == .mistakes ? "🎉" : "🔍")
                .font(.system(size: 46))
            Text(filter == .mistakes ? "太棒啦！错题本空空如也~" : "没有找到匹配的单词哦")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

struct WordDetailSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let word: WordItem

    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color(hex: "E2DAE8"))
                .frame(width: 42, height: 5)
                .padding(.top, 8)

            HStack(spacing: 14) {
                Text(word.emoji)
                    .font(.system(size: 48))
                VStack(alignment: .leading, spacing: 4) {
                    Text(word.word)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                    if !word.phonetic.isEmpty {
                        Text(word.phonetic)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppTheme.mutedText)
                    }
                    Text(word.meaning)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.berryPink)
                }
                Spacer()
            }

            HStack(spacing: 12) {
                Button {
                    store.speakWord(word.word, slow: false)
                } label: {
                    Label("标准读音", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(AppTheme.skyBlue))
                }

                Button {
                    store.speakWord(word.word, slow: true)
                } label: {
                    Label("🐢 慢速读音", systemImage: "tortoise.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(Color(hex: "F1ECFF")))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("📖 实用例句 · \(word.unitTitle)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                    Spacer()
                    Button {
                        store.speakWord(word.exampleEn)
                    } label: {
                        Label("读例句", systemImage: "play.circle.fill")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.skyDark)
                    }
                }
                Text(word.exampleEn)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text(word.exampleZh)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(hex: "F8F5FF")))

            Button {
                store.playCorrect(combo: 1)
                store.markWordMastered(wordId: word.id)
                dismiss()
            } label: {
                Text("标记为已掌握 ⭐")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.mintGreen, bottomColor: AppTheme.mintDark, cornerRadius: 16))

            Spacer()
        }
        .padding(.horizontal, 20)
    }
}
