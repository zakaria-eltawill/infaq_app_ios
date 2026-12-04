import SwiftUI

/// `/notifications` (`nd`) — SCREENS.md §19.
struct NotificationsView: View {
    @Environment(AppState.self) private var app
    @State private var items: [AppNotification]?

    var body: some View {
        Page(title: "التنبيهات") {
            HStack(alignment: .center) {
                Text("ما يخصّك من حركة الدائرة — بلا ضجيج.").font(Typo.body(14)).foregroundStyle(Palette.faint)
                Spacer()
                if (items ?? []).contains(where: { $0.readAt == nil }) {
                    Button("علّم الكل كمقروء") {
                        items = items?.map { var n = $0; n.readAt = n.readAt ?? .now; return n }; app.unread = 0
                    }
                    .font(Typo.body(14, .medium)).foregroundStyle(Palette.emph).frame(minHeight: 44)
                }
            }
            if let items {
                if items.isEmpty {
                    EmptyStateCard(heading: "لا تنبيهات بعد", message: "حين تتحرّك حالة تخصّك — تأكيد مساهمة، أو حالة تركيز جديدة — يصلك التنبيه هنا.")
                } else {
                    VStack(spacing: 10) { ForEach(items) { n in row(n) } }
                }
            } else {
                VStack(spacing: 10) { ForEach(0..<3, id: \.self) { _ in Skeleton(height: 76, radius: Radius.card) } }
            }
        }
        .task { items = try? await app.services.notifications.list() }
    }

    private func row(_ n: AppNotification) -> some View {
        Button {
            if let i = items?.firstIndex(of: n), items?[i].readAt == nil { items?[i].readAt = .now; app.unread = max(0, app.unread - 1) }
            if n.path == "/home" { app.select(.home) } else if n.path?.hasPrefix("/me") == true { app.select(.me) }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Circle().fill(n.readAt == nil ? Palette.emph : .clear).frame(width: 8, height: 8).padding(.top, 8)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(n.title).font(Typo.body(14, n.readAt == nil ? .semibold : .regular)).foregroundStyle(n.readAt == nil ? Palette.ink : Palette.muted)
                        Spacer()
                        Text(Fmt.dayMonth(n.createdAt)).font(Typo.body(12)).foregroundStyle(Palette.faint)
                    }
                    Text(n.body).font(Typo.body(14)).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 16)
            .background(RoundedRectangle(cornerRadius: Radius.card).fill(n.readAt == nil ? Palette.paper : Palette.bg))
            .overlay(RoundedRectangle(cornerRadius: Radius.card).strokeBorder(Palette.rule, lineWidth: 1))
        }
        .buttonStyle(PressScale(scale: 0.99))
        .accessibilityLabel(n.title + (n.readAt == nil ? " — غير مقروء" : ""))
    }
}
