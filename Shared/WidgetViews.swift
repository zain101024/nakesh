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
                .padding(14)
                .frame(width: size.frame.width, height: geo.size.height / scale)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

// MARK: - Prayer

struct PrayerView: View {
    let date: Date
    let style: WidgetStyle
    let place: Place
    let size: WSize

    var body: some View {
        if let moment = PrayerEngine.moment(at: date, place: place, settings: style.settings) {
            switch size {
            case .small: small(moment)
            case .medium: medium(moment)
            case .large: large(moment)
            }
        } else {
            Text("المواقيت غير متاحة").font(style.font(16)).foregroundStyle(style.palette.text)
        }
    }

    private func countdown(_ m: PrayerEngine.Moment, size: CGFloat) -> some View {
        Text(timerInterval: m.previous.date...m.next.date, countsDown: true)
            .font(.system(size: size, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .environment(\.locale, style.timerLocale)
            .foregroundStyle(style.palette.accent)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private func small(_ m: PrayerEngine.Moment) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(place.name).font(style.font(13)).foregroundStyle(style.palette.soft)
                Spacer()
                Image(systemName: m.next.kind.symbol).font(.system(size: 15)).foregroundStyle(style.palette.accent)
            }
            Spacer(minLength: 0)
            Text(m.next.name).font(style.font(30, bold: true)).foregroundStyle(style.palette.text)
            Text(style.time(m.next.date, zone: place.timeZone))
                .font(style.font(20)).foregroundStyle(style.palette.soft)
            countdown(m, size: 19)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func medium(_ m: PrayerEngine.Moment) -> some View {
        VStack(spacing: 4) {
            header(m, title: 25)
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                ForEach(m.today.filter { $0.kind != .sunrise }) { item in
                    column(item, active: item.date == m.next.date)
                }
            }
        }
    }

    private func header(_ m: PrayerEngine.Moment, title: CGFloat) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(m.next.name).font(style.font(title, bold: true)).foregroundStyle(style.palette.text)
                    .frame(height: title * 1.35)
                Text(place.name).font(style.font(13)).foregroundStyle(style.palette.soft).frame(height: 17)
            }
            Spacer()
            countdown(m, size: 24)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 130, alignment: .trailing)
        }
        .lineLimit(1)
    }

    private func column(_ item: PrayerTime, active: Bool) -> some View {
        VStack(spacing: 2) {
            Image(systemName: item.kind.symbol).font(.system(size: 13)).frame(height: 16)
            Text(item.name).font(style.font(15)).frame(height: 20)
            Text(style.time(item.date, zone: place.timeZone)).font(style.font(18, bold: true)).frame(height: 22)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(active ? style.palette.accent : style.palette.text)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .glassPane(style, in: RoundedRectangle(cornerRadius: 13, style: .continuous), visible: active)
    }

    private func large(_ m: PrayerEngine.Moment) -> some View {
        let info = DateInfo(date, hijriOffset: style.settings.hijriOffset)
        return VStack(spacing: 8) {
            header(m, title: 32)
            Text(verbatim: "\(info.weekday) \(style.digits(info.hijriDay)) \(info.hijriMonth) \(style.digits(info.hijriYear))")
                .font(style.font(15))
                .foregroundStyle(style.palette.soft)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 2) {
                ForEach(m.today) { item in
                    row(item, active: item.date == m.next.date)
                }
            }
            .frame(maxHeight: .infinity)
        }
    }

    private func row(_ item: PrayerTime, active: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: item.kind.symbol).font(.system(size: 14)).frame(width: 24)
            Text(item.name).font(style.font(17, bold: active))
            Spacer()
            Text(style.time(item.date, zone: place.timeZone)).font(style.font(18, bold: true))
        }
        .lineLimit(1)
        .foregroundStyle(active ? style.palette.accent : style.palette.text)
        .padding(.horizontal, 10)
        .frame(maxHeight: .infinity)
        .glassPane(style, in: RoundedRectangle(cornerRadius: 13, style: .continuous), visible: active)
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
            VStack(spacing: 0) {
                Text(info.weekday).font(style.font(16)).foregroundStyle(style.palette.accent)
                medallion(info, side: 82, digit: 38)
                Text(info.hijriMonth).font(style.font(17, bold: true)).foregroundStyle(style.palette.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 16) {
                medallion(info, side: 112, digit: 52)
                VStack(alignment: .leading, spacing: 0) {
                    Text(info.weekday).font(style.font(30, bold: true)).foregroundStyle(style.palette.text)
                    Text(verbatim: "\(info.hijriMonth) \(style.digits(info.hijriYear)) هـ")
                        .font(style.font(18)).foregroundStyle(style.palette.accent)
                    Text(verbatim: "\(style.digits(info.gregorianDay)) \(info.gregorianMonth) \(style.digits(info.gregorianYear))")
                        .font(style.font(16)).foregroundStyle(style.palette.soft)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func medallion(_ info: DateInfo, side: CGFloat, digit: CGFloat) -> some View {
        ZStack {
            GlassPane(style: style, shape: StarShape())
            StarShape().stroke(style.palette.accent, lineWidth: 1.5)
            Text(style.digits(info.hijriDay))
                .font(style.font(digit, bold: true))
                .foregroundStyle(style.palette.text)
        }
        .frame(width: side, height: side)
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
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(info.weekday).font(style.font(17)).foregroundStyle(style.palette.accent)
                    Text(style.digits(info.gregorianDay)).font(style.font(46, bold: true)).foregroundStyle(style.palette.text)
                    Text(info.gregorianMonth).font(style.font(16)).foregroundStyle(style.palette.text)
                    Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth)").font(style.font(12)).foregroundStyle(style.palette.soft)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 88, alignment: .leading)
                grid(info, font: 11)
            }
        } else {
            VStack(spacing: size == .large ? 10 : 3) {
                HStack {
                    Text(info.gregorianMonth).font(style.font(size == .large ? 24 : 14, bold: true)).foregroundStyle(style.palette.text)
                    Spacer()
                    if size == .large {
                        Text(verbatim: "\(style.digits(info.hijriDay)) \(info.hijriMonth)").font(style.font(16)).foregroundStyle(style.palette.accent)
                    }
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
                    Text(names[i]).font(.system(size: font * 0.85, weight: .medium))
                        .foregroundStyle(style.palette.soft).frame(maxWidth: .infinity)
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
        return Text(day.map { style.digits($0) } ?? "")
            .font(.system(size: font, weight: isToday ? .bold : .regular, design: .rounded))
            .foregroundStyle(isToday && mode == .fullColor ? style.palette.bottom : style.palette.text)
            .frame(width: font * 1.7, height: font * 1.7)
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
        VStack(spacing: 0) {
            Text(style.time(date))
                .font(style.font(size == .small ? 52 : 82, bold: true))
                .foregroundStyle(style.palette.text)
                .environment(\.layoutDirection, .leftToRight)
            Text(verbatim: size == .small ? info.weekday : "\(info.weekday) \(style.digits(info.gregorianDay)) \(info.gregorianMonth)")
                .font(style.font(size == .small ? 17 : 19))
                .foregroundStyle(style.palette.accent)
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
        let radius = min(canvas.width, canvas.height) / 2 - 2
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

        var star = Path()
        StarLattice.addStar(to: &star, center: center, radius: radius * 0.52)
        context.stroke(star, with: .color(style.palette.accent.opacity(0.45)), lineWidth: 1)

        for i in 0..<60 {
            let major = i % 5 == 0
            line(Double(i) / 60, from: radius * (major ? 0.94 : 0.97), to: radius,
                 width: major ? 2 : 1, color: major ? style.palette.accent : style.palette.soft)
        }
        for n in 1...12 {
            let label = Text(style.digits(n))
                .font(style.font(radius * 0.2, bold: true))
                .foregroundColor(style.palette.text)
            context.draw(label, at: point(Double(n) / 12, radius * 0.77))
        }

        let c = Calendar(identifier: .gregorian).dateComponents([.hour, .minute], from: date)
        let minute = Double(c.minute ?? 0) / 60
        let hour = (Double((c.hour ?? 0) % 12) + minute) / 12
        line(hour, from: 0, to: radius * 0.45, width: radius * 0.07, color: style.palette.text)
        line(minute, from: 0, to: radius * 0.66, width: radius * 0.045, color: style.palette.text)
        let dot = CGRect(x: center.x - radius * 0.06, y: center.y - radius * 0.06, width: radius * 0.12, height: radius * 0.12)
        context.fill(Path(ellipseIn: dot), with: .color(style.palette.accent))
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
        VStack(spacing: 4) {
            Text(quote.text)
                .font(style.font(textSize, bold: false))
                .foregroundStyle(style.palette.text)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.45)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack {
                Text(quote.source).font(style.font(13)).foregroundStyle(style.palette.soft)
                Spacer()
                Button(intent: NextQuoteIntent(category: category)) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(style.palette.accent)
                        .frame(width: 30, height: 30)
                        .glassPane(style, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("النص التالي")
            }
            .lineLimit(1)
        }
    }

    private var textSize: CGFloat {
        switch size {
        case .small: return 24
        case .medium: return 32
        case .large: return 44
        }
    }
}

// MARK: - Tasbih

struct TasbihView: View {
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let count = Tasbih.count
        HStack(spacing: 16) {
            Button(intent: TasbihTapIntent()) {
                ring(count)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("تسبيحة")
            if size != .small {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Tasbih.phrases[Tasbih.phraseIndex]).font(style.font(24, bold: true)).foregroundStyle(style.palette.text)
                    Text(verbatim: "اليوم: \(style.digits(Tasbih.total(on: Date())))").font(style.font(15)).foregroundStyle(style.palette.soft)
                    Button(intent: TasbihNextIntent()) {
                        Text("الذكر التالي").font(style.font(14)).foregroundStyle(style.palette.accent)
                            .padding(.horizontal, 12).padding(.vertical, 4)
                            .glassPane(style, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func ring(_ count: Int) -> some View {
        let inRound = count == 0 ? 0 : (count - 1) % Tasbih.target + 1
        let fraction = Double(inRound) / Double(Tasbih.target)
        return ZStack {
            GlassPane(style: style, shape: Circle())
            Circle().stroke(style.palette.faint, lineWidth: 9)
            Circle().trim(from: 0, to: fraction)
                .stroke(style.palette.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .environment(\.layoutDirection, .leftToRight)
            VStack(spacing: 0) {
                Text(style.digits(count)).font(style.font(34, bold: true)).foregroundStyle(style.palette.text)
                if size == .small {
                    Text(Tasbih.phrases[Tasbih.phraseIndex]).font(style.font(12)).foregroundStyle(style.palette.soft)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(14)
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(5)
        .contentShape(Circle())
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

struct TimeProgressView: View {
    let date: Date
    let style: WidgetStyle
    let size: WSize

    var body: some View {
        let items = ProgressItem.all(at: date)
        if size == .small {
            VStack(spacing: 12) {
                ForEach(items) { item in bar(item) }
            }
            .frame(maxHeight: .infinity)
        } else {
            HStack(spacing: 18) {
                ForEach(items) { item in ring(item) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func percent(_ item: ProgressItem) -> String {
        style.digits(Int(item.fraction * 100)) + (style.settings.arabicDigits ? "٪" : "%")
    }

    private func bar(_ item: ProgressItem) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(item.id).font(style.font(14)).foregroundStyle(style.palette.text)
                Spacer()
                Text(percent(item)).font(style.font(14, bold: true)).foregroundStyle(style.palette.accent)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.palette.faint)
                    Capsule().fill(style.palette.accent).frame(width: max(7, geo.size.width * item.fraction))
                }
            }
            .frame(height: 7)
        }
    }

    private func ring(_ item: ProgressItem) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().stroke(style.palette.faint, lineWidth: 8)
                Circle().trim(from: 0, to: item.fraction)
                    .stroke(style.palette.accent, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                .environment(\.layoutDirection, .leftToRight)
                Text(percent(item)).font(style.font(18, bold: true)).foregroundStyle(style.palette.text)
                    .lineLimit(1).minimumScaleFactor(0.6).padding(10)
            }
            .aspectRatio(1, contentMode: .fit)
            Text(item.id).font(style.font(15)).foregroundStyle(style.palette.soft)
        }
    }
}
