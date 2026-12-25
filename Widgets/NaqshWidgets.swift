import AppIntents
import SwiftUI
import WidgetKit

@main
struct NaqshWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerWidget()
        PrayerTableWidget()
        HijriWidget()
        MonthWidget()
        DigitalWidget()
        AnalogWidget()
        QuranWidget()
        MoreWidgets().body
    }
}

struct MoreWidgets: WidgetBundle {
    var body: some Widget {
        HadithWidget()
        AdhkarWidget()
        WisdomWidget()
        TasbihWidget()
        ProgressWidget()
    }
}

// MARK: - Entries and timelines

struct NaqshEntry: TimelineEntry {
    let date: Date
    var style = WidgetStyle()
    var category: QuoteCategory = .quran
}

enum Schedule {
    case minutely, halfHourly, daily, prayer, quotes

    func dates(from now: Date, settings: AppSettings) -> [Date] {
        let cal = Calendar(identifier: .gregorian)
        switch self {
        case .quotes:
            let length = Double(max(1, settings.quoteEvery) * 60)
            let slot = floor(now.timeIntervalSince1970 / length)
            // At most an hour of one-minute turns, or a day of slow ones, per refresh.
            let count = min(60, max(6, Int(86400 / length)))
            return [now] + (1...count).map { Date(timeIntervalSince1970: (slot + Double($0)) * length) }
        case .prayer:
            let place = settings.place()
            var local = cal
            local.timeZone = place.timeZone
            let midnight = local.startOfDay(for: now)
            var dates = [now]
            for offset in 0...1 {
                guard let day = local.date(byAdding: .day, value: offset, to: midnight) else { continue }
                if day > now { dates.append(day) }
                let times = PrayerEngine.times(on: day.addingTimeInterval(12 * 3600), place: place, settings: settings)
                for item in times where item.kind != .sunrise && item.date > now { dates.append(item.date) }
            }
            for i in 1...16 { dates.append(now.addingTimeInterval(Double(i) * 1800)) }
            return dates.sorted()
        case .minutely:
            let start = cal.dateInterval(of: .minute, for: now)?.start ?? now
            return (0..<60).map { start.addingTimeInterval(Double($0) * 60) }
        case .halfHourly:
            return (0..<24).map { now.addingTimeInterval(Double($0) * 1800) }
        case .daily:
            let midnight = cal.startOfDay(for: now)
            return [now] + (1...3).compactMap { cal.date(byAdding: .day, value: $0, to: midnight) }
        }
    }
}

/// Static configurations only: widgets built on AppIntentConfiguration stay frozen on
/// their placeholder when the app is re-signed outside the App Store.
struct NaqshProvider: TimelineProvider {
    let kind: WidgetKind
    var schedule: Schedule = .daily
    var category: QuoteCategory = .quran

    func placeholder(in context: Context) -> NaqshEntry { entry(Date()) }

