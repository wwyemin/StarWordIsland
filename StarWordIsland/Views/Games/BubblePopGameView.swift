import SwiftUI

struct BubblePopGameView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let section: UnitSection

    @State private var listenMode: Bool = true
    @State private var questions: [WordItem] = []
    @State private var roundIndex: Int = 0
    @State private var options: [WordItem] = []
    @State private var score: Int = 0
    @State private var combo: Int = 0
    @State private var selectedId: String?
    @State private var isLocked: Bool = false
    @State private var showHintWord: Bool = false
    @State private var showResult: Bool = false
    @State private var floatPhase: Bool = false

    private let bubblePalettes: [(Color, Color)] = [
        (Color(hex: "FF7FA3"), Color(hex: "E04F79")),
        (Color(hex: "56B4FF"), Color(hex: "2B8BE0")),
        (Color(hex: "9D86FF"), Color(hex: "735AE3")),
        (Color(hex: "3BD192"), Color(hex: "1DA36B"))
    ]

    private var currentTarget: WordItem? {
        guard roundIndex < questions.count else { return nil }
        return questions[roundIndex]
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 16) {
                topBar
                progressAndCombo
                promptCard
                Spacer(minLength: 6)
                bubblesGrid
                Spacer(minLength: 10)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            if showResult {
                let total = max(1, questions.count)
                let stars = score >= total - 1 ? 3 : (score >= total / 2 ? 2 : 1)
                let coins = score * 3 + stars * 5
                GameResultOverlay(
                    title: "听音捉泡泡完成！",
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
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                floatPhase = true
            }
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

            Text("🫧 听音捉泡泡")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            Spacer()

            Button {
                store.playTap()
                listenMode.toggle()
            } label: {
                Text(listenMode ? "选中文" : "选英文")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.skyDark)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white))
            }
        }
    }

    private var progressAndCombo: some View {
        HStack(spacing: 12) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.85)).frame(height: 10)
                    Capsule()
                        .fill(AppTheme.skyBlue)
                        .frame(
                            width: geo.size.width * CGFloat(roundIndex + 1) / CGFloat(max(1, questions.count)),
                            height: 10
                        )
                        .animation(.spring(response: 0.35), value: roundIndex)
                }
            }
            .frame(height: 10)

            Text("\(min(roundIndex + 1, max(1, questions.count)))/\(max(1, questions.count))")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)

            if combo >= 2 {
                Text("🔥 x\(combo)")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color(hex: "FF784F")))
                    .transition(.scale)
            }
        }
    }

    private var promptCard: some View {
        VStack(spacing: 12) {
            if let target = currentTarget {
                if listenMode {
                    Text("听一听，点出正确的中文泡泡！")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)

                    HStack(spacing: 14) {
                        Button {
                            store.speakWord(target.word)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "speaker.wave.3.fill")
                                    .font(.system(size: 22, weight: .bold))
                                Text("再听一遍")
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.skyBlue, bottomColor: AppTheme.skyDark, cornerRadius: 20))

                        Button {
                            store.speakWord(target.word, slow: true)
                        } label: {
                            Text("🐢 慢速")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.lavenderDark)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(Capsule().fill(Color(hex: "F1ECFF")))
                        }
                    }

                    if showHintWord {
                        Text("\(target.emoji) \(target.word)")
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.berryPink)
                            .transition(.opacity)
                    } else {
                        Button {
                            store.playTap()
                            showHintWord = true
                        } label: {
                            Text("👀 偷看单词拼写")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.mutedText)
                        }
                    }
                } else {
                    Text("看中文和图标，找出对应的英文泡泡！")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)
                    Text("\(target.emoji) \(target.meaning)")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 16)
        .softCard(cornerRadius: 26, padding: 8)
    }

    private var bubblesGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 18) {
            ForEach(Array(options.enumerated()), id: \.element.id) { idx, option in
                let palette = bubblePalettes[idx % bubblePalettes.count]
                let isTarget = option.id == currentTarget?.id
                let isPicked = selectedId == option.id
                let topColor: Color = {
                    if let selectedId {
                        if isTarget { return AppTheme.mintGreen }
                        if selectedId == option.id { return Color(hex: "FF5E5E") }
                    }
                    return palette.0
                }()
                let bottomColor: Color = {
                    if let selectedId {
                        if isTarget { return AppTheme.mintDark }
                        if selectedId == option.id { return Color(hex: "CC3D3D") }
                    }
                    return palette.1
                }()

                Button {
                    handleSelection(option)
                } label: {
                    VStack(spacing: 8) {
                        if listenMode {
                            Text(option.emoji)
                                .font(.system(size: 32))
                            Text(option.meaning)
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.75)
                        } else {
                            Text(option.word)
                                .font(.system(size: 18, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.72)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity)
                    .frame(height: 156)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: topColor, bottomColor: bottomColor, cornerRadius: 36))
                .offset(y: floatPhase ? (idx.isMultiple(of: 2) ? -6 : 6) : (idx.isMultiple(of: 2) ? 6 : -6))
                .scaleEffect(isPicked && isTarget ? 1.07 : 1.0)
                .disabled(isLocked)
            }
        }
    }

    private func setupGame() {
        let count = min(10, max(6, section.words.count))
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
        guard let target = currentTarget else { return }
        selectedId = nil
        isLocked = false
        showHintWord = false

        var distractors = section.words.filter { $0.id != target.id }.shuffled()
        if distractors.count < 3 {
            let extra = store.repository.unitWords.filter { $0.id != target.id }.shuffled()
            distractors.append(contentsOf: extra)
        }
        options = ([target] + Array(distractors.prefix(3))).shuffled()

        if listenMode {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                store.speakWord(target.word)
            }
        }
    }

    private func handleSelection(_ option: WordItem) {
        guard !isLocked, let target = currentTarget else { return }
        isLocked = true
        selectedId = option.id

        let correct = option.id == target.id
        if correct {
            score += 1
            combo += 1
            store.playCorrect(combo: combo)
            store.recordAnswer(wordId: target.id, isCorrect: true, combo: combo)
        } else {
            combo = 0
            store.playWrong()
            store.recordAnswer(wordId: target.id, isCorrect: false, combo: 0)
            store.speakWord(target.word)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 0.7 : 1.15)) {
            if roundIndex + 1 < questions.count {
                roundIndex += 1
                prepareRound()
            } else {
                let total = max(1, questions.count)
                let stars = score >= total - 1 ? 3 : (score >= total / 2 ? 2 : 1)
                let coins = score * 3 + stars * 5
                store.completeGame(unitId: section.id, kind: .bubble, starsEarned: stars, coinsEarned: coins)
                showResult = true
            }
        }
    }
}
