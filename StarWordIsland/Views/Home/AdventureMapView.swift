import SwiftUI

struct AdventureMapView: View {
    @EnvironmentObject private var store: AppStore
    var onSwitchTab: (MainTab) -> Void

    @State private var showDailyQuest = false
    @State private var dailyWords: [WordItem] = []
    @State private var petBubbleText: String = "Hi! 今天一起去单词岛寻宝吧！"
    @State private var petBouncing = false

    private let twoColumns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                StorybookBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        headerBar
                        petGreetingBanner
                        dailyQuestCard
                        unitsSection
                        appendixSection
                        Spacer(minLength: 96)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showDailyQuest) {
                StarChallengeView(
                    title: "每日魔法挑战",
                    subtitle: "5 道精选单词趣味关卡",
                    words: dailyWords,
                    unitId: nil,
                    questionCount: 5,
                    isDailyQuest: true,
                    isMistakeRescue: false
                )
                .environmentObject(store)
            }
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FFD6E4"), Color(hex: "FFEBC2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)
                Text(store.profile.avatarEmoji)
                    .font(.system(size: 30))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Hi, \(store.profile.nickname) ✨")
                    .font(.system(size: 21, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text("沪教版四年级上册 · 2022新课标")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }

            Spacer()

            HStack(spacing: 8) {
                statPill(emoji: "🔥", value: "\(store.profile.streakDays)", bg: Color(hex: "FFF0E3"), fg: Color(hex: "EB6A14"))
                statPill(emoji: "⭐", value: "\(store.profile.stars)", bg: Color(hex: "FFF7D6"), fg: Color(hex: "D98300"))
            }
        }
    }

    private func statPill(emoji: String, value: String, bg: Color, fg: Color) -> some View {
        HStack(spacing: 4) {
            Text(emoji).font(.system(size: 14))
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(fg)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(bg))
        .overlay(Capsule().stroke(Color.white, lineWidth: 1.5))
    }

    // MARK: - Pet Banner

    private var petGreetingBanner: some View {
        HStack(spacing: 14) {
            Button {
                store.playPetHappy()
                petBubbleText = store.profile.pet.activePet.lines.randomElement() ?? "You are amazing!"
                withAnimation(.spring(response: 0.28, dampingFraction: 0.45)) {
                    petBouncing.toggle()
                }
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "F1EBFF"), Color(hex: "FFEAF2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                    Text(store.profile.pet.activePet.emoji)
                        .font(.system(size: 36))
                        .frame(width: 64, height: 64)
                        .scaleEffect(petBouncing ? 1.16 : 1.0)

                    if store.profile.pet.activeAccessory != .none {
                        Text(store.profile.pet.activeAccessory.emoji)
                            .font(.system(size: 18))
                            .offset(x: 4, y: -4)
                    }
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(store.profile.pet.activePet.name)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                    WordTagPill(
                        text: "Lv.\(store.profile.pet.level) \(store.profile.pet.stageTitle)",
                        bgColor: Color(hex: "EFEAFF"),
                        fgColor: AppTheme.lavenderDark
                    )
                }
                Text(petBubbleText)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                    .lineLimit(2)
            }

            Spacer()

            Button {
                store.playTap()
                onSwitchTab(.pet)
            } label: {
                Text("互动")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.lavenderDark)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color(hex: "F1ECFF")))
            }
        }
        .softCard(cornerRadius: 22, padding: 14)
    }

    // MARK: - Daily Quest

    private var dailyQuestCard: some View {
        Button {
            store.playTap()
            dailyWords = store.wordsForDailyQuest()
            showDailyQuest = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.26))
                        .frame(width: 58, height: 58)
                    Text(store.isDailyQuestDoneToday ? "🌟" : "🪄")
                        .font(.system(size: 32))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("每日魔法挑战")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        if store.isDailyQuestDoneToday {
                            Text("今日已打卡 ✓")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "1DA36B"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Color.white))
                        }
                    }
                    Text(store.isDailyQuestDoneToday ? "再玩一次巩固记忆，继续赢星星！" : "5 个精选单词闯关 · 奖励 +25 星星")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(.white)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: store.isDailyQuestDoneToday
                        ? [Color(hex: "34C789"), Color(hex: "63DFAA")]
                        : [Color(hex: "FF6B8B"), Color(hex: "FF9B7B")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color(hex: "FF6B8B").opacity(0.28), radius: 14, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Units Grid

    private var unitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🏝️ 单元冒险岛")
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Spacer()
                Text("已掌握 \(store.totalMasteredUnitWords)/\(store.repository.unitWords.count) 词")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.berryPink)
            }

            LazyVGrid(columns: twoColumns, spacing: 14) {
                ForEach(store.repository.units) { unit in
                    NavigationLink {
                        UnitHubView(section: unit)
                    } label: {
                        UnitIslandCard(
                            section: unit,
                            masteredCount: store.masteredCount(in: unit),
                            bestStars: store.profile.unitBestStars[unit.id] ?? 0
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Appendix Section

    private var appendixSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("✨ 附录魔法宝库")
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Spacer()
                Text("专有名词 · 月份 · 数词")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }

            LazyVGrid(columns: twoColumns, spacing: 12) {
                ForEach(store.repository.appendixSections) { section in
                    NavigationLink {
                        UnitHubView(section: section)
                    } label: {
                        UnitIslandCard(
                            section: section,
                            masteredCount: store.masteredCount(in: section),
                            bestStars: store.profile.unitBestStars[section.id] ?? 0
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct UnitIslandCard: View {
    let section: UnitSection
    let masteredCount: Int
    let bestStars: Int

    private var progress: Double {
        guard !section.words.isEmpty else { return 0 }
        return Double(masteredCount) / Double(section.words.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.28))
                        .frame(width: 46, height: 46)
                    Text(section.iconEmoji)
                        .font(.system(size: 26))
                }
                Spacer()
                HStack(spacing: 2) {
                    ForEach(1...3, id: \.self) { star in
                        Image(systemName: star <= bestStars ? "star.fill" : "star")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(star <= bestStars ? Color(hex: "FFF078") : Color.white.opacity(0.45))
                    }
                }
                .padding(.top, 4)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(section.unitCode)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))
                Text(section.chineseTitle)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(section.englishTitle)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.86))
                    .lineLimit(1)
            }

            VStack(alignment: .leading, spacing: 4) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.32))
                            .frame(height: 7)
                        Capsule()
                            .fill(Color.white)
                            .frame(width: max(6, geo.size.width * progress), height: 7)
                    }
                }
                .frame(height: 7)

                HStack {
                    Text("\(masteredCount)/\(section.words.count) 词")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.95))
                    Spacer()
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color(hex: section.gradientStartHex), Color(hex: section.gradientEndHex)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color(hex: section.accentHex).opacity(0.26), radius: 10, x: 0, y: 6)
    }
}
