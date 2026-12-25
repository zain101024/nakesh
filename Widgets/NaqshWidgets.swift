import AppIntents
import SwiftUI
import WidgetKit

@main
struct NaqshWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerWidget()
        HijriWidget()
        MonthWidget()
        DigitalWidget()
        AnalogWidget()
        QuoteWidget()
        TasbihWidget()
        ProgressWidget()
    }
}

// MARK: - Per-widget options

struct StyleIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "الشكل"
    @Parameter(title: "الثيم", default: .app) var theme: ThemeChoice
    @Parameter(title: "الخط", default: .app) var font: FontChoice
}

struct PrayerIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "المواقيت"
    @Parameter(title: "المدينة", default: .app) var city: CityChoice
    @Parameter(title: "الثيم", default: .app) var theme: ThemeChoice
    @Parameter(title: "الخط", default: .app) var font: FontChoice
}

struct QuoteIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "النصوص"
    @Parameter(title: "المحتوى", default: .quran) var category: QuoteCategory
    @Parameter(title: "الثيم", default: .app) var theme: ThemeChoice
    @Parameter(title: "الخط", default: .app) var font: FontChoice
}

// MARK: - Entries and timelines

struct NaqshEntry: TimelineEntry {
    let date: Date
    var style = WidgetStyle()
    var city: CityChoice = .app
    var category: QuoteCategory = .quran
}

enum Schedule {
    case minutely, halfHourly, daily, once

    func dates(from now: Date) -> [Date] {
        let cal = Calendar(identifier: .gregorian)
        switch self {
        case .once:
            return [now]
        case .minutely:
            let start = cal.dateInterval(of: .minute, for: now)?.start ?? now
            return (0..<120).map { start.addingTimeInterval(Double($0) * 60) }
        case .halfHourly:
            return (0..<24).map { now.addingTimeInterval(Double($0) * 1800) }
        case .daily:
            let midnight = cal.startOfDay(for: now)
            return [now] + (1...3).compactMap { cal.date(byAdding: .day, value: $0, to: midnight) }
        }
    }
}

struct StyleProvider: AppIntentTimelineProvider {
    let schedule: Schedule

    func placeholder(in context: Context) -> NaqshEntry { NaqshEntry(date: Date()) }

    func snapshot(for configuration: StyleIntent, in context: Context) async -> NaqshEntry {
        entry(Date(), configuration)
    }

    func timeline(for configuration: StyleIntent, in context: Context) async -> Timeline<NaqshEntry> {
        let entries = schedule.dates(from: Date()).map { entry($0, configuration) }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func entry(_ date: Date, _ c: StyleIntent) -> NaqshEntry {
        NaqshEntry(date: date, style: WidgetStyle(theme: c.theme, font: c.font))
    }
}

struct PrayerProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> NaqshEntry { NaqshEntry(date: Date()) }

    func snapshot(for configuration: PrayerIntent, in context: Context) async -> NaqshEntry {
        entry(Date(), configuration)
    }

    func timeline(for configuration: PrayerIntent, in context: Context) async -> Timeline<NaqshEntry> {
        let now = Date()
        let settings = AppSettings.load()
        let place = settings.place(for: configuration.city)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = place.timeZone
        let midnight = cal.startOfDay(for: now)
        var dates = [now]
        for offset in 0...1 {
            guard let day = cal.date(byAdding: .day, value: offset, to: midnight) else { continue }
            if day > now { dates.append(day) }
            let noon = day.addingTimeInterval(12 * 3600)
            let times = PrayerEngine.times(on: noon, place: place, settings: settings)
            dates += times.filter { $0.kind != .sunrise && $0.date > now }.map(\.date)
        }
        dates.sort()
        return Timeline(entries: dates.map { entry($0, configuration) }, policy: .atEnd)
    }

    private func entry(_ date: Date, _ c: PrayerIntent) -> NaqshEntry {
        NaqshEntry(date: date, style: WidgetStyle(theme: c.theme, font: c.font), city: c.city)
    }
}

