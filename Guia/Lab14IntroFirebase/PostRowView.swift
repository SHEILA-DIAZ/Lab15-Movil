import SwiftUI

struct PostRowView: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(post.title).font(.headline)
            Text(post.content).font(.subheadline)
            Text(post.authorEmail).font(.caption).foregroundStyle(.secondary)
            HStack {
                Text(post.category.uppercased())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.indigo.opacity(0.12), in: Capsule())
                Label(String(post.likes), systemImage: "heart")
                Spacer()
                Text(post.createdAt, style: .date)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 5)
    }
}
