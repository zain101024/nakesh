import AppIntents
import SwiftUI
import WidgetKit

enum WSize: CaseIterable {
    case small, medium, large
    var frame: CGSize {
        switch self {
        case .small: return CGSize(width: 158, height: 158)
        case .medium: return CGSize(width: 338, height: 158)
        case .large: return CGSize(width: 338, height: 354)
        }
    }
}

/// Lays a widget out at its design size, then scales it to the real frame,
/// so proportions match on every iPhone.
struct FittedWidget<Content: View>: View {
    let size: WSize
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geo in
            let scale = max(0.1, geo.size.width / size.frame.width)
            content()
                .padding(16)
                .frame(width: size.frame.width, height: geo.size.height / scale)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// One line of calligraphy in a predictable box, whatever the font's own line height.
struct Calligraphy: View {
    let text: String
    let size: CGFloat
    let style: WidgetStyle
    var color: Color?

    init(_ text: String, _ size: CGFloat, _ style: WidgetStyle, color: Color? = nil) {
        self.text = text
        self.size = size
        self.style = style
        self.color = color
    }

    var body: some View {
        Text(verbatim: text)
            .font(style.font(size))
            .foregroundStyle(color ?? style.palette.text)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .fixedSize(horizontal: false, vertical: true)
            .frame(height: size * 1.35)
    }
}

// MARK: - Prayer

struct PrayerView: View {
    let date: Date
    let style: WidgetStyle
    let place: Place
    let size: WSize
    var table = false

    var body: some View {
        if let moment = PrayerEngine.moment(at: date, place: place, settings: style.settings) {
            switch size {
            case .small: if table { rows(moment, font: 13) } else { small(moment) }
            case .medium: medium(moment)
            case .large: large(moment)
            }
        } else {
            Text("المواقيت غير متاحة").font(style.ui(15)).foregroundStyle(style.palette.text)
        }
    }

