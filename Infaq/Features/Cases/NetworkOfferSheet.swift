import SwiftUI

/// Network offer sheet (`ul`): one textarea, sent to the case's guarantor only. The draft autosaves.
struct NetworkOfferSheet: View {
    @Environment(AppState.self) private var app
    let c: CaseItem
    var onSent: () -> Void
    @State private var text = ""
    @State private var attempted = false
    @State private var sending = false
    @State private var failure: String?
    @State private var shake = 0
    @State private var sent = 0

    private var draft: Draft { Draft(key: "offer:\(app.user?.id ?? ""):\(c.id)") }
    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var textError: String? { trimmed.count < 5 ? "اكتب سطرًا على الأقل، ليعرف الضامن كيف تعاون." : nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(c.category.networkLabel ?? c.category.label).font(Typo.body(14)).foregroundStyle(Palette.faint)
                    Text(c.title).font(Typo.display(23)).foregroundStyle(Palette.ink).lineLimit(3)
                        .accessibilityAddTraits(.isHeader)
                }
                InfaqTextArea(label: "كيف تقدر تعاون؟", text: $text, maxLength: 1000, error: attempted ? textError : nil)
                    .modifier(Shake(trigger: shake))
                HStack(alignment: .top, spacing: 8) {
                    Icon("lock", size: 16).padding(.top, 4)
                    Text("يصل للضامن وحده، وهو من يربطك بأهل الحالة إن رأى ذلك مناسبًا.")
                }
                .font(Typo.body(14)).foregroundStyle(Palette.muted)
                .accessibilityElement(children: .combine)
                if let failure { InlineAlert(text: failure) }
                Button("أرسل العرض للضامن") { Task { await send() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: sending))
                    .accessibilityIdentifier("offer.send")
            }
            .padding(.horizontal, 24).padding(.top, 28).padding(.bottom, 32)
            .background(Color.clear.contentShape(Rectangle()).onTapGesture { UIApplication.shared.endEditing() })
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.raised.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.sheet)
        .environment(\.layoutDirection, .rightToLeft)
        .animation(Motion.spring, value: failure)
        .sensoryFeedback(.error, trigger: shake)
        .sensoryFeedback(.success, trigger: sent)
        .onAppear { text = draft.load("text") }
        .onChange(of: text) { _, v in draft.save("text", v) }
    }

    private func send() async {
        attempted = true
        guard textError == nil else { shake += 1; return }
        guard !sending else { return }
        sending = true; failure = nil
        defer { sending = false }
        do {
            try await app.services.cases.offer(caseId: c.id, text: trimmed)
            draft.discard(["text"])
            sent += 1
            onSent()
        } catch let e as ServiceError where e.status == 409 {
            draft.discard(["text"]); onSent()
        } catch let e as ServiceError where e.offline {
            failure = "لست متصلًا الآن. ما كتبته محفوظ، أرسله حين يعود الاتصال."
        } catch {
            failure = "ما قدرنا نرسل عرضك — جرّب مرة ثانية."
        }
    }
}
