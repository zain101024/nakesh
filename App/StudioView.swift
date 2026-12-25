import SwiftUI

struct StudioView: View {
    @EnvironmentObject private var model: AppModel
    @State private var sample = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                preview
                Form {
                    Section("الثيم") { themes }
                    if model.settings.theme == .custom { customColors }
                    Section("الخط") { fonts }
                    Section("ثيم مختلف لويدجت معين") {
                        ForEach(WidgetKind.allCases) { kind in
                            Picker(kind.title, selection: theme(for: kind)) {
                                ForEach(ThemeChoice.allCases) { Text($0.title).tag($0) }
                            }
                        }
                    }
                    Section("التفاصيل") {
                        Toggle("زخرفة النجمة في الخلفية", isOn: $model.settings.pattern)
                        Toggle("أرقام عربية (١٢٣)", isOn: $model.settings.arabicDigits)
                        Toggle("نظام ٢٤ ساعة", isOn: $model.settings.use24h)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("الاستوديو")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var preview: some View {
        let style = model.style
        let now = Date()
        return VStack(spacing: 10) {
            WidgetPreview(style: style, size: .medium) {
                switch sample {
                case 1: HijriView(date: now, style: style, size: .medium)
                case 2: DigitalClockView(date: now, style: style, size: .medium)
                case 3: QuoteView(date: now, style: style, category: .quran, size: .medium)
                default: PrayerView(date: now, style: style, place: model.settings.place(), size: .medium)
                }
            }
            Picker("المعاينة", selection: $sample) {
                Text("الصلاة").tag(0)
                Text("التاريخ").tag(1)
                Text("الساعة").tag(2)
                Text("آية").tag(3)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 12)
    }

    private var themes: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(ThemeChoice.selectable) { theme in
                    ThemeSwatch(theme: theme, settings: model.settings) { model.settings.theme = theme }
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 6)
        }
    }

    private var customColors: some View {
        Section("ألواني") {
            ColorPicker("أعلى الخلفية", selection: color(\.customTop), supportsOpacity: false)
            ColorPicker("أسفل الخلفية", selection: color(\.customBottom), supportsOpacity: false)
            ColorPicker("النص", selection: color(\.customText), supportsOpacity: false)
            ColorPicker("اللون المميز", selection: color(\.customAccent), supportsOpacity: false)
        }
    }

    private var fonts: some View {
        ForEach(FontChoice.selectable) { font in
            Button { model.settings.font = font } label: {
                HStack {
                    Text(font.title).font(WidgetStyle(settings: model.settings, font: font).font(20))
                    Spacer()
                    if model.settings.font == font { Image(systemName: "checkmark").foregroundStyle(Theme.brand) }
                }
                .foregroundStyle(Color.primary)
            }
        }
    }

    private func theme(for kind: WidgetKind) -> Binding<ThemeChoice> {
        Binding(
            get: { model.settings.widgetThemes?[kind.rawValue] ?? .app },
            set: { choice in
                var all = model.settings.widgetThemes ?? [:]
                all[kind.rawValue] = choice == .app ? nil : choice
                model.settings.widgetThemes = all
            }
        )
    }

    private func color(_ path: WritableKeyPath<AppSettings, UInt32>) -> Binding<Color> {
        Binding(
            get: { Color(hex: model.settings[keyPath: path]) },
            set: { model.settings[keyPath: path] = $0.hex }
        )
    }
}

struct ThemeSwatch: View {
    let theme: ThemeChoice
    let settings: AppSettings
    let action: () -> Void

    var body: some View {
        let palette = Palette.resolve(theme, settings)
        let selected = settings.theme == theme
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [palette.top, palette.bottom], startPoint: .top, endPoint: .bottom))
                    StarShape().stroke(palette.accent, lineWidth: 2).padding(16)
                }
                .frame(width: 64, height: 64)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(selected ? Theme.brand : Color.clear, lineWidth: 3).padding(-4)
                )
                Text(theme.title).font(.caption).foregroundStyle(Color.primary).lineLimit(1)
            }
            .padding(.top, 4)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
