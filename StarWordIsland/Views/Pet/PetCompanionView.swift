import SwiftUI

enum PetTab: String, CaseIterable {
    case snacks = "🍰 喂零食"
    case companions = "🐾 换伙伴"
    case wardrobe = "🎀 魔法衣橱"
}

struct PetCompanionView: View {
    @EnvironmentObject private var store: AppStore

    @State private var activeTab: PetTab = .snacks
    @State private var petSpeech: String = "点我可以和我聊天哦！✨"
    @State private var bounce = false
    @State private var showLevelUpConfetti = false
    @State private var alertMessage: String?

    var body: some View {
        ZStack {
            StorybookBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    headerRow
                    petStageCard
                    tabPicker
                    tabContent
                    Spacer(minLength: 96)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
            }

            if showLevelUpConfetti {
                ConfettiView()
            }
        }
        .alert("星星还不够哦", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("去学习赚星星", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("🎀 萌宠小窝")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)
                Text("学单词赚星星，把小宠物养得白白胖胖！")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
            }
            Spacer()
            HStack(spacing: 5) {
                Text("⭐")
                Text("\(store.profile.stars)")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(hex: "D48200"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color(hex: "FFF6D6")))
            .overlay(Capsule().stroke(Color.white, lineWidth: 1.5))
        }
    }

    private var petStageCard: some View {
        VStack(spacing: 14) {
            Text(petSpeech)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.softText)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(Capsule().fill(Color.white.opacity(0.95)))
                .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)

            Button {
                store.playPetHappy()
                petSpeech = store.profile.pet.activePet.lines.randomElement() ?? "You are super!"
                withAnimation(.spring(response: 0.25, dampingFraction: 0.4)) {
                    bounce.toggle()
                }
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white, Color(hex: "FFEAF4")],
                                center: .center,
                                startRadius: 10,
                                endRadius: 80
                            )
                        )
                        .frame(width: 142, height: 142)
                        .shadow(color: Color(hex: "FF85B3").opacity(0.25), radius: 14, y: 6)

                    Text(store.profile.pet.activePet.emoji)
                        .font(.system(size: 82))
                        .frame(width: 142, height: 142)
                        .scaleEffect(bounce ? 1.12 : 1.0)

                    if store.profile.pet.activeAccessory != .none {
                        Text(store.profile.pet.activeAccessory.emoji)
                            .font(.system(size: 36))
                            .offset(x: 6, y: -4)
                    }
                }
            }
            .buttonStyle(.plain)

            VStack(spacing: 8) {
                HStack {
                    Text("\(store.profile.pet.activePet.name) · Lv.\(store.profile.pet.level)")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.softText)
                    WordTagPill(
                        text: store.profile.pet.stageTitle,
                        bgColor: Color(hex: "EFEAFF"),
                        fgColor: AppTheme.lavenderDark
                    )
                    Spacer()
                    Text("心情 \(store.profile.pet.mood)% 💖")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.berryDark)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.7)).frame(height: 11)
                        Capsule()
                            .fill(LinearGradient(colors: [AppTheme.lavender, AppTheme.berryPink], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(12, geo.size.width * store.profile.pet.levelProgress), height: 11)
                            .animation(.spring(response: 0.4), value: store.profile.pet.xp)
                    }
                }
                .frame(height: 11)

                HStack {
                    Text("成长经验 \(store.profile.pet.xp) / \(store.profile.pet.nextLevelXP) XP")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)
                    Spacer()
                    Text("轻拍宠物打招呼 👆")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.mutedText)
                }
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: "F3EDFF"), Color(hex: "FFEBF3")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.white, lineWidth: 2))
    }

    private var tabPicker: some View {
        HStack(spacing: 8) {
            ForEach(PetTab.allCases, id: \.self) { tab in
                let selected = activeTab == tab
                Button {
                    store.playTap()
                    activeTab = tab
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(selected ? .white : AppTheme.mutedText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(selected ? AppTheme.lavender : Color.white))
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch activeTab {
        case .snacks:
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(PetSnack.allSnacks) { snack in
                    VStack(spacing: 8) {
                        Text(snack.emoji)
                            .font(.system(size: 40))
                        Text(snack.name)
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.softText)
                        Text("+\(snack.xpGain) XP · 心情 +\(snack.moodGain)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.mintDark)

                        Button {
                            let res = store.feedPet(snack: snack)
                            if res.success {
                                petSpeech = snack.reaction
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) {
                                    bounce.toggle()
                                }
                                if res.leveledUp {
                                    showLevelUpConfetti = true
                                    petSpeech = "耶！我升级成 \(store.profile.pet.stageTitle) 啦！🎉"
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                                        showLevelUpConfetti = false
                                    }
                                }
                            } else {
                                store.playWrong()
                                alertMessage = "需要 \(snack.cost) 颗星星才能买 \(snack.name)，快去单词岛闯关赚星星吧！"
                            }
                        } label: {
                            Text("喂食 \(snack.cost) ⭐")
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                        }
                        .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.berryPink, bottomColor: AppTheme.berryDark, cornerRadius: 14))
                    }
                    .softCard(cornerRadius: 20, padding: 14)
                }
            }

        case .companions:
            VStack(spacing: 12) {
                ForEach(PetType.allCases) { pet in
                    let unlocked = store.profile.pet.unlockedPets.contains(pet)
                    let active = store.profile.pet.activePet == pet
                    HStack(spacing: 14) {
                        Text(pet.emoji)
                            .font(.system(size: 42))
                            .frame(width: 58, height: 58)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: "F8F4FF")))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(pet.name)
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.softText)
                            Text(pet.tagline)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(AppTheme.mutedText)
                        }

                        Spacer()

                        Button {
                            if !store.buyOrSelectPet(pet) {
                                store.playWrong()
                                alertMessage = "解锁 \(pet.name) 需要 \(pet.unlockCost) 颗星星哦！"
                            } else {
                                petSpeech = pet.lines.first ?? "你好呀！"
                            }
                        } label: {
                            Text(active ? "陪伴中 ✓" : (unlocked ? "切换" : "\(pet.unlockCost) ⭐"))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(active ? AppTheme.mintDark : .white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(
                                    Capsule().fill(
                                        active ? Color(hex: "DFF9EC") : (unlocked ? AppTheme.lavender : AppTheme.sunnyGold)
                                    )
                                )
                        }
                    }
                    .softCard(cornerRadius: 20, padding: 14)
                }
            }

        case .wardrobe:
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(PetAccessory.allCases) { item in
                    let unlocked = store.profile.pet.unlockedAccessories.contains(item)
                    let active = store.profile.pet.activeAccessory == item

                    VStack(spacing: 8) {
                        Text(item.emoji)
                            .font(.system(size: 38))
                        Text(item.name)
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.softText)

                        Button {
                            if !store.buyOrSelectAccessory(item) {
                                store.playWrong()
                                alertMessage = "解锁 \(item.name) 需要 \(item.unlockCost) 颗星星哦！"
                            }
                        } label: {
                            Text(active ? "已穿戴 ✓" : (unlocked ? "戴上" : "解锁 \(item.unlockCost) ⭐"))
                                .font(.system(size: 13, weight: .heavy, design: .rounded))
                                .foregroundColor(active ? AppTheme.mintDark : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(
                                        active ? Color(hex: "DFF9EC") : (unlocked ? AppTheme.skyBlue : AppTheme.sunnyGold)
                                    )
                                )
                        }
                    }
                    .softCard(cornerRadius: 20, padding: 14)
                }
            }
        }
    }
}
