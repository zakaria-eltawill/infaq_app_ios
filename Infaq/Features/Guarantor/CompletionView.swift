import SwiftUI

struct CeremonyRoute: Identifiable, Equatable { let id: String }

/// `/cases/:id/complete` (`Ju`) — completion ceremony on surface-green, no shell. SCREENS.md §23.
struct CompletionView: View {
    let id: String
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduce
    @State private var c: CaseItem?
    @State private var failed = false
    @State private var revealed = false
    @State private var celebrate = 0

    var body: some View {
        ZStack {
            Palette.Green.completionBg.ignoresSafeArea()
            if let c {
                ScrollView {
                    VStack(spacing: 28) {
                        Seal(size: 236, filled: 7, grow: true, label: "السنبلة مكتملة: 7 من 7 حبّات")
                            .padding(.top, 40)
                        VStack(spacing: 28) {
                            VStack(spacing: 12) {
                                Text("اكتملت الحالة").font(Typo.body(15)).foregroundStyle(Palette.Green.muted)
                                Text("بفضل الله ثم بوحدتكم").font(Typo.display(38, .medium)).foregroundStyle(Palette.Green.ink)
                                    .multilineTextAlignment(.center)
                                Text(verbatim: "\(c.title). وصلت الأمانة لأهلها، وكتب الضامن ما تغيّر.")
                                    .font(Typo.body(16)).foregroundStyle(Palette.Green.muted).multilineTextAlignment(.center)
                            }
                            HStack(alignment: .top, spacing: 28) {
                                if let m = c.monthsActive { stat("المدّة", Plural.w(m, Plural.month)) }
                                stat("ساهم", Plural.w(c.contributorsCount, Plural.member))
                                if let ref = c.deliveryReferenceCode { stat("مرجع الإثبات", ref) }
                            }
                            AyahFrame(ayah: .baqara261, size: 18)
                            VStack(spacing: 12) {
                                Button(c.outcomeStory != nil ? "اقرأ القصة" : "إلى الأرشيف") {
                                    dismiss(); app.select(.cases); app.casesTab = .done
                                }
                                .buttonStyle(FloatingActionStyle(tint: Palette.Green.ink, ink: Palette.Green.completionBg))
                                Button("العودة للرئيسية") { dismiss(); app.select(.home) }
                                    .buttonStyle(InfaqButtonStyle(variant: .secondary, size: .lg, fullWidth: true))
                            }
                        }
                        .opacity(revealed ? 1 : 0)
                        .offset(y: revealed ? 0 : 12)
                    }
                    .padding(.horizontal, 24).padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .task {
                    // Grains grow first (7 × 120 ms), then the words rise in (web: 900 ms delay, rise-in).
                    try? await Task.sleep(for: .milliseconds(reduce ? 0 : 900))
                    withAnimation(Motion.riseIn) { revealed = true }
                    celebrate += 1
                }
            } else if failed {
                VStack(spacing: 16) {
                    Text("لم تصلنا الصفحة.").font(Typo.body(16)).foregroundStyle(Palette.Green.ink)
                    Button("جرّب مرة ثانية") { Task { await load() } }.buttonStyle(InfaqButtonStyle(variant: .secondary))
                }
            } else {
                ProgressView().tint(Palette.Green.ink).accessibilityLabel("نفتح الصفحة")
            }
        }
        .environment(\.onGreenSurface, true)
        .environment(\.colorScheme, .dark)   // surface-green is the same in both themes; controls read light-on-dark
        .sensoryFeedback(.success, trigger: celebrate)
        .task { await load() }
    }

    private func load() async {
        failed = false
        do {
            let x = try await app.services.cases.caseDetail(id: id)
            if x.status != .closed { dismiss(); app.select(.home); return }   // not CLOSED → /home
            c = x
        } catch { failed = true }
    }

    private func stat(_ k: String, _ v: String) -> some View {
        VStack(spacing: 4) {
            Text(k).font(Typo.body(13)).foregroundStyle(Palette.Green.faint)
            Text(v).font(Typo.figure(17, .medium)).foregroundStyle(Palette.Green.ink).lineLimit(1).fixedSize()
        }
    }
}
