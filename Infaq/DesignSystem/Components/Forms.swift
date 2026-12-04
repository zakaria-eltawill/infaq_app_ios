import SwiftUI

/// Textarea (web `Ui`-style field): label 15 semibold, field bg, 12 radius, min 140 tall, max length enforced.
struct InfaqTextArea: View {
    let label: String
    @Binding var text: String
    var placeholder = ""
    var maxLength: Int? = nil
    var helper: String? = nil
    var error: String? = nil
    var minHeight: CGFloat = 140
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !label.isEmpty { Text(label).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink) }
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Palette.faint), axis: .vertical)
                .font(Typo.body(16)).foregroundStyle(Palette.ink)
                .lineLimit(5...)
                .focused($focused)
                .padding(.horizontal, 16).padding(.vertical, 14)
                .frame(minHeight: minHeight, alignment: .top)
                .background(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).fill(Palette.field))
                .overlay(RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                    .strokeBorder(error != nil ? Palette.clay : focused ? Palette.accent : Palette.edge, lineWidth: error != nil || focused ? 2 : 1))
                .animation(Motion.quick, value: focused)
                .onChange(of: text) { _, v in if let m = maxLength, v.count > m { text = String(v.prefix(m)) } }
                .accessibilityLabel(label)
                .accessibilityIdentifier("field.\(label)")
            if let error { Text(error).font(Typo.body(13)).foregroundStyle(Palette.clayInk).transition(.opacity) }
            else if let helper { Text(helper).font(Typo.body(13)).foregroundStyle(Palette.faint) }
        }
        .animation(Motion.quick, value: error)
    }
}

/// Date field: label + compact system picker (≤ today when `upTo` is set).
struct InfaqDateField: View {
    let label: String
    @Binding var date: Date
    var upTo: Date? = .now
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
            HStack {
                DatePicker(label, selection: $date, in: ...(upTo ?? .distantFuture), displayedComponents: .date)
                    .labelsHidden().tint(Palette.accent)
                    .environment(\.locale, Locale(identifier: "ar"))
                Spacer()
            }
            .padding(.horizontal, 16).frame(minHeight: 52)
            .background(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).fill(Palette.field))
            .overlay(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).strokeBorder(Palette.edge, lineWidth: 1))
        }
    }
}

/// Draft hook (`Oc`): fields autosave to this device and survive relaunch.
struct Draft {
    let key: String
    func load(_ field: String) -> String { UserDefaults.standard.string(forKey: "draft:\(key):\(field)") ?? "" }
    func save(_ field: String, _ value: String) { UserDefaults.standard.set(value, forKey: "draft:\(key):\(field)") }
    func discard(_ fields: [String]) { fields.forEach { UserDefaults.standard.removeObject(forKey: "draft:\(key):\($0)") } }
}

/// Inline alert banner (clay wash).
struct InlineAlert: View {
    let text: String
    var body: some View {
        Text(text).font(Typo.body(14)).foregroundStyle(Palette.clayInk)
            .padding(.horizontal, 14).padding(.vertical, 10).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.button, style: .continuous).fill(Palette.clayWash))
            .overlay(RoundedRectangle(cornerRadius: Radius.button, style: .continuous).strokeBorder(Palette.clay, lineWidth: 1))
            .transition(.move(edge: .top).combined(with: .opacity))
    }
}
