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
        let settings = model.settings
        let place = model.settings.place()
        GallerySection(title: "مواقيت الصلاة", note: "شاشة رئيسية وقفل") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: WidgetStyle(kind: .prayer, settings: settings), size: size) {
                    PrayerView(date: now, style: WidgetStyle(kind: .prayer, settings: settings), place: place, size: size)
                }
            }
        }
        GallerySection(title: "التاريخ الهجري", note: "شاشة رئيسية وقفل") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: WidgetStyle(kind: .hijri, settings: settings), size: size) { HijriView(date: now, style: WidgetStyle(kind: .hijri, settings: settings), size: size) }
            }
        }
        GallerySection(title: "الساعات", note: "رقمية وعقارب") {
            WidgetPreview(style: WidgetStyle(kind: .analog, settings: settings), size: .small) { AnalogClockView(date: now, style: WidgetStyle(kind: .analog, settings: settings)) }
            WidgetPreview(style: WidgetStyle(kind: .digital, settings: settings), size: .medium) { DigitalClockView(date: now, style: WidgetStyle(kind: .digital, settings: settings), size: .medium) }
            WidgetPreview(style: WidgetStyle(kind: .digital, settings: settings), size: .small) { DigitalClockView(date: now, style: WidgetStyle(kind: .digital, settings: settings), size: .small) }
        }
        GallerySection(title: "آيات وأذكار", note: "المس لتغيير النص") {
            ForEach(QuoteCategory.allCases) { category in
                WidgetPreview(style: WidgetStyle(kind: WidgetKind(rawValue: category.rawValue) ?? .quran, settings: settings), size: .medium) {
                    QuoteView(date: now, style: WidgetStyle(kind: WidgetKind(rawValue: category.rawValue) ?? .quran, settings: settings), category: category, size: .medium)
                }
            }
        }
        GallerySection(title: "السبحة", note: "كل لمسة تسبيحة") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: WidgetStyle(kind: .tasbih, settings: settings), size: size) { TasbihView(style: WidgetStyle(kind: .tasbih, settings: settings), size: size) }
            }
        }
        GallerySection(title: "تقويم الشهر", note: "يبدأ من السبت") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: WidgetStyle(kind: .month, settings: settings), size: size) { MonthView(date: now, style: WidgetStyle(kind: .month, settings: settings), size: size) }
            }
        }
        GallerySection(title: "تقدّم الوقت", note: "اليوم والشهر والسنة") {
            ForEach([WSize.small, .medium], id: \.self) { size in
                WidgetPreview(style: WidgetStyle(kind: .progress, settings: settings), size: size) { TimeProgressView(date: now, style: WidgetStyle(kind: .progress, settings: settings), size: size) }
            }
        }
        GallerySection(title: "المقاس الكبير", note: "شاشة رئيسية") {
            WidgetPreview(style: WidgetStyle(kind: .prayer, settings: settings), size: .large) { PrayerView(date: now, style: WidgetStyle(kind: .prayer, settings: settings), place: place, size: .large) }
            WidgetPreview(style: WidgetStyle(kind: .month, settings: settings), size: .large) { MonthView(date: now, style: WidgetStyle(kind: .month, settings: settings), size: .large) }
            WidgetPreview(style: WidgetStyle(kind: .analog, settings: settings), size: .large) { AnalogClockView(date: now, style: WidgetStyle(kind: .analog, settings: settings)) }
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
                    Text("من صفحة الاستوديو، اختر «ثيم مختلف لويدجت معين».")
                }
                Section("المزامنة") {
                    if Store.isShared {
                        Label("إعدادات التطبيق تصل للويدجز", systemImage: "checkmark.circle.fill")
                    } else {
                        Label("التوقيع الحالي لا يسمح بالمزامنة", systemImage: "exclamationmark.triangle.fill")
                        Text("الويدجز ستعمل بالشكل الأساسي ومواقيت القاهرة. لتصل إليها إعداداتك، وقّع التطبيق بشهادة تدعم App Groups.")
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