    private func countdown(_ m: PrayerEngine.Moment, _ font: Font) -> some View {
        Text(timerInterval: m.previous.date...m.next.date, countsDown: true)
            .font(font)
            .monospacedDigit()
            .environment(\.locale, style.timerLocale)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private func small(_ m: PrayerEngine.Moment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("الصلاة القادمة").font(style.ui(12)).foregroundStyle(style.palette.soft)
            Calligraphy(m.next.art, 36, style)
            Spacer(minLength: 0)
            Text(style.time(m.next.date, zone: place.timeZone))
                .font(style.ui(34, .semibold)).foregroundStyle(style.palette.fade)
            countdown(m, style.ui(14, .medium)).foregroundStyle(style.palette.accent)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func medium(_ m: PrayerEngine.Moment) -> some View {
        VStack(spacing: 0) {
            header(m, art: 38)
            Spacer(minLength: 6)
            track(m)
        }
    }

    private func header(_ m: PrayerEngine.Moment, art: CGFloat) -> some View {
        HStack(alignment: .center) {
            Calligraphy(m.next.art, art, style)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 1) {
                countdown(m, style.ui(26, .light))
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(style.palette.accent)
                Text(place.name).font(style.ui(12)).foregroundStyle(style.palette.soft)
            }
            .frame(maxWidth: 140, alignment: .trailing)
        }
        .lineLimit(1)
    }

    /// The day as a line: each prayer is a stop on it, filled up to now.
    private func track(_ m: PrayerEngine.Moment) -> some View {
        let stops = m.today.filter { $0.kind != .sunrise }
        let nextIndex = stops.firstIndex { $0.date > date }
        let span = m.next.date.timeIntervalSince(m.previous.date)
        let part = span > 0 ? date.timeIntervalSince(m.previous.date) / span : 0
        let filled: Double = nextIndex.map { $0 == 0 ? 0 : (Double($0 - 1) + part) / 4 } ?? 1
        return VStack(spacing: 5) {
            HStack(spacing: 0) {
                ForEach(stops) { item in
                    Text(style.time(item.date, zone: place.timeZone))
                        .font(style.ui(14, item.kind == m.next.kind ? .bold : .regular))
                        .foregroundStyle(item.kind == m.next.kind ? style.palette.accent : style.palette.soft)
                        .frame(maxWidth: .infinity)
                }
            }
            GeometryReader { geo in
                let column = geo.size.width / 5
                let length = column * 4
                ZStack {
                    ZStack(alignment: .leading) {
                        Capsule().fill(style.palette.faint)
                        Capsule().fill(style.palette.accent).frame(width: length * filled)
                    }
                    .frame(width: length, height: 2.5)
                    HStack(spacing: 0) {
                        ForEach(stops) { item in stop(item, next: item.kind == m.next.kind).frame(width: column) }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(height: 14)
            HStack(spacing: 0) {
                ForEach(stops) { item in
                    Text(item.name)
                        .font(style.ui(12, item.kind == m.next.kind ? .semibold : .regular))
                        .foregroundStyle(item.kind == m.next.kind ? style.palette.text : style.palette.soft)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, -8)
    }

    private func stop(_ item: PrayerTime, next: Bool) -> some View {
        ZStack {
            if next { Circle().fill(style.palette.accent.opacity(0.25)).frame(width: 14, height: 14) }
            Circle().fill(item.date <= date || next ? style.palette.accent : style.palette.dim)
                .frame(width: next ? 8 : 6, height: next ? 8 : 6)
        }
    }

    private func large(_ m: PrayerEngine.Moment) -> some View {
        let info = DateInfo(date, hijriOffset: style.settings.hijriOffset)
        return VStack(spacing: 6) {
            header(m, art: 46)
            Text(verbatim: "\(info.weekday) \(style.digits(info.hijriDay)) \(info.hijriMonth) \(style.digits(info.hijriYear))")
                .font(style.ui(13)).foregroundStyle(style.palette.soft)
                .frame(maxWidth: .infinity, alignment: .leading)
            rows(m, font: 17)
        }
    }

    private func rows(_ m: PrayerEngine.Moment, font: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(m.today) { item in
                let active = item.kind == m.next.kind
                HStack {
                    Text(item.name)
                    Spacer(minLength: 4)
                    Text(style.time(item.date, zone: place.timeZone)).monospacedDigit()
                }
                .font(style.ui(font, active ? .bold : .medium))
                .foregroundStyle(active ? style.palette.accent : style.palette.soft)
                .lineLimit(1)
                .padding(.horizontal, font * 0.6)
                .frame(maxHeight: .infinity)
                .glassPane(style, in: Capsule(), visible: active)
            }
        }
        .padding(.horizontal, size == .small ? -6 : 0)
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Date

struct HijriView: View {
    let date: Date
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let info = DateInfo(date, hijriOffset: style.settings.hijriOffset)
        if size == .small {
            VStack(spacing: 4) {
                Spacer(minLength: 0)
                Calligraphy(info.weekdayArt, 50, style)
                Spacer(minLength: 0)
                Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth) \(style.digits(info.hijriYear))")
                    .font(style.ui(13, .medium)).foregroundStyle(style.palette.accent)
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 18) {
                Text(style.digits(info.hijriDay))
                    .font(style.ui(92, .thin))
                    .foregroundStyle(style.palette.fade)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Rectangle().fill(style.palette.faint).frame(width: 1, height: 84)
                VStack(alignment: .leading, spacing: 2) {
                    Calligraphy(info.hijriMonthArt, 52, style)
                    Text(verbatim: "\(info.weekday) \(style.digits(info.gregorianDay)) \(info.gregorianMonth)")
                        .font(style.ui(14)).foregroundStyle(style.palette.soft)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct MonthView: View {
    /// Clear and tinted home screens flatten colours, so today's mark must not hide its number.
    @Environment(\.widgetRenderingMode) private var mode
    let date: Date
    let style: WidgetStyle
    let size: WSize

    private var cells: [Int?] {
        let cal = Calendar(identifier: .gregorian)
        guard let start = cal.dateInterval(of: .month, for: date)?.start,
              let range = cal.range(of: .day, in: .month, for: date) else { return [] }
        // Saturday first: Saturday is weekday 7.
        let lead = cal.component(.weekday, from: start) % 7
        var result: [Int?] = Array(repeating: nil, count: lead)
        result += range.map { Optional($0) }
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }

    var body: some View {
        let info = DateInfo(date, hijriOffset: style.settings.hijriOffset)
        if size == .medium {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Calligraphy(info.weekdayArt, 27, style)
                    Text(style.digits(info.gregorianDay)).font(style.ui(56, .light)).foregroundStyle(style.palette.fade)
                    Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth)").font(style.ui(12)).foregroundStyle(style.palette.soft)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 92, alignment: .leading)
                grid(info, font: 11)
            }
        } else {
            VStack(spacing: size == .large ? 10 : 4) {
                HStack {
                    if size == .large {
                        Calligraphy(info.gregorianMonth, 36, style)
                    } else {
                        Text(info.gregorianMonth).font(style.ui(13, .semibold)).foregroundStyle(style.palette.text)
                    }
                    Spacer()
                    Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth)")
                        .font(style.ui(size == .large ? 15 : 10)).foregroundStyle(style.palette.soft)
                }
                .lineLimit(1)
                grid(info, font: size == .large ? 17 : 10)
            }
        }
    }

    private func grid(_ info: DateInfo, font: CGFloat) -> some View {
        let all = cells
        let names = ["س", "ح", "ن", "ث", "ر", "خ", "ج"]
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(names[i]).font(style.ui(font * 0.85)).foregroundStyle(style.palette.dim).frame(maxWidth: .infinity)
                }
            }
            ForEach(0..<(all.count / 7), id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        cell(all[week * 7 + i], today: info.gregorianDay, font: font)
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
    }

    private func cell(_ day: Int?, today: Int, font: CGFloat) -> some View {
        let isToday = day == today
        let past = (day ?? 0) < today
        let plain = past ? style.palette.dim : style.palette.text
        return Text(day.map { style.digits($0) } ?? "")
            .font(style.ui(font, isToday ? .bold : .regular))
            .foregroundStyle(isToday && mode == .fullColor ? style.palette.bottom : plain)
            .frame(width: font * 1.8, height: font * 1.8)
            .background(isToday ? style.palette.accent.opacity(mode == .fullColor ? 1 : 0.3) : Color.clear, in: Circle())
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Clocks

struct DigitalClockView: View {
    let date: Date
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let info = DateInfo(date, hijriOffset: style.settings.hijriOffset)
        VStack(spacing: size == .small ? 2 : 0) {
            Text(style.time(date))
                .font(style.ui(size == .small ? 54 : 88, size == .small ? .light : .thin))
                .foregroundStyle(style.palette.fade)
                .environment(\.layoutDirection, .leftToRight)
            if size == .small {
                Calligraphy(info.weekdayArt, 25, style, color: style.palette.accent)
            } else {
                Text(verbatim: "\(info.weekday) \(style.digits(info.gregorianDay)) \(info.gregorianMonth)")
                    .font(style.ui(15)).foregroundStyle(style.palette.soft)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AnalogClockView: View {
    let date: Date
    let style: WidgetStyle

    var body: some View {
        Canvas { context, canvas in
            draw(context, canvas)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func draw(_ context: GraphicsContext, _ canvas: CGSize) {
        let radius = min(canvas.width, canvas.height) / 2 - 1
        let center = CGPoint(x: canvas.width / 2, y: canvas.height / 2)

        func point(_ turn: Double, _ distance: CGFloat) -> CGPoint {
            let a = turn * 2 * .pi - .pi / 2
            return CGPoint(x: center.x + distance * CGFloat(cos(a)), y: center.y + distance * CGFloat(sin(a)))
        }
        func line(_ turn: Double, from a: CGFloat, to b: CGFloat, width: CGFloat, color: Color) {
            var path = Path()
            path.move(to: point(turn, a))
            path.addLine(to: point(turn, b))
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
        }

        for i in 0..<60 {
            let major = i % 5 == 0
            line(Double(i) / 60, from: radius * (major ? 0.91 : 0.96), to: radius,
                 width: major ? 1.8 : 0.8, color: major ? style.palette.text : style.palette.dim)
        }
        for n in [3, 6, 9, 12] {
            let label = Text(style.digits(n)).font(style.ui(radius * 0.22, .medium)).foregroundColor(style.palette.text)
            context.draw(label, at: point(Double(n) / 12, radius * 0.73))
        }

        let c = Calendar(identifier: .gregorian).dateComponents([.hour, .minute], from: date)
        let minute = Double(c.minute ?? 0) / 60
        let hour = (Double((c.hour ?? 0) % 12) + minute) / 12
        line(hour, from: radius * 0.1, to: radius * 0.46, width: radius * 0.07, color: style.palette.text)
        line(minute, from: radius * 0.1, to: radius * 0.76, width: radius * 0.045, color: style.palette.accent)
        let dot = CGRect(x: center.x - radius * 0.05, y: center.y - radius * 0.05, width: radius * 0.1, height: radius * 0.1)
        context.stroke(Path(ellipseIn: dot), with: .color(style.palette.accent), lineWidth: radius * 0.03)
    }
}

// MARK: - Quotes

struct QuoteView: View {
    let date: Date
    let style: WidgetStyle
    let category: QuoteCategory
    let size: WSize

    var body: some View {
        let quote = Quotes.current(category, at: date, minutes: style.settings.quoteEvery)
        VStack(spacing: 6) {
            line(quote)
                .foregroundStyle(style.palette.text)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack {
                Text(quote.source).font(style.ui(12)).foregroundStyle(style.palette.soft)
                Spacer()
                Button(intent: NextQuoteIntent(category: category)) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(style.palette.accent)
                        .frame(width: 26, height: 26)
                        .glassPane(style, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("النص التالي")
            }
            .lineLimit(1)
        }
    }

    private func line(_ quote: Quote) -> Text {
        let body = Text(verbatim: quote.text).font(style.font(textSize))
        guard category == .quran else { return body }
        // The ornate brackets exist in the Quran face but not in every font on offer.
        let mark = Font.custom("AmiriQuran-Regular", size: textSize * 0.8)
        return Text(verbatim: "\u{FD3F}").font(mark).foregroundColor(style.palette.accent)
            + body
            + Text(verbatim: "\u{FD3E}").font(mark).foregroundColor(style.palette.accent)
    }

    private var textSize: CGFloat {
        switch size {
        case .small: return 24
        case .medium: return 32
        case .large: return 46
        }
    }
}

// MARK: - Tasbih

struct TasbihView: View {
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let count = Tasbih.count
        HStack(spacing: 18) {
            Button(intent: TasbihTapIntent()) {
                ring(count)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("تسبيحة")
            if size != .small {
                VStack(alignment: .leading, spacing: 4) {
                    Calligraphy(Tasbih.phrases[Tasbih.phraseIndex], 30, style)
                    Text(verbatim: "اليوم \(style.digits(Tasbih.total(on: Date())))").font(style.ui(13)).foregroundStyle(style.palette.soft)
                    Button(intent: TasbihNextIntent()) {
                        Text("الذكر التالي").font(style.ui(12, .medium)).foregroundStyle(style.palette.accent)
                            .padding(.horizontal, 12).padding(.vertical, 5)
                            .glassPane(style, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func ring(_ count: Int) -> some View {
        let inRound = count == 0 ? 0 : (count - 1) % Tasbih.target + 1
        return ZStack {
            BeadRing(style: style, filled: inRound)
            VStack(spacing: 0) {
                Text(style.digits(count)).font(style.ui(38, .light)).foregroundStyle(style.palette.fade)
                    .lineLimit(1).minimumScaleFactor(0.5)
                if size == .small {
                    Calligraphy(Tasbih.phrases[Tasbih.phraseIndex], 14, style, color: style.palette.soft)
                }
            }
            .padding(20)
        }
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Circle())
    }
}

/// Thirty-three beads, lit clockwise from the top.
struct BeadRing: View {
    let style: WidgetStyle
    let filled: Int

    var body: some View {
        Canvas { context, size in
            let bead = min(size.width, size.height) * 0.052
            let radius = min(size.width, size.height) / 2 - bead
            for i in 0..<Tasbih.target {
                let a = Double(i) / Double(Tasbih.target) * 2 * .pi - .pi / 2
                let x = size.width / 2 + radius * CGFloat(cos(a))
                let y = size.height / 2 + radius * CGFloat(sin(a))
                let lit = i < filled
                let r = lit ? bead / 2 : bead / 2.8
                context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                             with: .color(lit ? style.palette.accent : style.palette.dim))
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Progress

struct ProgressItem: Identifiable {
    let id: String
    let fraction: Double

    static func all(at date: Date) -> [ProgressItem] {
        let cal = Calendar(identifier: .gregorian)
        func value(_ component: Calendar.Component) -> Double {
            guard let interval = cal.dateInterval(of: component, for: date) else { return 0 }
            return date.timeIntervalSince(interval.start) / interval.duration
        }
        return [
            ProgressItem(id: "اليوم", fraction: value(.day)),
            ProgressItem(id: "الشهر", fraction: value(.month)),
            ProgressItem(id: "السنة", fraction: value(.year))
        ]
    }
}

/// Small: the day's hours. Medium: every day of the year, one row a month.
struct TimeProgressView: View {
    let date: Date
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let items = ProgressItem.all(at: date)
        let info = DateInfo(date, hijriOffset: 0)
        let item = size == .small ? items[0] : items[2]
        VStack(spacing: size == .small ? 12 : 8) {
            HStack {
                Text(size == .small ? info.weekday : style.digits(info.gregorianYear)).foregroundStyle(style.palette.soft)
                Spacer()
                Text(style.digits(Int(item.fraction * 100)) + (style.settings.arabicDigits ? "٪" : "%")).foregroundStyle(style.palette.text)
            }
            .font(style.ui(15, .medium))
            Canvas { context, canvas in
                if size == .small { hours(context, canvas) } else { year(context, canvas) }
            }
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    private func dot(_ context: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat, state: Int) {
        if state == 0 {
            let g = r * 3.2
            context.fill(Path(ellipseIn: CGRect(x: x - g, y: y - g, width: g * 2, height: g * 2)),
                         with: .radialGradient(Gradient(colors: [style.palette.accent.opacity(0.5), style.palette.accent.opacity(0)]),
                                               center: CGPoint(x: x, y: y), startRadius: 0, endRadius: g))
        }
        context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                     with: .color(state <= 0 ? style.palette.accent : style.palette.faint))
    }

    // Both grids run right to left.
    private func hours(_ context: GraphicsContext, _ canvas: CGSize) {
        let now = Calendar(identifier: .gregorian).component(.hour, from: date)
        let w = canvas.width / 6, h = canvas.height / 4
        for i in 0..<24 {
            dot(context, canvas.width - w * (CGFloat(i % 6) + 0.5), h * (CGFloat(i / 6) + 0.5), 3.6, state: i - now)
        }
    }

    private func year(_ context: GraphicsContext, _ canvas: CGSize) {
        let cal = Calendar(identifier: .gregorian)
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let w = canvas.width / 31, h = canvas.height / 12
        for month in 1...12 {
            guard let first = cal.date(from: DateComponents(year: c.year, month: month, day: 1)),
                  let days = cal.range(of: .day, in: .month, for: first) else { continue }
            for day in days {
                let order = (month - (c.month ?? 1)) * 40 + day - (c.day ?? 1)
                dot(context, canvas.width - w * (CGFloat(day) - 0.5), h * (CGFloat(month) - 0.5), 1.9, state: order)
            }
        }
    }
}
