import SwiftUI

struct LetterTile: Identifiable, Equatable {
    let id = UUID()
    let text: String
    var isUsed: Bool = false
}

struct SpellingSlot: Identifiable {
    let id: Int
    let expected: String
    let isFixedSeparator: Bool
    var placedTile: LetterTile?
}

struct SpellingGameView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let section: UnitSection

    @State private var questions: [WordItem] = []
    @State private var roundIndex: Int = 0
    @State private var slots: [SpellingSlot] = []
    @State private var tiles: [LetterTile] = []
    @State private var isPhraseMode: Bool = false
    @State private var feedbackState: Int = 0 // 0=idle, 1=correct, 2=wrong
    @State private var score: Int = 0
    @State private var combo: Int = 0
    @State private var hadMistakeOnCurrent: Bool = false
    @State private var showResult: Bool = false

    private var currentWord: WordItem? {
        guard roundIndex < questions.count else { return nil }
        return questions[roundIndex]
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 16) {
                topBar
                progressBar
                clueCard
                answerSlotsArea
                if feedbackState == 1, let target = currentWord {
                    celebrateBanner(for: target)
                }
                Spacer(minLength: 4)
                tilesBankArea
                actionButtonsRow
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            if showResult {
                let total = max(1, questions.count)
                let stars = score >= total - 1 ? 3 : (score >= total / 2 ? 2 : 1)
                let coins = score * 4 + stars * 5
                GameResultOverlay(
                    title: "魔法拼词完成！",
                    score: score,
                    total: total,
                    starsEarned: stars,
                    coinsEarned: coins,
                    onReplay: { setupGame() },
                    onExit: { dismiss() }
                )
            }
        }
        .onAppear {
            setupGame()
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                store.playTap()
                store.speech.stop()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.softText)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white))
            }

            Spacer()

            Text("🔤 魔法拼词屋")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            Spacer()

            Text("\(min(roundIndex + 1, max(1, questions.count)))/\(max(1, questions.count))")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.lavenderDark)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white))
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.85)).frame(height: 10)
                Capsule()
                    .fill(AppTheme.lavender)
                    .frame(
                        width: geo.size.width * CGFloat(roundIndex + 1) / CGFloat(max(1, questions.count)),
                        height: 10
                    )
                    .animation(.spring(response: 0.35), value: roundIndex)
            }
        }
        .frame(height: 10)
    }

    private var clueCard: some View {
        VStack(spacing: 10) {
            if let target = currentWord {
                HStack(spacing: 12) {
                    Text(target.emoji)
                        .font(.system(size: 46))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(isPhraseMode ? "点击词块，按顺序拼出短语/句子" : "点击字母，拼出正确的英文单词")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.mutedText)
                        Text(target.meaning)
                            .font(.system(size: 23, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.softText)
                    }
                    Spacer()
                    Button {
                        store.speakWord(target.word)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(AppTheme.skyBlue))
                    }
                }
            }
        }
        .softCard(cornerRadius: 24, padding: 16)
    }

    private var answerSlotsArea: some View {
        let columns: [GridItem] = isPhraseMode
            ? [GridItem(.adaptive(minimum: 84), spacing: 8)]
            : [GridItem(.adaptive(minimum: slots.count > 9 ? 34 : 42), spacing: 6)]

        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(slots) { slot in
                if slot.isFixedSeparator {
                    Text(slot.expected)
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)
                        .frame(height: 46)
                } else {
                    Button {
                        removeTile(fromSlotId: slot.id)
                    } label: {
                        let filled = slot.placedTile?.text ?? ""
                        let borderColor: Color = {
                            if feedbackState == 1 { return AppTheme.mintGreen }
                            if feedbackState == 2 { return Color(hex: "FF5E5E") }
                            return filled.isEmpty ? Color(hex: "DED3EA") : AppTheme.lavender
                        }()

                        Text(filled.isEmpty ? " " : filled)
                            .font(.system(size: isPhraseMode ? 16 : 22, weight: .heavy, design: .rounded))
                            .foregroundColor(feedbackState == 1 ? AppTheme.mintDark : AppTheme.softText)
                            .padding(.horizontal, isPhraseMode ? 12 : 4)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(filled.isEmpty ? Color.white.opacity(0.7) : Color.white)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(borderColor, lineWidth: 2.2)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(slot.placedTile == nil || feedbackState == 1)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.55))
        )
    }

    private func celebrateBanner(for target: WordItem) -> some View {
        HStack(spacing: 10) {
            Text("🎉")
                .font(.system(size: 24))
            VStack(alignment: .leading, spacing: 2) {
                Text("拼对啦！\(target.word)")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.mintDark)
                Text(target.exampleEn)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(hex: "E9FBF2")))
        .transition(.scale.combined(with: .opacity))
    }

    private var tilesBankArea: some View {
        let columns: [GridItem] = isPhraseMode
            ? [GridItem(.adaptive(minimum: 90), spacing: 10)]
            : [GridItem(.adaptive(minimum: 48), spacing: 10)]

        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(tiles) { tile in
                Button {
                    placeTile(tile)
                } label: {
                    Text(tile.text)
                        .font(.system(size: isPhraseMode ? 16 : 21, weight: .heavy, design: .rounded))
                        .foregroundColor(tile.isUsed ? .clear : .white)
                        .padding(.horizontal, isPhraseMode ? 12 : 4)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(
                    Bouncy3DButtonStyle(
                        topColor: tile.isUsed ? Color(hex: "EDE7F2") : AppTheme.lavender,
                        bottomColor: tile.isUsed ? Color(hex: "DDD5E6") : AppTheme.lavenderDark,
                        cornerRadius: 14
                    )
                )
                .disabled(tile.isUsed || feedbackState == 1)
            }
        }
    }

    private var actionButtonsRow: some View {
        HStack(spacing: 12) {
            Button {
                store.playTap()
                useHint()
            } label: {
                Label("魔法提示", systemImage: "wand.and.stars")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.sunnyDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: "FFF5D9")))
            }
            .disabled(feedbackState == 1)

            Button {
                store.playTap()
                clearSlots()
            } label: {
                Label("清空重拼", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
            }
            .disabled(feedbackState == 1)
        }
    }

    // MARK: - Logic

    private func setupGame() {
        let count = min(8, max(5, section.words.count))
        var pool = section.words.shuffled()
        while pool.count < count, !section.words.isEmpty {
            pool.append(contentsOf: section.words.shuffled())
        }
        questions = Array(pool.prefix(count))
        roundIndex = 0
        score = 0
        combo = 0
        showResult = false
        prepareRound()
    }

    private func prepareRound() {
        guard let target = currentWord else { return }
        feedbackState = 0
        hadMistakeOnCurrent = false

        if target.isPhraseOrSentence {
            isPhraseMode = true
            let tokens = target.word.split(separator: " ").map(String.init)
            slots = tokens.enumerated().map { idx, token in
                SpellingSlot(id: idx, expected: token, isFixedSeparator: false, placedTile: nil)
            }
            var shuffled = tokens.map { LetterTile(text: $0) }.shuffled()
            if tokens.count > 1 && shuffled.map(\.text) == tokens {
                shuffled.swapAt(0, tokens.count - 1)
            }
            tiles = shuffled
        } else {
            isPhraseMode = false
            let chars = Array(target.word)
            slots = chars.enumerated().map { idx, ch in
                let s = String(ch)
                let fixed = (s == "-")
                return SpellingSlot(id: idx, expected: s, isFixedSeparator: fixed, placedTile: nil)
            }
            var bank = chars.filter { $0 != "-" }.map { LetterTile(text: String($0)) }
            let extraPool = Array("aeiourstlmn")
            var added = 0
            while added < 2 {
                if let candidate = extraPool.randomElement() {
                    let s = String(candidate)
                    if !bank.contains(where: { $0.text.lowercased() == s }) {
                        bank.append(LetterTile(text: s))
                        added += 1
                    } else if bank.count < 14 {
                        bank.append(LetterTile(text: s))
                        added += 1
                    }
                }
            }
            tiles = bank.shuffled()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            store.speakWord(target.word)
        }
    }

    private func placeTile(_ tile: LetterTile) {
        guard let slotIdx = slots.firstIndex(where: { !$0.isFixedSeparator && $0.placedTile == nil }),
              let tileIdx = tiles.firstIndex(where: { $0.id == tile.id }) else { return }
        store.playTap()
        tiles[tileIdx].isUsed = true
        slots[slotIdx].placedTile = tiles[tileIdx]
        feedbackState = 0
        checkCompletionIfFull()
    }

    private func removeTile(fromSlotId slotId: Int) {
        guard let slotIdx = slots.firstIndex(where: { $0.id == slotId }),
              let placed = slots[slotIdx].placedTile else { return }
        store.playTap()
        slots[slotIdx].placedTile = nil
        if let tileIdx = tiles.firstIndex(where: { $0.id == placed.id }) {
            tiles[tileIdx].isUsed = false
        }
        feedbackState = 0
    }

    private func clearSlots() {
        for idx in slots.indices where !slots[idx].isFixedSeparator {
            slots[idx].placedTile = nil
        }
        for idx in tiles.indices {
            tiles[idx].isUsed = false
        }
        feedbackState = 0
    }

    private func useHint() {
        guard let targetIdx = slots.firstIndex(where: { slot in
            guard !slot.isFixedSeparator else { return false }
            return slot.placedTile?.text != slot.expected
        }) else { return }

        // Return wrong tile in that slot if occupied
        if let wrongPlaced = slots[targetIdx].placedTile,
           let oldTileIdx = tiles.firstIndex(where: { $0.id == wrongPlaced.id }) {
            tiles[oldTileIdx].isUsed = false
            slots[targetIdx].placedTile = nil
        }

        let needed = slots[targetIdx].expected
        if let freeTileIdx = tiles.firstIndex(where: { !$0.isUsed && $0.text == needed }) {
            tiles[freeTileIdx].isUsed = true
            slots[targetIdx].placedTile = tiles[freeTileIdx]
            checkCompletionIfFull()
        } else if let usedTileIdx = tiles.firstIndex(where: { $0.text == needed }) {
            // Pull from another slot where it was placed mistakenly
            for sIdx in slots.indices where slots[sIdx].placedTile?.id == tiles[usedTileIdx].id {
                slots[sIdx].placedTile = nil
            }
            tiles[usedTileIdx].isUsed = true
            slots[targetIdx].placedTile = tiles[usedTileIdx]
            checkCompletionIfFull()
        }
    }

    private func checkCompletionIfFull() {
        guard let target = currentWord else { return }
        let allFilled = slots.allSatisfy { $0.isFixedSeparator || $0.placedTile != nil }
        guard allFilled else { return }

        let allCorrect = slots.allSatisfy { slot in
            slot.isFixedSeparator || slot.placedTile?.text == slot.expected
        }

        if allCorrect {
            feedbackState = 1
            if !hadMistakeOnCurrent {
                score += 1
                combo += 1
            } else {
                combo = 0
            }
            store.playCorrect(combo: max(1, combo))
            store.recordAnswer(wordId: target.id, isCorrect: !hadMistakeOnCurrent, combo: combo)
            store.speakWord(target.word)

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                if roundIndex + 1 < questions.count {
                    roundIndex += 1
                    prepareRound()
                } else {
                    let total = max(1, questions.count)
                    let stars = score >= total - 1 ? 3 : (score >= total / 2 ? 2 : 1)
                    let coins = score * 4 + stars * 5
                    store.completeGame(unitId: section.id, kind: .spelling, starsEarned: stars, coinsEarned: coins)
                    showResult = true
                }
            }
        } else {
            feedbackState = 2
            hadMistakeOnCurrent = true
            combo = 0
            store.playWrong()
        }
    }
}
