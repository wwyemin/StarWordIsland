import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore

    @State private var showResetConfirm = false
    @State private var showNameEditor = false
    @State private var draftNickname = ""

    private let avatarOptions = ["👧🏻", "🧚‍♀️", "🐰", "🐱", "🦄", "🌸", "🌟", "🎀"]

    var body: some View {
        ZStack {
            StorybookBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    profileCard
                    statsGrid
                    unitProgressSection
                    achievementsSection
                    settingsSection
                    Spacer(minLength: 96)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
            }
        }
        .alert("修改昵称", isPresented: $showNameEditor) {
            TextField("输入你的小昵称", text: $draftNickname)
            Button("取消", role: .cancel) {}
            Button("保存") {
                let clean = draftNickname.trimmingCharacters(in: .whitespacesAndNewlines)
                if !clean.isEmpty {
                    store.profile.nickname = clean
                }
            }
        }
        .confirmationDialog("确定要重置全部学习进度吗？", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("重置全部记录", role: .destructive) {
                store.resetAllProgress()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("这将清空已掌握单词、星星、徽章和宠物成长记录。")
        }
    }

    private var profileCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                Text(store.profile.avatarEmoji)
                    .font(.system(size: 46))
                    .frame(width: 72, height: 72)
                    .background(Circle().fill(Color(hex: "FFEAF2")))

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(store.profile.nickname)
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.softText)
                        Button {
                            draftNickname = store.profile.nickname
                            showNameEditor = true
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(AppTheme.berryPink)
                        }
                    }
                    Text("沪教版四年级上册（2022新课标）")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)
                    Text("萌宠伙伴：\(store.profile.pet.activePet.emoji) \(store.profile.pet.activePet.name) Lv.\(store.profile.pet.level)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.lavenderDark)
                }
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(avatarOptions, id: \.self) { emoji in
                        Button {
                            store.playTap()
                            store.profile.avatarEmoji = emoji
                        } label: {
                            Text(emoji)
                                .font(.system(size: 24))
                                .frame(width: 42, height: 42)
                                .background(
                                    Circle().fill(
                                        store.profile.avatarEmoji == emoji ? Color(hex: "FFD6E4") : Color(hex: "F6F2F8")
                                    )
                                )
                        }
                    }
                }
            }
        }
        .softCard(cornerRadius: 24, padding: 16)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            statTile(emoji: "📘", title: "掌握单元词", value: "\(store.totalMasteredUnitWords)/\(store.repository.unitWords.count)", bg: Color(hex: "EBF6FF"), fg: AppTheme.skyDark)
            statTile(emoji: "🔥", title: "连续学习", value: "\(store.profile.streakDays) 天", bg: Color(hex: "FFF1E6"), fg: Color(hex: "EB6A14"))
            statTile(emoji: "⭐", title: "累计获得星星", value: "\(store.profile.totalStarsEarned)", bg: Color(hex: "FFF7D9"), fg: Color(hex: "D48200"))
            statTile(emoji: "⚡", title: "最高连击", value: "\(store.profile.maxCombo) 连对", bg: Color(hex: "F1ECFF"), fg: AppTheme.lavenderDark)
        }
    }

    private func statTile(emoji: String, title: String, value: String, bg: Color, fg: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(emoji).font(.system(size: 22))
                Spacer()
            }
            Text(value)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(fg)
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(bg))
    }

    private var unitProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📊 各单元掌握进度")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            VStack(spacing: 10) {
                ForEach(store.repository.units) { unit in
                    let mastered = store.masteredCount(in: unit)
                    let total = max(1, unit.words.count)
                    HStack(spacing: 10) {
                        Text(unit.iconEmoji)
                            .font(.system(size: 20))
                        Text(unit.unitCode)
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.softText)
                            .frame(width: 50, alignment: .leading)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color(hex: "F2ECF7")).frame(height: 9)
                                Capsule()
                                    .fill(Color(hex: unit.accentHex))
                                    .frame(width: max(6, geo.size.width * CGFloat(mastered) / CGFloat(total)), height: 9)
                            }
                        }
                        .frame(height: 9)

                        Text("\(mastered)/\(unit.words.count)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.mutedText)
                            .frame(width: 44, alignment: .trailing)
                    }
                }
            }
            .softCard(cornerRadius: 22, padding: 16)
        }
    }

    private var achievementsSection: some View {
        let badges = store.achievements()
        let unlockedCount = badges.filter(\.isUnlocked).count

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🏆 荣誉徽章墙")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Spacer()
                Text("已点亮 \(unlockedCount)/\(badges.count)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.berryPink)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(badges) { badge in
                    VStack(spacing: 6) {
                        Text(badge.emoji)
                            .font(.system(size: 32))
                            .grayscale(badge.isUnlocked ? 0 : 1)
                            .opacity(badge.isUnlocked ? 1 : 0.35)
                        Text(badge.title)
                            .font(.system(size: 12, weight: .heavy, design: .rounded))
                            .foregroundColor(badge.isUnlocked ? AppTheme.softText : AppTheme.mutedText)
                            .lineLimit(1)
                        Text(badge.subtitle)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.mutedText)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, minHeight: 112)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(badge.isUnlocked ? Color.white : Color.white.opacity(0.6))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(badge.isUnlocked ? Color(hex: badge.colorHex).opacity(0.55) : AppTheme.softBorder, lineWidth: 1.5)
                    )
                }
            }
        }
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("⚙️ 学习设置")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.softText)

            VStack(spacing: 14) {
                HStack {
                    Text("英语口音")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                    Spacer()
                    Picker("口音", selection: $store.profile.accentCode) {
                        Text("英式 🇬🇧").tag("en-GB")
                        Text("美式 🇺🇸").tag("en-US")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 170)
                }

                Divider()

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("朗读语速")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.softText)
                        Spacer()
                        Button("试听发音 🔊") {
                            store.speakWord("You are doing a great job!")
                        }
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.skyDark)
                    }
                    Slider(value: $store.profile.speechRate, in: 0.34...0.56, step: 0.02)
                        .tint(AppTheme.berryPink)
                }

                Divider()

                Toggle(isOn: $store.profile.soundEnabled) {
                    Text("游戏趣味音效")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                }
                .tint(AppTheme.mintGreen)

                Toggle(isOn: $store.profile.hapticsEnabled) {
                    Text("按键轻震动反馈")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                }
                .tint(AppTheme.mintGreen)

                Divider()

                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Text("重置全部学习进度")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
            }
            .softCard(cornerRadius: 22, padding: 16)
        }
    }
}
