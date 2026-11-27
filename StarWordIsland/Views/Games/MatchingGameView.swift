import SwiftUI

struct MatchTile: Identifiable, Equatable {
    let id = UUID()
    let pairId: String
    let display: String
    let isEnglish: Bool
    let emoji: String
    var isMatched: Bool = false
}

struct MatchingGameView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let section: UnitSection

    @State private var tiles: [MatchTile] = []
    @State private var firstSelectedId: UUID?
    @State private var mismatchIds: Set<UUID> = []
    @State private var moves: Int = 0
    @State private var matchedPairs: Int = 0
    @State private var totalPairs: Int = 6
    @State private var showResult: Bool = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            StorybookBackground()

            VStack(spacing: 16) {
                topBar
                statusBanner
                Spacer(minLength: 4)
                cardsGrid
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            if showResult {
                let stars = moves <= totalPairs + 2 ? 3 : (moves <= totalPairs + 6 ? 2 : 1)
                let coins = totalPairs * 3 + stars * 5
                GameResultOverlay(
                    title: "闪电连连看通关！",
                    score: totalPairs,
                    total: totalPairs,
                    starsEarned: stars,
                    coinsEarned: coins,
                    onReplay: { setupBoard() },
                    onExit: { dismiss() }
                )
            }
        }
        .onAppear {
            setupBoard()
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

            Text("🧩 闪电连连看")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            Spacer()

            Button {
                store.playTap()
                setupBoard()
            } label: {
                Text("换一组")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.mintDark)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white))
            }
        }
    }

    private var statusBanner: some View {
        HStack {
            Label("已配对 \(matchedPairs)/\(totalPairs)", systemImage: "checkmark.seal.fill")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.mintDark)
            Spacer()
            Text("尝试次数：\(moves)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)
        }
        .softCard(cornerRadius: 18, padding: 14)
    }

    private var cardsGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(tiles) { tile in
                let isSelected = firstSelectedId == tile.id
                let isMismatch = mismatchIds.contains(tile.id)

                let topColor: Color = {
                    if tile.isMatched { return Color(hex: "DFF9EC") }
                    if isMismatch { return Color(hex: "FF6B6B") }
                    if isSelected { return AppTheme.sunnyGold }
                    return tile.isEnglish ? Color(hex: "5AB6FF") : Color(hex: "FF85A6")
                }()

                let bottomColor: Color = {
                    if tile.isMatched { return Color(hex: "C2EED9") }
                    if isMismatch { return Color(hex: "D94141") }
                    if isSelected { return AppTheme.sunnyDark }
                    return tile.isEnglish ? Color(hex: "2C8CE0") : Color(hex: "DE557B")
                }()

                Button {
                    tapTile(tile)
                } label: {
                    VStack(spacing: 4) {
                        Text(tile.isEnglish ? "EN" : tile.emoji)
                            .font(.system(size: tile.isEnglish ? 10 : 20, weight: .heavy, design: .rounded))
                            .foregroundColor(tile.isMatched ? AppTheme.mintDark : .white.opacity(0.9))
                            .padding(.horizontal, tile.isEnglish ? 7 : 0)
                            .padding(.vertical, tile.isEnglish ? 2 : 0)
                            .background(
                                Capsule().fill(tile.isEnglish ? Color.white.opacity(0.24) : Color.clear)
                            )

                        Text(tile.display)
                            .font(.system(size: tile.display.count > 12 ? 12 : 14, weight: .heavy, design: .rounded))
                            .foregroundColor(tile.isMatched ? AppTheme.mintDark : .white)
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                            .minimumScaleFactor(0.72)
                    }
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity)
                    .frame(height: 112)
                }
                .buttonStyle(Bouncy3DButtonStyle(topColor: topColor, bottomColor: bottomColor, cornerRadius: 20))
                .opacity(tile.isMatched ? 0.52 : 1.0)
                .disabled(tile.isMatched || !mismatchIds.isEmpty)
            }
        }
    }

    private func setupBoard() {
        let count = min(6, section.words.count)
        let chosen = Array(section.words.shuffled().prefix(count))
        totalPairs = chosen.count
        matchedPairs = 0
        moves = 0
        firstSelectedId = nil
        mismatchIds = []
        showResult = false

        var generated: [MatchTile] = []
        for word in chosen {
            generated.append(MatchTile(pairId: word.id, display: word.word, isEnglish: true, emoji: word.emoji))
            generated.append(MatchTile(pairId: word.id, display: word.meaning, isEnglish: false, emoji: word.emoji))
        }
        tiles = generated.shuffled()
    }

    private func tapTile(_ tile: MatchTile) {
        guard !tile.isMatched, mismatchIds.isEmpty else { return }

        if tile.isEnglish {
            store.speakWord(tile.display)
        } else {
            store.playTap()
        }

        if let firstId = firstSelectedId {
            if firstId == tile.id {
                firstSelectedId = nil
                return
            }
            guard let firstIndex = tiles.firstIndex(where: { $0.id == firstId }),
                  let secondIndex = tiles.firstIndex(where: { $0.id == tile.id }) else {
                firstSelectedId = nil
                return
            }

            moves += 1
            let firstTile = tiles[firstIndex]
            let secondTile = tiles[secondIndex]

            if firstTile.pairId == secondTile.pairId && firstTile.isEnglish != secondTile.isEnglish {
                tiles[firstIndex].isMatched = true
                tiles[secondIndex].isMatched = true
                matchedPairs += 1
                firstSelectedId = nil
                store.playCorrect(combo: matchedPairs)
                store.recordAnswer(wordId: tile.pairId, isCorrect: true, combo: matchedPairs)

                if matchedPairs == totalPairs {
                    let stars = moves <= totalPairs + 2 ? 3 : (moves <= totalPairs + 6 ? 2 : 1)
                    let coins = totalPairs * 3 + stars * 5
                    store.completeGame(unitId: section.id, kind: .matching, starsEarned: stars, coinsEarned: coins)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                        showResult = true
                    }
                }
            } else {
                store.playWrong()
                store.recordAnswer(wordId: firstTile.pairId, isCorrect: false, combo: 0)
                mismatchIds = [firstTile.id, secondTile.id]
                firstSelectedId = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                    mismatchIds = []
                }
            }
        } else {
            firstSelectedId = tile.id
        }
    }
}
