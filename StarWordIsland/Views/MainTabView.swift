import SwiftUI

enum MainTab: Int, CaseIterable {
    case map
    case pet
    case wordbook
    case profile

    var title: String {
        switch self {
        case .map: return "冒险岛"
        case .pet: return "小宠物"
        case .wordbook: return "词库本"
        case .profile: return "成长屋"
        }
    }

    var icon: String {
        switch self {
        case .map: return "map.fill"
        case .pet: return "pawprint.fill"
        case .wordbook: return "book.closed.fill"
        case .profile: return "trophy.fill"
        }
    }

    var color: Color {
        switch self {
        case .map: return AppTheme.berryPink
        case .pet: return AppTheme.lavender
        case .wordbook: return AppTheme.skyBlue
        case .profile: return AppTheme.sunnyGold
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: MainTab = .map

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .map:
                    AdventureMapView(onSwitchTab: { tab in selectedTab = tab })
                case .pet:
                    PetCompanionView()
                case .wordbook:
                    WordbookView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            customTabBar
        }
        .ignoresSafeArea(.keyboard)
    }

    private var customTabBar: some View {
        HStack(spacing: 8) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    store.playTap()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.72)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if isSelected {
                                Capsule()
                                    .fill(tab.color.opacity(0.16))
                                    .frame(width: 56, height: 32)
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 19, weight: .bold))
                                .foregroundColor(isSelected ? tab.color : AppTheme.mutedText)
                                .scaleEffect(isSelected ? 1.08 : 1.0)
                        }
                        Text(tab.title)
                            .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                            .foregroundColor(isSelected ? tab.color : AppTheme.mutedText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color.white.opacity(0.86))
                )
                .shadow(color: Color(hex: "8E6C88").opacity(0.16), radius: 18, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white, lineWidth: 1.5)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 6)
    }
}
