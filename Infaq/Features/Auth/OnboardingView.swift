import SwiftUI

/// `/onboarding` (`va`): four swipeable screens, then home. «تخطَّ» skips to home.
/// Paging is the native page TabView (follows RTL: swipe toward the reading direction for the next screen).
struct OnboardingView: View {
    @Environment(AppState.self) private var app
    @State private var page = 1
    private let total = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 22) {
                AuthHeader().padding(.top, 8).padding(.bottom, 4)
                PagerDots(count: total, index: page - 1)
            }
            .padding(.horizontal, 24)

            TabView(selection: $page) {
                ForEach(1...total, id: \.self) { n in
                    ScrollView {
                        OnboardingPage(step: n, active: page == n)
                            .padding(.horizontal, 24).padding(.top, 22).padding(.bottom, 24)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .scrollIndicators(.hidden)
                    .tag(n)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            VStack(spacing: 12) {
                Button(page == total ? "ابدأ" : "التالي") {
                    if page == total { app.finishOnboarding() } else { withAnimation(Motion.spring) { page += 1 } }
                }
                .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true))
                .accessibilityIdentifier("onboarding.next")
                Button("تخطَّ") { app.finishOnboarding() }
                    .buttonStyle(InfaqButtonStyle(variant: .text))
                    .opacity(page == total ? 0 : 1)
                    .disabled(page == total)
                    .accessibilityHidden(page == total)
            }
            .padding(.horizontal, 24).padding(.top, 16).padding(.bottom, 8)
            .animation(Motion.quick, value: page)
        }
        .background(Palette.bg.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: page)
    }
}

private struct OnboardingPage: View {
    let step: Int
    let active: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            switch step {
            case 1:
                Seal(size: 220, filled: 0).frame(maxWidth: .infinity)
                AuthTitle(text: "الغاية: العمل الصالح")
                AuthLead(text: "لسنا جمعية ولا منصة تبرّعات — نحن عادة عائلية أُعطيت نظامًا. لا نقيس إلا شيئًا واحدًا: حالات اكتملت.", size: 17)
            case 2:
                AuthTitle(text: "قواعدنا الثلاث — من كتاب الله", size: 28)
                VStack(alignment: .leading, spacing: 24) {
                    ForEach(Array(Self.rules.enumerated()), id: \.offset) { i, r in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Text(verbatim: "\(i + 1)").font(Typo.figure(15)).foregroundStyle(Palette.faint)
                                Text(r.0).font(Typo.display(22)).foregroundStyle(Palette.emph)
                            }
                            Text(r.1).font(Typo.body(15)).foregroundStyle(Palette.muted)
                            AyahFrame(ayah: r.2, size: 16)
                        }
                    }
                }
            case 3:
                AuthTitle(text: "رحلة الحالة")
                AuthLead(text: "من أول كلمة يقولها الضامن، إلى آخر حبّة في السنبلة.")
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(Self.journey.enumerated()), id: \.offset) { i, j in
                        JourneyRow(title: j.0, detail: j.1, filled: j.2, delay: 240 + i * 150, active: active)
                    }
                }
            default:
                AuthTitle(text: "آداب الدائرة")
                AuthLead(text: "أربع عادات صغيرة تحفظ ما بيننا.")
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(Self.manners, id: \.0) { m in
                        HStack(alignment: .top, spacing: 14) {
                            Icon(m.2, size: 21).foregroundStyle(Palette.accent)
                                .frame(width: 44, height: 44).background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.chip))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.0).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                                Text(m.1).font(Typo.body(14)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    static let rules: [(String, String, Ayah)] = [
        ("نركّز، فلا نبعثر", "حالة واحدة تكتمل قبل غيرها.", .isra26),
        ("نعطي من الطيّبات", "لا نعطي إلا ما نرضاه لأنفسنا.", .baqara267),
        ("نستر، فلا نمنّ ولا نُحرج", "العطاء مستور، والكرامة فوق كل شيء.", .baqara262),
    ]
    static let journey: [(String, String, Double)] = [
        ("ضامن يعرف أهلها يطرحها", "واحد منا يحمل أمانتها من أولها لآخرها.", 0),
        ("اللجنة تراجع بسرّية", "تفاصيل أهلها لا يراها إلا اللجنة.", 0),
        ("تصبح حالة التركيز", "حالة واحدة تملك الشاشة.", 2),
        ("جمعنا يملأ السنبلة حبّةً حبّة", "كل مساهمة حبّة، حتى تكتمل السبع.", 5),
        ("يوصلها الضامن ويوثّق", "ثم نفتح غيرها.", 7),
    ]
    static let manners: [(String, String, String)] = [
        ("ما تراه هنا أمانة", "لا لقطات شاشة تُشارك، ولا أسماء تُذكر خارج الدائرة.", "lock"),
        ("الضامن هو طريقك", "لترتيب التسليم تواصل معه وحده — لا مع أهل الحالة.", "phone"),
        ("إن عرفتَ أهل حالة، استرهم", "لا تسأل، ولا تلمّح. الستر جزء من العطاء.", "eye-off"),
        ("نذكّر ولا نُلحّ", "تذكير واحد هادئ كل شهر. لا شيء أكثر.", "bell"),
    ]
}

/// A journey row whose sunbula grows in after a staggered delay once its page is on screen.
private struct JourneyRow: View {
    let title: String
    let detail: String
    let filled: Double
    let delay: Int
    let active: Bool
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                if shown { Sunbula(filled: filled, width: 40, grow: !reduce).transition(.opacity) }
            }
            .frame(width: 40, height: 42)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.body(14)).foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
        .task(id: active) {
            guard active, !shown else { return }
            if !reduce { try? await Task.sleep(for: .milliseconds(delay)) }
            withAnimation(.easeOut(duration: 0.3)) { shown = true }
        }
    }
}