struct QuoteProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> NaqshEntry { NaqshEntry(date: Date()) }

    func snapshot(for configuration: QuoteIntent, in context: Context) async -> NaqshEntry {
        entry(Date(), configuration)
    }

    func timeline(for configuration: QuoteIntent, in context: Context) async -> Timeline<NaqshEntry> {
        let now = Date()
        let slot = floor(now.timeIntervalSince1970 / 14400)
        var dates = [now]
        for i in 1...6 {
            dates.append(Date(timeIntervalSince1970: (slot + Double(i)) * 14400))
        }
        return Timeline(entries: dates.map { entry($0, configuration) }, policy: .atEnd)
    }

    private func entry(_ date: Date, _ c: QuoteIntent) -> NaqshEntry {
        NaqshEntry(date: date, style: WidgetStyle(theme: c.theme, font: c.font), category: c.category)
    }
}

// MARK: - Shared chrome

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
    func naqshWidget(_ style: WidgetStyle, accessory: Bool) -> some View {
        self
            .environment(\.layoutDirection, .rightToLeft)
            .containerBackground(for: .widget) {
                if !accessory { ThemeBackground(style: style) }
            }
    }
}

// MARK: - Prayer

struct PrayerWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "prayer", intent: PrayerIntent.self, provider: PrayerProvider()) { entry in
            PrayerWidgetView(entry: entry)
        }
        .configurationDisplayName("مواقيت الصلاة")
        .description("الصلاة القادمة بعدّ تنازلي حي.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

struct PrayerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        let place = entry.style.settings.place(for: entry.city)
        Group {
            if family.isAccessory {
                accessory(place)
            } else {
                PrayerView(date: entry.date, style: entry.style, place: place, size: family.wsize)
            }
        }
        .naqshWidget(entry.style, accessory: family.isAccessory)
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
        AppIntentConfiguration(kind: "hijri", intent: StyleIntent.self, provider: StyleProvider(schedule: .daily)) { entry in
            HijriWidgetView(entry: entry)
        }
        .configurationDisplayName("التاريخ الهجري")
        .description("اليوم والتاريخ الهجري والميلادي.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryCircular, .accessoryRectangular])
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
        .naqshWidget(style, accessory: family.isAccessory)
    }
}

struct MonthWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "month", intent: StyleIntent.self, provider: StyleProvider(schedule: .daily)) { entry in
            MonthWidgetView(entry: entry)
        }
        .configurationDisplayName("تقويم الشهر")
        .description("شهر كامل يبدأ من السبت.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct MonthWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry
    var body: some View {
        MonthView(date: entry.date, style: entry.style, size: family.wsize)
            .naqshWidget(entry.style, accessory: false)
    }
}

// MARK: - Clocks

struct DigitalWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "digital", intent: StyleIntent.self, provider: StyleProvider(schedule: .minutely)) { entry in
            DigitalWidgetView(entry: entry)
        }
        .configurationDisplayName("ساعة رقمية")
        .description("الوقت بالخط العربي.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct DigitalWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry
    var body: some View {
        DigitalClockView(date: entry.date, style: entry.style, size: family.wsize)
            .naqshWidget(entry.style, accessory: false)
    }
}

struct AnalogWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "analog", intent: StyleIntent.self, provider: StyleProvider(schedule: .minutely)) { entry in
            AnalogClockView(date: entry.date, style: entry.style)
                .naqshWidget(entry.style, accessory: false)
        }
        .configurationDisplayName("ساعة عقارب")
        .description("ساعة بأرقام عربية ونجمة ثمانية.")
        .supportedFamilies([.systemSmall, .systemLarge])
    }
}

// MARK: - Quotes

struct QuoteWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "quote", intent: QuoteIntent.self, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("آيات وأذكار")
        .description("المس الزر لتغيير النص.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}

struct QuoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NaqshEntry

    var body: some View {
        Group {
            if family.isAccessory {
                Button(intent: NextQuoteIntent(category: entry.category)) {
                    Text(Quotes.current(entry.category, at: entry.date).text)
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
        .naqshWidget(entry.style, accessory: family.isAccessory)
    }
}

// MARK: - Tasbih

struct TasbihWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "tasbih", intent: StyleIntent.self, provider: StyleProvider(schedule: .daily)) { entry in
            TasbihWidgetView(entry: entry)
        }
        .configurationDisplayName("سبحة")
        .description("كل لمسة تسبيحة.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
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
        .naqshWidget(entry.style, accessory: family.isAccessory)
    }
}

// MARK: - Progress

struct ProgressWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "progress", intent: StyleIntent.self, provider: StyleProvider(schedule: .halfHourly)) { entry in
            ProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("تقدّم الوقت")
        .description("ما مضى من اليوم والشهر والسنة.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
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
        .naqshWidget(entry.style, accessory: family.isAccessory)
    }
}
