import SwiftUI

struct GalleryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showHelp = false

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                ScrollView {
                    VStack(spacing: 30) {
                        sections(timeline.date)
                    }
                    .padding(.vertical, 12)
                }
                .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "end") ? .bottom : .top)
            }
            .onBackdrop()
            .navigationTitle("نقش")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showHelp = true } label: { Label("طريقة الإضافة", systemImage: "questionmark.circle") }
                }
            }
            .sheet(isPresented: $showHelp) { HelpView() }
        }
    }

    private func style(_ kind: WidgetKind) -> WidgetStyle { WidgetStyle(kind: kind, settings: model.settings) }

    private func prayer(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.prayer), size: size) {
            PrayerView(date: now, style: style(.prayer), place: model.settings.place(), size: size)
        }
    }
    private func table(_ now: Date) -> some View {
        WidgetPreview(style: style(.prayerTable), size: .small) {
            PrayerView(date: now, style: style(.prayerTable), place: model.settings.place(), size: .small, table: true)
        }
    }
    private func hijri(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.hijri), size: size) { HijriView(date: now, style: style(.hijri), size: size) }
    }
    private func month(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.month), size: size) { MonthView(date: now, style: style(.month), size: size) }
    }
    private func digital(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.digital), size: size) { DigitalClockView(date: now, style: style(.digital), size: size) }
    }
    private func analog(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.analog), size: size) { AnalogClockView(date: now, style: style(.analog)) }
    }
    private func tasbih(_ size: WSize) -> some View {
        WidgetPreview(style: style(.tasbih), size: size) { TasbihView(style: style(.tasbih), size: size) }
    }
    private func progress(_ now: Date, _ size: WSize) -> some View {
        WidgetPreview(style: style(.progress), size: size) { TimeProgressView(date: now, style: style(.progress), size: size) }
    }
    private func quote(_ now: Date, _ category: QuoteCategory) -> some View {
        let kind = WidgetKind(rawValue: category.rawValue) ?? .quran
        return WidgetPreview(style: style(kind), size: .medium) {
            QuoteView(date: now, style: style(kind), category: category, size: .medium)
        }
    }

    @ViewBuilder
    private func sections(_ now: Date) -> some View {
        GallerySection(title: "الصلاة والتاريخ", note: "شاشة رئيسية وقفل") {
            prayer(now, .medium)
            WidgetPair { prayer(now, .small) } second: { table(now) }
            hijri(now, .medium)
            WidgetPair { hijri(now, .small) } second: { month(now, .small) }
        }
        GallerySection(title: "الساعات", note: "رقمية وعقارب") {
            WidgetPair { analog(now, .small) } second: { digital(now, .small) }
            digital(now, .medium)
        }
        GallerySection(title: "آيات وأحاديث وأذكار", note: "تتقلب وحدها") {
            ForEach(QuoteCategory.allCases) { quote(now, $0) }
        }
        GallerySection(title: "السبحة والوقت", note: "كل لمسة تسبيحة") {
            tasbih(.medium)
            WidgetPair { tasbih(.small) } second: { progress(now, .small) }
            progress(now, .medium)
        }
        GallerySection(title: "تقويم الشهر", note: "يبدأ من السبت") {
            month(now, .medium)
            month(now, .large)
        }
        GallerySection(title: "المقاس الكبير", note: "شاشة رئيسية") {
            prayer(now, .large)
            analog(now, .large)
        }
    }
}

/// Two small widgets fill exactly the width of a medium one.
struct WidgetPair<First: View, Second: View>: View {
    @ViewBuilder let first: () -> First
    @ViewBuilder let second: () -> Second

    var body: some View {
        HStack(spacing: 0) {
            first()
            Spacer(minLength: 0)
            second()
        }
        .frame(width: WSize.medium.frame.width * WidgetPreview<EmptyView>.scale)
    }
}

struct GallerySection<Content: View>: View {
    let title: String
    let note: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 18) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.title3.bold())
                Spacer()
                Text(note).font(.footnote).foregroundStyle(.secondary)
            }
            content()
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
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
