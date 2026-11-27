import SwiftUI

struct GameResultOverlay: View {
    @EnvironmentObject private var store: AppStore

    let title: String
    let score: Int
    let total: Int
    let starsEarned: Int
    let coinsEarned: Int
    let onReplay: () -> Void
    let onExit: () -> Void

    @State private var appear = false

    private var encouragement: String {
        switch starsEarned {
        case 3: return "太惊艳啦！\(store.profile.pet.activePet.name)为你骄傲得跳起来！"
        case 2: return "很棒的表现！再练一轮就能拿满 3 颗金星啦！"
        default: return "勇敢完成挑战！多听多练，下次一定更厉害！"
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.42)
                .ignoresSafeArea()

            ConfettiView()

            VStack(spacing: 18) {
                Text(store.profile.pet.activePet.emoji)
                    .font(.system(size: 64))
                    .scaleEffect(appear ? 1.0 : 0.4)
                    .animation(.spring(response: 0.45, dampingFraction: 0.55), value: appear)

                Text(title)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.softText)

                HStack(spacing: 12) {
                    ForEach(1...3, id: \.self) { idx in
                        Image(systemName: idx <= starsEarned ? "star.fill" : "star")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(idx <= starsEarned ? AppTheme.sunnyGold : Color(hex: "E2DCE8"))
                            .scaleEffect(appear && idx <= starsEarned ? 1.05 : 0.7)
                            .animation(.spring(response: 0.45, dampingFraction: 0.55).delay(Double(idx) * 0.12), value: appear)
                    }
                }

                HStack(spacing: 16) {
                    resultBadge(title: "答对题数", value: "\(score)/\(total)", bg: Color(hex: "EEF8FF"), fg: AppTheme.skyDark)
                    resultBadge(title: "获得星星", value: "+\(coinsEarned) ⭐", bg: Color(hex: "FFF6DC"), fg: Color(hex: "D48200"))
                }

                Text(encouragement)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.mutedText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)

                VStack(spacing: 12) {
                    Button {
                        store.playTap()
                        onReplay()
                    } label: {
                        Text("再玩一次 🔁")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(Bouncy3DButtonStyle(topColor: AppTheme.berryPink, bottomColor: AppTheme.berryDark, cornerRadius: 18))

                    Button {
                        store.playTap()
                        onExit()
                    } label: {
                        Text("返回游乐场")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.mutedText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: "F5EFF7")))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.18), radius: 24, x: 0, y: 10)
            )
            .padding(.horizontal, 26)
            .scaleEffect(appear ? 1.0 : 0.88)
            .opacity(appear ? 1.0 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.76), value: appear)
        }
        .onAppear {
            appear = true
            store.playVictory()
        }
    }

    private func resultBadge(title: String, value: String, bg: Color, fg: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.mutedText)
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(fg)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(bg))
    }
}
