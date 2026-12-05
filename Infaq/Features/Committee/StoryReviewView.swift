import SwiftUI

/// `/committee/cases/:id/story` (`du`/`uu`): the committee reads a guarantor's impact story once,
/// removes anything that identifies the family, and publishes it to the archive.
struct StoryReviewView: View {
    let id: String
    @Environment(AppState.self) private var app
    private enum Failure { case missing, error }
    @State private var review: OutcomeStory?
    @State private var failure: Failure?
    @State private var published = false

    var body: some View {
        Group {
            if let review, !published {
                StoryForm(review: review, userId: app.user?.id ?? "") { withAnimation(Motion.spring) { published = true } }
            } else {
                Page(title: "قصة الأثر", hideTabs: published) {
                    if published, let review {
                        StoryPublished(caseId: review.c.id)
                    } else if failure == .missing {
                        EmptyStateCard(heading: "لا قصة لهذه الحالة بعد", message: "تظهر هنا حين يرسل الضامن تقرير الأثر.", actionTitle: "إلى اللجنة") {
                            app.paths[app.tab] = []
                        }
                    } else if failure == .error {
                        EmptyStateCard(heading: "لم تصلنا القصة", message: "تأكّد من اتصالك، ثم جرّب مرة ثانية.", actionTitle: "جرّب مرة ثانية") {
                            Task { await load() }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 16) { Skeleton(height: 160, radius: Radius.card); Skeleton(height: 240, radius: Radius.card) }
                            .accessibilityElement().accessibilityLabel("نفتح القصة")
                    }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        failure = nil
        do { review = try await app.services.committee.story(caseId: id) }
        catch let e as ServiceError where e.status == 404 || e.status == 400 { failure = .missing }
        catch { failure = .error }
    }
}

private struct StoryForm: View {
    let review: OutcomeStory
    let onPublished: () -> Void
    @Environment(AppState.self) private var app
    private let key: String
    @State private var story: String
    @State private var attempted = false
    @State private var sending = false
    @State private var error: String?

    init(review: OutcomeStory, userId: String, onPublished: @escaping () -> Void) {
        self.review = review; self.onPublished = onPublished
        key = "story:\(userId):\(review.c.id)"
        _story = State(initialValue: Draft(key: key).load("story").nilIfEmpty ?? review.publishedStory ?? review.notes)
    }

    private var trimmed: String { story.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var tooShort: Bool { trimmed.count < 10 }
    private var unchanged: Bool { review.publishedStory != nil && trimmed == review.publishedStory }
    static let rules = ["لا اسم، ولا اسم عائلة أو شارع أو مدرسة.", "لا مبلغ، ولا ما يُقدَّر به المبلغ.",
                        "لا تفصيل يعرف به الجار أو القريب من هم.", "الأثر كما كتبه الضامن: نحذف ما يكشف، ولا نزيد."]

    var body: some View {
        Page(title: "قصة الأثر", note: "تُقرأ مرة قبل أن تقرأها الدائرة كلها.", hideTabs: true) {
            HStack(spacing: 12) {
                Chip(review.publishedStory != nil ? "منشورة" : "بانتظار النشر", tone: review.publishedStory != nil ? .tint : .quiet)
                Text(review.c.title).font(Typo.body(15)).foregroundStyle(Palette.muted).lineLimit(2)
            }
            VStack(alignment: .leading, spacing: 10) {
                Text("ما كتبه الضامن").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Text(review.notes).font(Typo.body(16)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                Text(verbatim: "\(review.guarantorName) · \(Fmt.dayMonth(review.filedAt)) · يبقى عند اللجنة كما هو")
                    .font(Typo.body(13)).foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.panel))

            if review.viewerCanPublish {
                VStack(alignment: .leading, spacing: 6) {
                    InfaqTextArea(label: "ما تقرؤه الدائرة", text: Binding(get: { story }, set: { story = String($0.prefix(3000)); Draft(key: key).save("story", story) }),
                                  maxLength: 3000, helper: "احذف ما يكشف أهل الحالة. إن كان النص سليمًا، انشره كما هو.",
                                  error: attempted && tooShort ? "اكتب سطرًا على الأقل." : nil)
                    if story != review.notes {
                        Button("أعد نص الضامن") { story = review.notes; Draft(key: key).discard(["story"]) }
                            .buttonStyle(InfaqButtonStyle(variant: .text))
                            .transition(.opacity)
                    }
                }
                if let error { InlineAlert(text: error) }
                VStack(spacing: 10) {
                    Button(review.publishedStory != nil ? "انشر التعديل" : "انشر القصة") { Task { await publish() } }
                        .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: sending))
                        .disabled(unchanged)
                        .accessibilityIdentifier("story.publish")
                    Text(unchanged ? "منشورة بهذا النص. عدّله لتنشره من جديد." : "تظهر فورًا لكل الأعضاء، ويبقى من نشرها ومتى في سجل التدقيق.")
                        .font(Typo.body(13)).foregroundStyle(Palette.faint).multilineTextAlignment(.center).frame(maxWidth: .infinity)
                }
            } else {
                Text(verbatim: (review.publishedStory.map { "المنشور الآن: «\($0)». " } ?? "") + "أنت ضامن هذه الحالة، فينشر قصتها عضو آخر في اللجنة.")
                    .font(Typo.body(15)).foregroundStyle(Palette.muted)
                    .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
            }

            // Context (below on phone): the four checks, then the archive preview.
            VStack(alignment: .leading, spacing: 14) {
                Text("قبل أن تنشر").font(Typo.display(19)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader)
                ForEach(Self.rules, id: \.self) { r in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Icon("check", size: 15).foregroundStyle(Palette.accent)
                        Text(r).font(Typo.body(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
            .padding(.top, 8)
            VStack(alignment: .leading, spacing: 12) {
                Text("هكذا تظهر في المكتملة").font(Typo.body(14)).foregroundStyle(Palette.faint)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(Fmt.month(DoneCard.ym(review.filedAt))).font(Typo.body(13)).foregroundStyle(Palette.faint)
                        Spacer()
                        Chip("مكتملة", tone: .gold)
                    }
                    Text(review.c.title).font(Typo.display(21)).foregroundStyle(Palette.ink)
                    Text(trimmed).font(Typo.body(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20).padding(.vertical, 18).frame(maxWidth: .infinity, alignment: .leading).card()
            }
            .accessibilityElement(children: .contain).accessibilityLabel("معاينة")
        }
        .animation(Motion.spring, value: error)
        .animation(Motion.quick, value: story == review.notes)
    }

    private func publish() async {
        attempted = true
        guard !tooShort, !sending, !unchanged else { return }
        UIApplication.shared.endEditing()
        sending = true; error = nil
        do {
            try await app.services.committee.publishStory(caseId: review.c.id, text: trimmed)
            Draft(key: key).discard(["story"])
            sending = false
            onPublished()
        } catch let e as ServiceError where e.status == 403 {
            error = "لا تنشر قصة حالة أنت ضامنها. ينشرها عضو آخر في اللجنة."
        } catch let e as ServiceError where e.offline {
            error = "لست متصلًا الآن. تعديلك محفوظ على هذا الجهاز."
        } catch {
            self.error = "ما قدرنا ننشر القصة — جرّب مرة ثانية. تعديلك محفوظ على هذا الجهاز."
        }
        sending = false
    }
}

/// Published (`du` status).
private struct StoryPublished: View {
    let caseId: String
    @Environment(AppState.self) private var app
    @State private var arrived = false
    var body: some View {
        VStack(spacing: 16) {
            Icon("check", size: 26).foregroundStyle(Palette.chipInk)
                .frame(width: 56, height: 56).background(Circle().fill(Palette.chip)).riseIn(0)
            Text("نُشرت القصة").font(Typo.display(26)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader).riseIn(1)
            Text("يقرؤها الآن كل عضو في المكتملة. إن لاحظت شيئًا بعد النشر، افتحها وعدّلها.")
                .font(Typo.body(16)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).riseIn(2)
            VStack(spacing: 12) {
                Button("اقرأها كما تظهر") {
                    var p = app.paths[app.tab] ?? []
                    if !p.isEmpty { p.removeLast() }
                    p.append(.caseDetail(caseId)); app.paths[app.tab] = p
                }
                .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true))
                .accessibilityIdentifier("story.read")
                Button("إلى اللجنة") { app.paths[app.tab] = [] }
                    .buttonStyle(InfaqButtonStyle(variant: .secondary, size: .lg, fullWidth: true))
            }
            .padding(.top, 8).riseIn(3)
        }
        .frame(maxWidth: .infinity).padding(.top, 40)
        .sensoryFeedback(.success, trigger: arrived)
        .onAppear { arrived = true }
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
