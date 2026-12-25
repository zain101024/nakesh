import SwiftUI

struct GalleryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showHelp = false

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        sections(timeline.date)
                    }
                    .padding(.vertical, 16)
                }
                .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "end") ? .bottom : .top)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("نقش")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showHelp = true } label: { Label("طريقة الإضافة", systemImage: "questionmark.circle") }
                }
            }
            .sheet(isPresented: $showHelp) { HelpView() }
        }
    }

    @ViewBuilder
    private func sections(_ now: Date) -> some View {
        let style = model.style
        let place = model.settings.place()
        GallerySection(title: "مواقيت الصلاة", note: "شاشة رئيسية وقفل") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: style, size: size) {
                    PrayerView(date: now, style: style, place: place, size: size)
                }
            }
        }
        GallerySection(title: "التاريخ الهجري", note: "شاشة رئيسية وقفل") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: style, size: size) { HijriView(date: now, style: style, size: size) }
            }
        }
        GallerySection(title: "الساعات", note: "رقمية وعقارب") {
            WidgetPreview(style: style, size: .small) { AnalogClockView(date: now, style: style) }
            WidgetPreview(style: style, size: .medium) { DigitalClockView(date: now, style: style, size: .medium) }
            WidgetPreview(style: style, size: .small) { DigitalClockView(date: now, style: style, size: .small) }
        }
        GallerySection(title: "آيات وأذكار", note: "المس لتغيير النص") {
            ForEach(QuoteCategory.allCases) { category in
                WidgetPreview(style: style, size: .medium) {
                    QuoteView(date: now, style: style, category: category, size: .medium)
                }
            }
        }
        GallerySection(title: "السبحة", note: "كل لمسة تسبيحة") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: style, size: size) { TasbihView(style: style, size: size) }
            }
        }
        GallerySection(title: "تقويم الشهر", note: "يبدأ من السبت") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: style, size: size) { MonthView(date: now, style: style, size: size) }
            }
        }
        GallerySection(title: "تقدّم الوقت", note: "اليوم والشهر والسنة") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: style, size: size) { TimeProgressView(date: now, style: style, size: size) }
            }
        }
        GallerySection(title: "المقاس الكبير", note: "شاشة رئيسية") {
            WidgetPreview(style: style, size: .large) { PrayerView(date: now, style: style, place: place, size: .large) }
            WidgetPreview(style: style, size: .large) { MonthView(date: now, style: style, size: .large) }
            WidgetPreview(style: style, size: .large) { AnalogClockView(date: now, style: style) }
        }
    }
}

struct GallerySection<Content: View>: View {
    let title: String
    let note: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.title3.bold())
                Spacer()
                Text(note).font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) { content() }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
            }
        }
    }
}

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("الشاشة الرئيسية") {
                    Label("اضغط مطولًا على مكان فاضي في الشاشة", systemImage: "1.circle.fill")
                    Label("اختر «تعديل» ثم «إضافة ويدجت»", systemImage: "2.circle.fill")
                    Label("ابحث عن «نقش» واختر الويدجت والمقاس", systemImage: "3.circle.fill")
                }
                Section("شاشة القفل") {
                    Label("اضغط مطولًا على شاشة القفل ثم «تخصيص»", systemImage: "1.circle.fill")
                    Label("المس مكان الويدجز واختر «نقش»", systemImage: "2.circle.fill")
                }
                Section("تغيير ويدجت واحد") {
                    Text("اضغط مطولًا على الويدجت ثم «تعديل الويدجت» لاختيار ثيم أو خط أو مدينة له وحده.")
                }
                Section("المزامنة") {
                    if Store.isShared {
                        Label("إعدادات التطبيق تصل للويدجز", systemImage: "checkmark.circle.fill")
                    } else {
                        Text("طريقة التوقيع الحالية لا تسمح بالمزامنة بين التطبيق والويدجز. اختر الثيم والمدينة من «تعديل الويدجت» مباشرة.")
                    }
                }
            }
            .navigationTitle("طريقة الإضافة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("تم") { dismiss() } } }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}
