import SwiftUI

/// Charter signing screen (`Hi`): used by `/charter` and as step 2 of `/register`.
/// The hold button unlocks once the reader has scrolled past all seven pledges.
struct CharterSigningView<Steps: View>: View {
    let version: Int
    let month: String
    var header = true
    var error: String?
    /// Bump to reset the hold button after a failed save (web `holdKey`).
    var holdKey = 0
    var onSigned: () -> Void
    @ViewBuilder var steps: () -> Steps

    @State private var read = 0
    @State private var pledgeBottoms: [Int: CGFloat] = [:]
    @State private var viewportBottom: CGFloat = .infinity
    private let total = PledgeList.pledges.count

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if header { AuthHeader().padding(.top, 8).padding(.bottom, 4) }
                    steps()
                    VStack(alignment: .leading, spacing: 8) {
                        AuthTitle(text: "الميثاق")
                        Text(verbatim: "النسخة \(version) · \(Fmt.month(month)) · سبعة عهود، لكل عهد آية")
                            .font(Typo.body(14)).foregroundStyle(Palette.faint).monospacedDigit()
                    }
                    .riseIn(1)
                    AuthLead(text: "أتعهد بصفتي عضوًا في دائرة إنفاق:", size: 17).riseIn(2)
                    VStack(alignment: .leading, spacing: 26) {
                        ForEach(Array(PledgeList.pledges.enumerated()), id: \.offset) { i, p in
                            PledgeRow(ordinal: p.0, text: p.1, ayah: p.2)
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { pledgeBottoms[i] = $0; recount() }
                        }
                    }
                    .riseIn(3)
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { viewportBottom = $0; recount() }

            // Sticky bottom bar.
            VStack(spacing: 8) {
                if let error { Notice(kind: .error, text: error).transition(.move(edge: .bottom).combined(with: .opacity)) }
                HoldToSign(locked: read < total, onConfirm: onSigned).id(holdKey)
                Text(verbatim: "قرأت \(read) من \(total) · ثانية وربع من الضغط")
                    .font(Typo.body(13)).foregroundStyle(Palette.faint).monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: read)
            }
            .padding(.horizontal, 24).padding(.top, 14).padding(.bottom, 10)
            .background(Palette.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Rectangle().fill(Palette.rule).frame(height: 1).opacity(read < total ? 1 : 0) }
            .animation(Motion.spring, value: error)
        }
        .background(Palette.bg.ignoresSafeArea())
    }

    /// A pledge counts as read once its bottom edge has been on screen (monotonic, like the web).
    private func recount() {
        var n = read
        while n < total, let b = pledgeBottoms[n], b <= viewportBottom + 1 { n += 1 }
        if n != read { read = n }
    }
}

/// One pledge: ordinal + «— » + text, then its verse.
struct PledgeRow: View {
    let ordinal: String
    let text: String
    let ayah: Ayah
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            (Text(ordinal).font(Typo.display(20)).foregroundStyle(Palette.emph)
             + Text(verbatim: " — " + text).font(Typo.body(17)).foregroundStyle(Palette.ink))
                .fixedSize(horizontal: false, vertical: true)
            AyahFrame(ayah: ayah)
        }
    }
}

/// `/charter` (`ya`): a signed-in member whose charter is pending. Saves, then waits 900 ms → onboarding.
struct CharterGateView: View {
    @Environment(AppState.self) private var app
    @State private var error: String?
    @State private var holdKey = 0

    var body: some View {
        if let u = app.user {
            CharterSigningView(version: u.charterVersion, month: u.charterMonth, error: error, holdKey: holdKey, onSigned: sign) { EmptyView() }
        }
    }

    private func sign() {
        Task {
            withAnimation { error = nil }
            guard let v = app.user?.charterVersion else { return }
            do {
                let u = try await app.services.auth.acceptCharter(version: v)
                try? await Task.sleep(for: .milliseconds(900))
                app.startOnboarding(u)
            } catch {
                withAnimation { self.error = "ما قدرنا نسجّل قبولك للميثاق — جرّب مرة ثانية." }
                holdKey += 1
            }
        }
    }
}