    func getSnapshot(in context: Context, completion: @escaping (NaqshEntry) -> Void) {
        completion(entry(Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NaqshEntry>) -> Void) {
        let style = WidgetStyle(kind: kind)
        let dates = schedule.dates(from: Date(), settings: style.settings)
        let entries = dates.map { NaqshEntry(date: $0, style: style, category: category) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(_ date: Date) -> NaqshEntry {
        NaqshEntry(date: date, style: WidgetStyle(kind: kind), category: category)
    }
}

// MARK: - Shared chrome

/// The glass rim follows the real corner shape of the widget container.
struct WidgetPane: View {
    let style: WidgetStyle
    var body: some View {
        ZStack {
            ThemeBackground(style: style, corner: 0, rim: false)
            ContainerRelativeShape().strokeBorder(GlassRim.edge, lineWidth: 1)
        }
    }
}

extension WidgetFamily {
    var wsize: WSize {
        switch self {
        case .systemMedium: return .medium
        case .systemLarge: return .large
        default: return .small
        }
    }
    var isAccessory: Bool {
        switch self {
        case .accessoryInline, .accessoryCircular, .accessoryRectangular: return true
        default: return false
        }
    }
}

extension View {
    @ViewBuilder
    private func fitted(_ size: WSize?) -> some View {
        if let size { FittedWidget(size: size) { self } } else { self }
    }

    func naqshWidget(_ style: WidgetStyle, size: WSize?) -> some View {
        fitted(size)
            .environment(\.layoutDirection, .rightToLeft)
            .containerBackground(for: .widget) {
                if size != nil { WidgetPane(style: style) }
            }
    }
}

// MARK: - Prayer

struct PrayerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.prayer.id, provider: NaqshProvider(kind: .prayer, schedule: .prayer)) { entry in
            PrayerWidgetView(entry: entry)
        }
        .configurationDisplayName("مواقيت الصلاة")
        .description("الصلاة القادمة بعدّ تنازلي حي.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct PrayerTableWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.prayerTable.id, provider: NaqshProvider(kind: .prayerTable, schedule: .prayer)) { entry in
            PrayerView(date: entry.date, style: entry.style, place: entry.style.settings.place(), size: .small, table: true)
                .naqshWidget(entry.style, size: .small)
        }
        .configurationDisplayName("جدول الصلاة")
        .description("مواقيت اليوم كلها.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct PrayerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        let place = entry.style.settings.place()
        Group {
            if family.isAccessory {
                accessory(place)
            } else {
                PrayerView(date: entry.date, style: entry.style, place: place, size: family.wsize)
            }
        }
        .naqshWidget(entry.style, size: family.isAccessory ? nil : family.wsize)
    }

    @ViewBuilder
    private func accessory(_ place: Place) -> some View {
        if let m = PrayerEngine.moment(at: entry.date, place: place, settings: entry.style.settings) {
            let time = entry.style.time(m.next.date, zone: place.timeZone)
            switch family {
            case .accessoryInline:
                Label {
                    Text(verbatim: "\(m.next.name) \(time)")
                } icon: {
                    Image(systemName: m.next.kind.symbol)
                }
            case .accessoryCircular:
                ProgressView(timerInterval: m.previous.date...m.next.date, countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    VStack(spacing: 0) {
                        Text(m.next.name).font(entry.style.font(12, bold: true))
                        Text(time).font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                }
                .progressViewStyle(.circular)
            default:
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Image(systemName: m.next.kind.symbol)
                        Text(m.next.name).font(entry.style.font(18, bold: true)).widgetAccentable()
                        Spacer()
                        Text(time).font(entry.style.font(18, bold: true))
                    }
                    Text(timerInterval: m.previous.date...m.next.date, countsDown: true)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .environment(\.locale, entry.style.timerLocale)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
        }
    }
}

// MARK: - Dates

struct HijriWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.hijri.id, provider: NaqshProvider(kind: .hijri)) { entry in
            HijriWidgetView(entry: entry)
        }
        .configurationDisplayName("التاريخ الهجري")
        .description("اليوم والتاريخ الهجري والميلادي.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct HijriWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        let style = entry.style
        let info = DateInfo(entry.date, hijriOffset: style.settings.hijriOffset)
        Group {
            switch family {
            case .accessoryInline:
                Text(verbatim: "\(info.weekday) \(style.digits(info.hijriDay)) \(info.hijriMonth)")
            case .accessoryCircular:
                ZStack {
                    AccessoryWidgetBackground()
                    VStack(spacing: -4) {
                        Text(style.digits(info.hijriDay)).font(style.font(26, bold: true)).widgetAccentable()
                        Text(info.hijriMonth).font(style.font(11))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(4)
                }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 0) {
                    Text(info.weekday).font(style.font(20, bold: true)).widgetAccentable()
                    Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth) \(style.digits(info.hijriYear))").font(style.font(14))
                    Text(verbatim: "\(style.digits(info.gregorianDay)) \(info.gregorianMonth)").font(style.font(13)).foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
            default:
                HijriView(date: entry.date, style: style, size: family.wsize)
            }
        }
        .naqshWidget(style, size: family.isAccessory ? nil : family.wsize)
    }
}

struct MonthWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.month.id, provider: NaqshProvider(kind: .month)) { entry in
            MonthWidgetView(entry: entry)
        }
        .configurationDisplayName("تقويم الشهر")
        .description("شهر كامل يبدأ من السبت.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

struct MonthWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry
    var body: some View {
        MonthView(date: entry.date, style: entry.style, size: family.wsize)
            .naqshWidget(entry.style, size: family.wsize)
    }
}

// MARK: - Clocks

