import SwiftUI

enum ChallengeQuestionKind {
    case listenChooseChinese
    case chineseChooseEnglish
    case fillSentenceBlank
}

struct ChallengeQuestion: Identifiable {
    let id = UUID()
    let target: WordItem
    let kind: ChallengeQuestionKind
    let promptText: String
    let options: [WordItem]
}

struct StarChallengeView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let title: String
    let subtitle: String
    let words: [WordItem]
    let unitId: String?
    let questionCount: Int
    let isDailyQuest: Bool
    let isMistakeRescue: Bool

    @State private var questions: [ChallengeQuestion] = []
    @State private var index: Int = 0
    @State private var hearts: Int = 3
    @State private var score: Int = 0
    @State private var combo: Int = 0
    @State private var selectedOptionId: String?
    @State private var isLocked: Bool = false
    @State private var showResult: Bool = false

    private var currentQuestion: ChallengeQuestion? {
        guard index < questions.count else { return nil }
        return questions[index]
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 16) {
                topBar
                progressRow
                if let q = currentQuestion {
                    questionCard(q)
                    optionsList(q)
                }
                Spacer(minLength: 10)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            if showResult {
                let total = max(1, questions.count)
                let stars: Int = {
                    if hearts == 3 && score >= total - 1 { return 3 }
                    if score >= max(1, total / 2) { return 2 }
                    return 1
                }()
                let coins = isDailyQuest ? (score * 3 + 15) : (score * 4 + stars * 6)
                GameResultOverlay(
                    title: hearts == 0 ? "加油，下次一定行！" : "\(title) 完成！",
                    score: score,
                    total: total,
                    starsEarned: hearts == 0 ? 1 : stars,
                    coinsEarned: coins,
                    onReplay: { buildChallenge() },
                    onExit: { dismiss() }
                )
            }
        }
        .onAppear {
            buildChallenge()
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

            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text(subtitle)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }

            Spacer()

            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { idx in
                    Text(idx < hearts ? "❤️" : "🤍")
                        .font(.system(size: 16))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Capsule().fill(Color.white))
        }
    }

    private var progressRow: some View {
        HStack(spacing: 12) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.85)).frame(height: 10)
                    Capsule()
                        .fill(AppTheme.berryPink)
                        .frame(
                            width: geo.size.width * CGFloat(index + 1) / CGFloat(max(1, questions.count)),
                            height: 10
                        )
                        .animation(.spring(response: 0.35), value: index)
                }
            }
            .frame(height: 10)

            Text("\(min(index + 1, max(1, questions.count)))/\(max(1, questions.count))")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)

            if combo >= 2 {
                Text("🔥 x\(combo)")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(hex: "FF784F")))
            }
        }
    }

    private func questionCard(_ q: ChallengeQuestion) -> some View {
        VStack(spacing: 12) {
            switch q.kind {
            case .listenChooseChinese:
                WordTagPill(text: "🎧 听音辨义", bgColor: Color(hex: "E8F4FF"), fgColor: AppTheme.skyDark)
                Text("听发音，选出正确的中文意思")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                Button {
                    store.speakWord(q.target.word)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.3.fill")
                        Text("点击播放发音")
                    }
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 13)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.skyBlue, bottomColor: AppTheme.skyDark, cornerRadius: 20))

            case .chineseChooseEnglish:
                WordTagPill(text: "✨ 释义选词", bgColor: Color(hex: "FFEAF1"), fgColor: AppTheme.berryDark)
                Text(q.target.emoji)
                    .font(.system(size: 50))
                Text(q.target.meaning)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                    .multilineTextAlignment(.center)

            case .fillSentenceBlank:
                WordTagPill(text: "📖 例句填空", bgColor: Color(hex: "F1ECFF"), fgColor: AppTheme.lavenderDark)
                Text(q.promptText)
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                    .multilineTextAlignment(.center)
                Text(q.target.exampleZh)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .softCard(cornerRadius: 26, padding: 8)
    }

    private func optionsList(_ q: ChallengeQuestion) -> some View {
        VStack(spacing: 12) {
            ForEach(q.options) { option in
                let isCorrectOption = option.id == q.target.id
                let isSelected = selectedOptionId == option.id

                let topColor: Color = {
                    if selectedOptionId != nil {
                        if isCorrectOption { return AppTheme.mintGreen }
                        if isSelected { return Color(hex: "FF5E5E") }
                    }
                    return .white
                }()
                let bottomColor: Color = {
                    if selectedOptionId != nil {
                        if isCorrectOption { return AppTheme.mintDark }
                        if isSelected { return Color(hex: "D94141") }
                    }
                    return Color(hex: "E6DCEB")
                }()
                let textColor: Color = {
                    if selectedOptionId != nil && (isCorrectOption || isSelected) {
                        return .white
                    }
                    return AppTheme.softText
                }()

                Button {
                    answer(option, for: q)
                } label: {
                    HStack(spacing: 12) {
                        if q.kind == .listenChooseChinese {
                            Text(option.emoji)
                                .font(.system(size: 24))
                            Text(option.meaning)
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(textColor)
                        } else {
                            Text(option.word)
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(textColor)
                        }
                        Spacer()
                        if selectedOptionId != nil && isCorrectOption {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 20))
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: topColor, bottomColor: bottomColor, cornerRadius: 18))
                .disabled(isLocked)
            }
        }
    }

    private func buildChallenge() {
        let source = words.isEmpty ? store.repository.unitWords : words
        let total = min(questionCount, max(1, source.count))
        var pool = source.shuffled()
        while pool.count < total {
            pool.append(contentsOf: source.shuffled())
        }
        let picked = Array(pool.prefix(total))
        let allPool = store.repository.allWords

        questions = picked.enumerated().map { idx, target in
            var distractors = source.filter { $0.id != target.id }.shuffled()
            if distractors.count < 3 {
                distractors.append(contentsOf: allPool.filter { $0.id != target.id }.shuffled())
            }
            let opts = ([target] + Array(distractors.prefix(3))).shuffled()

            let blanked = makeBlankSentence(for: target)
            let kind: ChallengeQuestionKind
            if idx % 3 == 0 {
                kind = .listenChooseChinese
            } else if idx % 3 == 1 {
                kind = .chineseChooseEnglish
            } else if let blanked {
                return ChallengeQuestion(target: target, kind: .fillSentenceBlank, promptText: blanked, options: opts)
            } else {
                kind = .chineseChooseEnglish
            }
            return ChallengeQuestion(target: target, kind: kind, promptText: "", options: opts)
        }

        index = 0
        hearts = 3
        score = 0
        combo = 0
        selectedOptionId = nil
        isLocked = false
        showResult = false

        speakCurrentIfNeeded()
    }

    private func makeBlankSentence(for target: WordItem) -> String? {
        guard let range = target.exampleEn.range(of: target.word, options: .caseInsensitive) else {
            return nil
        }
        return target.exampleEn.replacingCharacters(in: range, with: " ______ ")
    }

    private func speakCurrentIfNeeded() {
        guard let q = currentQuestion, q.kind == .listenChooseChinese else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            store.speakWord(q.target.word)
        }
    }

    private func answer(_ option: WordItem, for q: ChallengeQuestion) {
        guard !isLocked else { return }
        isLocked = true
        selectedOptionId = option.id

        let correct = option.id == q.target.id
        if correct {
            score += 1
            combo += 1
            store.playCorrect(combo: combo)
            store.recordAnswer(wordId: q.target.id, isCorrect: true, combo: combo)
        } else {
            hearts = max(0, hearts - 1)
            combo = 0
            store.playWrong()
            store.recordAnswer(wordId: q.target.id, isCorrect: false, combo: 0)
            store.speakWord(q.target.word)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 0.72 : 1.15)) {
            if hearts == 0 || index + 1 >= questions.count {
                finishChallenge()
            } else {
                index += 1
                selectedOptionId = nil
                isLocked = false
                speakCurrentIfNeeded()
            }
        }
    }

    private func finishChallenge() {
        let total = max(1, questions.count)
        let stars: Int = {
            if hearts == 0 { return 1 }
            if hearts == 3 && score >= total - 1 { return 3 }
            if score >= max(1, total / 2) { return 2 }
            return 1
        }()
        let coins = isDailyQuest ? (score * 3 + 15) : (score * 4 + stars * 6)
        if isDailyQuest {
            store.completeDailyQuest(coinsEarned: coins)
        } else {
            store.completeGame(unitId: unitId, kind: .challenge, starsEarned: stars, coinsEarned: coins)
        }
        showResult = true
    }
}
