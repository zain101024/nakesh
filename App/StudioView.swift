import SwiftUI

struct StudioView: View {
    @EnvironmentObject private var model: AppModel
    @State private var sample = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                preview
                Form {
                    if !Store.isShared {
                        Section {
                            Label("التوقيع الحالي لا يوصل إعداداتك للويدجز، وستعمل بالشكل الأساسي.", systemImage: "exclamationmark.triangle.fill")
                                .font(.footnote)
                        }
                        .glassRows()
                    }
                    Section("الثيم") { themes }.glassRows()
                    Section {
                        Picker("غيّر النص كل", selection: $model.settings.quoteEvery) {
                            ForEach(AppSettings.quoteIntervals, id: \.self) { Text(interval($0)).tag($0) }
                        }
                    } header: {
                        Text("الآيات والأحاديث والأذكار")
                    } footer: {
                        Text("قد يؤخر الآيفون التقليب أحيانًا لتوفير البطارية.")
                    }
                    .glassRows()
                    if model.settings.theme == .custom { customColors.glassRows() }
                    Section("الخط") { fonts }.glassRows()
                    Section("ثيم مختلف لويدجت معين") {
                        ForEach(WidgetKind.allCases) { kind in
                            Picker(kind.title, selection: theme(for: kind)) {
                                ForEach(ThemeChoice.allCases) { Text($0.title).tag($0) }
                            }
                        }
                    }
                    .glassRows()
                    Section("التفاصيل") {
                        Toggle("أرقام عربية (١٢٣)", isOn: $model.settings.arabicDigits)
                        Toggle("نظام ٢٤ ساعة", isOn: $model.settings.use24h)
                    }
                    .glassRows()
                }
            }
            .onBackdrop()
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
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 12)
    }

    private func interval(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "دقيقة"
        case 5: return "٥ دقائق"
        case 15: return "١٥ دقيقة"
        case 30: return "نصف ساعة"
        case 60: return "ساعة"
        default: return "٤ ساعات"
        }
    }

    private var themes: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 14) {
            ForEach(ThemeChoice.selectable) { theme in
                ThemeSwatch(theme: theme, settings: model.settings) { model.settings.theme = theme }
            }
        }
        .padding(.vertical, 8)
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
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(FontChoice.selectable) { font in
                let selected = model.settings.font == font
                Button { model.settings.font = font } label: {
                    VStack(spacing: 2) {
                        Calligraphy("الجُمُعَة", 27, WidgetStyle(settings: model.settings, font: font).onDark, color: .white)
                        Text(font.title).font(.caption2).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selected ? Color.white : Color.white.opacity(0.12), lineWidth: selected ? 2 : 0.7)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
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
            VStack(spacing: 7) {
                ZStack {
                    ThemeBackground(style: WidgetStyle(settings: settings, theme: theme), corner: 16)
                    Text(verbatim: "ن").font(.custom("ScheherazadeNew-Bold", fixedSize: 30)).foregroundStyle(palette.text)
                }
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .stroke(selected ? Color.primary : Color.clear, lineWidth: 2.5).padding(-4)
                }
                .padding(.horizontal, 5)
                Text(theme.title).font(.caption2).foregroundStyle(Color.primary).lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