struct DigitalWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.digital.id, provider: NaqshProvider(kind: .digital, schedule: .minutely)) { entry in
            DigitalWidgetView(entry: entry)
        }
        .configurationDisplayName("ساعة رقمية")
        .description("الوقت بالخط العربي.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct DigitalWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry
    var body: some View {
        DigitalClockView(date: entry.date, style: entry.style, size: family.wsize)
            .naqshWidget(entry.style, size: family.wsize)
    }
}

struct AnalogWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry
    var body: some View {
        AnalogClockView(date: entry.date, style: entry.style)
            .naqshWidget(entry.style, size: family.wsize)
    }
}

struct AnalogWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.analog.id, provider: NaqshProvider(kind: .analog, schedule: .minutely)) { entry in
            AnalogWidgetView(entry: entry)
        }
        .configurationDisplayName("ساعة عقارب")
        .description("عقارب هادئة.")
        .supportedFamilies([.systemSmall, .systemLarge])
        .contentMarginsDisabled()
    }
}

// MARK: - Quotes

struct QuranWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.quran.id, provider: NaqshProvider(kind: .quran, schedule: .quotes, category: .quran)) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("آيات قرآنية")
        .description("يتقلب وحده حسب المدة التي تختارها.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct HadithWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.hadith.id, provider: NaqshProvider(kind: .hadith, schedule: .quotes, category: .hadith)) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("أحاديث نبوية")
        .description("يتقلب وحده حسب المدة التي تختارها.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct AdhkarWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.adhkar.id, provider: NaqshProvider(kind: .adhkar, schedule: .quotes, category: .adhkar)) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("أذكار")
        .description("يتقلب وحده حسب المدة التي تختارها.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct WisdomWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.wisdom.id, provider: NaqshProvider(kind: .wisdom, schedule: .quotes, category: .wisdom)) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("حكم وأمثال")
        .description("يتقلب وحده حسب المدة التي تختارها.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

struct QuoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        Group {
            if family.isAccessory {
                Button(intent: NextQuoteIntent(category: entry.category)) {
                    Text(Quotes.current(entry.category, at: entry.date, minutes: entry.style.settings.quoteEvery).text)
                        .font(entry.style.font(18, bold: true))
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)
            } else {
                QuoteView(date: entry.date, style: entry.style, category: entry.category, size: family.wsize)
            }
        }
        .naqshWidget(entry.style, size: family.isAccessory ? nil : family.wsize)
    }
}

// MARK: - Tasbih

struct TasbihWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.tasbih.id, provider: NaqshProvider(kind: .tasbih)) { entry in
            TasbihWidgetView(entry: entry)
        }
        .configurationDisplayName("سبحة")
        .description("كل لمسة تسبيحة.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
        .contentMarginsDisabled()
    }
}

struct TasbihWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        Group {
            if family.isAccessory {
                Button(intent: TasbihTapIntent()) {
                    ZStack {
                        AccessoryWidgetBackground()
                        VStack(spacing: -2) {
                            Image(systemName: "hand.tap.fill").font(.system(size: 11))
                            Text(entry.style.digits(Tasbih.count)).font(entry.style.font(24, bold: true)).widgetAccentable()
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    }
                }
                .buttonStyle(.plain)
            } else {
                TasbihView(style: entry.style, size: family.wsize)
            }
        }
        .naqshWidget(entry.style, size: family.isAccessory ? nil : family.wsize)
    }
}

// MARK: - Progress

struct ProgressWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.progress.id, provider: NaqshProvider(kind: .progress, schedule: .halfHourly)) { entry in
            ProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("تقدّم الوقت")
        .description("ما مضى من اليوم والشهر والسنة.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
        .contentMarginsDisabled()
    }
}

struct ProgressWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        Group {
            if family.isAccessory {
                let year = ProgressItem.all(at: entry.date)[2]
                Gauge(value: year.fraction) {
                    Text("السنة")
                } currentValueLabel: {
                    Text(entry.style.digits(Int(year.fraction * 100)))
                }
                .gaugeStyle(.accessoryCircular)
            } else {
                TimeProgressView(date: entry.date, style: entry.style, size: family.wsize)
            }
        }
        .naqshWidget(entry.style, size: family.isAccessory ? nil : family.wsize)
    }
}
