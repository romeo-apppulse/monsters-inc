import SwiftUI

struct LeaderboardListView: View {
    let students: [RankedStudent]

    private var maxScore: Int {
        students.map { $0.student.score }.max() ?? 1
    }

    var body: some View {
        VStack(spacing: 10) {
            ForEach(students) { item in
                HStack(spacing: 12) {
                    // Rank badge
                    Text("#\(item.rank + 1)")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(Color(red: 0.55, green: 0.55, blue: 0.6))
                        )

                    // Name
                    Text(item.student.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(Color(red: 0.2, green: 0.2, blue: 0.25))

                    Spacer()

                    // Score bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(red: 0.93, green: 0.93, blue: 0.91))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.orange.opacity(0.6), Color.orange.opacity(0.3)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: scoreFraction(item.student.score) * geo.size.width)
                        }
                    }
                    .frame(width: 100, height: 8)

                    // Score
                    Text("\(item.student.score)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.orange)
                        .frame(width: 44, alignment: .trailing)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 0.97, green: 0.97, blue: 0.96))
                )
            }
        }
    }

    private func scoreFraction(_ score: Int) -> CGFloat {
        guard maxScore > 0 else { return 0 }
        return CGFloat(score) / CGFloat(maxScore)
    }
}
