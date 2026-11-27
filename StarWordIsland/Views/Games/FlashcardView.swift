import SwiftUI

struct FlashcardView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let section: UnitSection

    @State private var index: Int = 0
    @State private var isFlipped: Bool = false
    @State private var autoSpeak: Bool = true
    @State private var showSparkleBanner: Bool = false

    private var words: [WordItem] { section.words }

    private var currentWord: WordItem {
        words[min(index, max(0, words.count - 1))]
    }

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 18) {
                topBar
                progressIndicator
                Spacer(minLength: 4)
                cardStack
                Spacer(minLength: 4)
                bottomControls
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            if showSparkleBanner {
                VStack {
                    Text("太棒了！已标记为掌握 +5 ⭐")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AppTheme.mintGreen))
                        .shadow(radius: 8)
                        .padding(.top, 70)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onAppear {
            if autoSpeak, !words.isEmpty {
                store.speakWord(currentWord.word)
            }
        }
        .onChange(of: index) { _ in
            isFlipped = false
            if autoSpeak, !words.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    store.speakWord(currentWord.word)
                }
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
                    .shadow(color: Color.black.opacity(0.06), radius: 6, y: 2)
            }

            Spacer()

            Text("魔法点读卡 · \(index + 1)/\(words.count)")
                .font(.system(size: 16, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            Spacer()

            Button {
                store.playTap()
                autoSpeak.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: autoSpeak ? "headphones" : "speaker.slash")
                    Text(autoSpeak ? "自动" : "静音")
                }
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(autoSpeak ? AppTheme.skyDark : AppTheme.mutedText)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.white))
            }
        }
    }

    private var progressIndicator: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.8))
                    .frame(height: 10)
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: section.gradientStartHex), Color(hex: section.gradientEndHex)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * CGFloat(index + 1) / CGFloat(max(1, words.count)), height: 10)
                    .animation(.spring(response: 0.35), value: index)
            }
        }
        .frame(height: 10)
    }

    private var cardStack: some View {
        ZStack {
            cardFront
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))

            cardBack
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 430)
        .onTapGesture {
            store.playTap()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                isFlipped.toggle()
            }
        }
    }

    private var cardFront: some View {
        VStack(spacing: 16) {
            HStack {
                if currentWord.isCore {
                    WordTagPill(text: "核心词", bgColor: Color(hex: "FFEAF1"), fgColor: AppTheme.berryDark)
                } else if currentWord.isStar {
                    WordTagPill(text: "课标★", bgColor: Color(hex: "FFF4D9"), fgColor: Color(hex: "D98300"))
                } else {
                    WordTagPill(text: currentWord.unitTitle, bgColor: Color(hex: "EEF6FF"), fgColor: AppTheme.skyDark)
                }
                Spacer()
                let mastery = store.progress(for: currentWord.id).masteryLevel
                Text(mastery >= 2 ? "已掌握 ⭐" : "学习中 🌱")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(mastery >= 2 ? AppTheme.mintDark : AppTheme.mutedText)
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(Color(hex: section.gradientEndHex).opacity(0.28))
                    .frame(width: 118, height: 118)
                Text(currentWord.emoji)
                    .font(.system(size: 64))
            }

            Text(currentWord.word)
                .font(.system(size: currentWord.word.count > 14 ? 26 : 34, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            if !currentWord.phonetic.isEmpty {
                Text(currentWord.phonetic)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(AppTheme.mutedText)
            }

            HStack(spacing: 12) {
                Button {
                    store.speakWord(currentWord.word, slow: false)
                } label: {
                    Label("标准读", systemImage: "speaker.wave.2.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AppTheme.skyBlue))
                }

                Button {
                    store.speakWord(currentWord.word, slow: true)
                } label: {
                    Label("🐢 慢速", systemImage: "tortoise.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color(hex: "F1ECFF")))
                }
            }

            Spacer()

            Text("轻触卡片翻面查看中文和例句 👆")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.mutedText.opacity(0.8))
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color(hex: section.accentHex).opacity(0.18), radius: 18, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color(hex: section.gradientEndHex).opacity(0.45), lineWidth: 2)
        )
    }

    private var cardBack: some View {
        VStack(spacing: 16) {
            HStack {
                Text(currentWord.emoji)
                    .font(.system(size: 32))
                Text(currentWord.word)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Spacer()
                Button {
                    store.speakWord(currentWord.word)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(AppTheme.skyDark)
                        .padding(10)
                        .background(Circle().fill(Color(hex: "E8F4FF")))
                }
            }

            Divider()

            VStack(spacing: 6) {
                Text("中文意思")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                Text(currentWord.meaning)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.berryPink)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 6)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("📖 趣味例句")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                    Spacer()
                    Button {
                        store.speakWord(currentWord.exampleEn)
                    } label: {
                        Label("读例句", systemImage: "play.circle.fill")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.skyDark)
                    }
                }
                Text(currentWord.exampleEn)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text(currentWord.exampleZh)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color(hex: "F8F5FF")))

            Spacer()

            Text("再点一下翻回正面 ↺")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.mutedText.opacity(0.8))
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color(hex: section.accentHex).opacity(0.18), radius: 18, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color(hex: section.gradientEndHex).opacity(0.45), lineWidth: 2)
        )
    }

    private var bottomControls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    store.playTap()
                    store.addWordToMistakeBook(wordId: currentWord.id)
                    advance(by: 1)
                } label: {
                    Text("再练练 🔁")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.sunnyGold, bottomColor: AppTheme.sunnyDark, cornerRadius: 18))

                Button {
                    store.playCorrect(combo: 2)
                    store.markWordMastered(wordId: currentWord.id)
                    store.earnStars(5)
                    withAnimation { showSparkleBanner = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        withAnimation { showSparkleBanner = false }
                    }
                    advance(by: 1)
                } label: {
                    Text("我记住啦 ⭐")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.mintGreen, bottomColor: AppTheme.mintDark, cornerRadius: 18))
            }

            HStack(spacing: 16) {
                Button {
                    store.playTap()
                    advance(by: -1)
                } label: {
                    Label("上一个", systemImage: "chevron.left")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(index > 0 ? AppTheme.softText : AppTheme.mutedText.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                }
                .disabled(index == 0)

                Button {
                    store.playTap()
                    advance(by: 1)
                } label: {
                    HStack {
                        Text(index == words.count - 1 ? "重头再学" : "下一个")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.white))
                }
            }
        }
    }

    private func advance(by delta: Int) {
        guard !words.isEmpty else { return }
        let next = index + delta
        if next < 0 {
            index = 0
        } else if next >= words.count {
            index = 0
        } else {
            index = next
        }
    }
}
