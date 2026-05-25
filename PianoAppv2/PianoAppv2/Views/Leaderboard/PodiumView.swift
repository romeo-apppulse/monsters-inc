import SwiftUI

struct PodiumView: View {
    let students: [RankedStudent]

    var body: some View {
        let grouped = Dictionary(grouping: students, by: { $0.rank })

        HStack(alignment: .bottom, spacing: 16) {
            // Silver - LEFT
            podiumColumn(grouped[1] ?? [], rank: 1)
            // Gold - CENTER
            podiumColumn(grouped[0] ?? [], rank: 0)
            // Bronze - RIGHT
            podiumColumn(grouped[2] ?? [], rank: 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private func podiumColumn(_ items: [RankedStudent], rank: Int) -> some View {
        VStack(spacing: 10) {
            // Medal icon
            ZStack {
                Circle()
                    .fill(medalBackground(rank))
                    .frame(width: rank == 0 ? 56 : 46, height: rank == 0 ? 56 : 46)
                    .shadow(color: medalShadow(rank), radius: 6, x: 0, y: 3)

                Text(medal(for: rank))
                    .font(.system(size: rank == 0 ? 28 : 22))
            }

            // Student names + scores
            ForEach(items) { item in
                VStack(spacing: 2) {
                    Text(item.student.name)
                        .font(rank == 0 ? .headline : .subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text("\(item.student.score) pts")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(medalAccent(rank))
                }
            }

            // Podium block
            RoundedRectangle(cornerRadius: 10)
                .fill(podiumGradient(rank))
                .frame(height: height(for: rank))
                .frame(maxWidth: .infinity)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(podiumBorder(rank), lineWidth: 1.5)
                )
                .overlay(
                    Text(rankLabel(rank))
                        .font(Font.custom("PermanentMarker-Regular", size: rank == 0 ? 22 : 18))
                        .foregroundColor(medalAccent(rank).opacity(0.8))
                )
        }
    }

    private func height(for rank: Int) -> CGFloat {
        switch rank {
        case 0: return 100
        case 1: return 75
        case 2: return 60
        default: return 50
        }
    }

    private func medal(for rank: Int) -> String {
        switch rank {
        case 0: return "🥇"
        case 1: return "🥈"
        case 2: return "🥉"
        default: return ""
        }
    }

    private func rankLabel(_ rank: Int) -> String {
        switch rank {
        case 0: return "1st"
        case 1: return "2nd"
        case 2: return "3rd"
        default: return ""
        }
    }

    private func medalBackground(_ rank: Int) -> LinearGradient {
        switch rank {
        case 0:
            return LinearGradient(colors: [Color(red: 1, green: 0.85, blue: 0.3), Color(red: 1, green: 0.7, blue: 0.1)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 1:
            return LinearGradient(colors: [Color(red: 0.85, green: 0.85, blue: 0.9), Color(red: 0.7, green: 0.7, blue: 0.78)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 2:
            return LinearGradient(colors: [Color(red: 0.9, green: 0.7, blue: 0.45), Color(red: 0.75, green: 0.55, blue: 0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom)
        }
    }

    private func medalShadow(_ rank: Int) -> Color {
        switch rank {
        case 0: return Color(red: 1, green: 0.75, blue: 0).opacity(0.3)
        case 1: return Color.gray.opacity(0.2)
        case 2: return Color(red: 0.8, green: 0.6, blue: 0.3).opacity(0.25)
        default: return .clear
        }
    }

    private func medalAccent(_ rank: Int) -> Color {
        switch rank {
        case 0: return Color(red: 0.8, green: 0.6, blue: 0)
        case 1: return Color(red: 0.5, green: 0.5, blue: 0.55)
        case 2: return Color(red: 0.7, green: 0.5, blue: 0.25)
        default: return .secondary
        }
    }

    private func podiumGradient(_ rank: Int) -> LinearGradient {
        switch rank {
        case 0:
            return LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.8), Color(red: 1, green: 0.9, blue: 0.65)], startPoint: .top, endPoint: .bottom)
        case 1:
            return LinearGradient(colors: [Color(red: 0.94, green: 0.94, blue: 0.96), Color(red: 0.88, green: 0.88, blue: 0.92)], startPoint: .top, endPoint: .bottom)
        case 2:
            return LinearGradient(colors: [Color(red: 1, green: 0.92, blue: 0.82), Color(red: 0.95, green: 0.85, blue: 0.7)], startPoint: .top, endPoint: .bottom)
        default:
            return LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom)
        }
    }

    private func podiumBorder(_ rank: Int) -> Color {
        switch rank {
        case 0: return Color(red: 1, green: 0.8, blue: 0.3).opacity(0.6)
        case 1: return Color.gray.opacity(0.25)
        case 2: return Color(red: 0.85, green: 0.65, blue: 0.35).opacity(0.5)
        default: return .clear
        }
    }
}
