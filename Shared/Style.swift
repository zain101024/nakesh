import SwiftUI

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
    var hex: UInt32 {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        func byte(_ v: CGFloat) -> UInt32 { UInt32(max(0, min(1, v)) * 255) }
        return (byte(r) << 16) | (byte(g) << 8) | byte(b)
    }
}

struct Palette {
    let top: Color
    let bottom: Color
    let text: Color
    let accent: Color
    /// Second light source behind the glass.
    let glow: Color
    let isDark: Bool
    var soft: Color { text.opacity(0.82) }
    var faint: Color { text.opacity(0.14) }

    private static func make(_ t: UInt32, _ b: UInt32, _ x: UInt32, _ a: UInt32, _ g: UInt32) -> Palette {
        let r = Double((t >> 16) & 0xFF), gr = Double((t >> 8) & 0xFF), bl = Double(t & 0xFF)
        let luminance = 0.299 * r + 0.587 * gr + 0.114 * bl
        return Palette(top: Color(hex: t), bottom: Color(hex: b), text: Color(hex: x),
                       accent: Color(hex: a), glow: Color(hex: g), isDark: luminance < 140)
    }

    static func resolve(_ theme: ThemeChoice, _ s: AppSettings) -> Palette {
        switch theme {
        case .app: return s.theme == .app ? resolve(.grayGold, s) : resolve(s.theme, s)
        case .grayGold: return make(0x66696F, 0x3A3D42, 0xFFFFFF, 0xF4CB6C, 0xD9DCE2)
        case .gold: return make(0x66696F, 0x3A3D42, 0xF7D98F, 0xF4CB6C, 0xD9DCE2)
        case .white: return make(0x66696F, 0x3A3D42, 0xFFFFFF, 0xFFFFFF, 0xD9DCE2)
        case .custom: return make(s.customTop, s.customBottom, s.customText, s.customAccent, 0xD9DCE2)
        }
    }
}

/// Ids carry a version: a placed widget cannot change its configuration type.
enum WidgetKind: String, CaseIterable, Identifiable {
    case prayer, hijri, month, digital, analog, quran, hadith, adhkar, wisdom, tasbih, progress
    var id: String { "naqsh2." + rawValue }
    var title: String {
        switch self {
        case .prayer: return "مواقيت الصلاة"
        case .hijri: return "التاريخ الهجري"
        case .month: return "تقويم الشهر"
        case .digital: return "ساعة رقمية"
        case .analog: return "ساعة عقارب"
        case .quran: return "آيات قرآنية"
        case .hadith: return "أحاديث نبوية"
        case .adhkar: return "أذكار"
        case .wisdom: return "حكم وأمثال"
        case .tasbih: return "سبحة"
        case .progress: return "تقدّم الوقت"
        }
    }
}

/// Everything a widget needs to draw itself.
struct WidgetStyle {
    var settings: AppSettings
    var palette: Palette
    var fontChoice: FontChoice

    init(settings: AppSettings = .load(), theme: ThemeChoice = .app, font: FontChoice = .app) {
        self.settings = settings
        self.palette = Palette.resolve(theme, settings)
        let chosen = font == .app ? settings.font : font
        self.fontChoice = chosen == .app ? .amiri : chosen
    }

    /// Uses the theme picked for this widget in the app, if any.
    init(kind: WidgetKind, settings: AppSettings = .load()) {
        self.init(settings: settings, theme: settings.widgetThemes?[kind.rawValue] ?? .app)
    }

    func font(_ size: CGFloat, bold: Bool = false) -> Font {
        switch fontChoice {
        case .app, .amiri: return .custom(bold ? "Amiri-Bold" : "Amiri-Regular", size: size)
        case .ruqaa: return .custom(bold ? "ArefRuqaa-Bold" : "ArefRuqaa-Regular", size: size)
        case .kufi: return .custom("ReemKufi", size: size).weight(bold ? .bold : .regular)
        case .system: return .system(size: size, weight: bold ? .bold : .medium, design: .rounded)
        }
    }

    func digits(_ text: String) -> String {
        guard settings.arabicDigits else { return text }
        let table: [Character] = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]
        return String(text.map { ch -> Character in
            guard ch.isASCII, let n = ch.wholeNumberValue else { return ch }
            return table[n]
        })
    }
    func digits(_ n: Int) -> String { digits(String(n)) }

    func time(_ date: Date, zone: TimeZone = .current) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let c = cal.dateComponents([.hour, .minute], from: date)
        var hour = c.hour ?? 0
        if !settings.use24h {
            hour = hour % 12
            if hour == 0 { hour = 12 }
        }
        return digits("\(hour):" + String(format: "%02d", c.minute ?? 0))
    }

    /// Locale for live timers, so the system draws the chosen digits.
    var timerLocale: Locale {
        Locale(identifier: settings.arabicDigits ? "ar_EG@numbers=arab" : "ar_EG@numbers=latn")
    }
}

struct DateInfo {
    let weekday: String
    let gregorianDay: Int
    let gregorianMonth: String
    let gregorianYear: Int
    let hijriDay: Int
    let hijriMonth: String
    let hijriYear: Int

    static let weekdays = ["الأحد", "الإثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
    static let months = ["يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو", "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]
    static let hijriMonths = ["محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة", "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة"]

    init(_ date: Date, hijriOffset: Int) {
        let g = Calendar(identifier: .gregorian)
        let gc = g.dateComponents([.year, .month, .day, .weekday], from: date)
        weekday = DateInfo.weekdays[(gc.weekday ?? 1) - 1]
        gregorianDay = gc.day ?? 1
        gregorianMonth = DateInfo.months[(gc.month ?? 1) - 1]
        gregorianYear = gc.year ?? 2026
        let shifted = g.date(byAdding: .day, value: hijriOffset, to: date) ?? date
        let hc = Calendar(identifier: .islamicUmmAlQura).dateComponents([.year, .month, .day], from: shifted)
        hijriDay = hc.day ?? 1
        hijriMonth = DateInfo.hijriMonths[(hc.month ?? 1) - 1]
        hijriYear = hc.year ?? 1448
    }
}

/// Coloured light seen through a pane of glass: gradient, two glows, a sheen and a bright rim.
struct ThemeBackground: View {
    let style: WidgetStyle
    var corner: CGFloat = 24
    /// Full-screen use has no rim and wider glows.
    var fullScreen = false
    var rim = true

    var body: some View {
        let p = style.palette
        let reach: CGFloat = fullScreen ? 520 : 230
        ZStack {
            LinearGradient(colors: [p.top, p.bottom], startPoint: .top, endPoint: .bottom)
            if style.settings.isGlass {
                RadialGradient(colors: [p.glow.opacity(p.isDark ? 0.30 : 0.60), p.glow.opacity(0)],
                               center: UnitPoint(x: 0.95, y: 0.05), startRadius: 0, endRadius: reach)
                RadialGradient(colors: [p.glow.opacity(p.isDark ? 0.16 : 0.30), p.glow.opacity(0)],
                               center: UnitPoint(x: 0.05, y: 1), startRadius: 0, endRadius: reach)
            }
            if fullScreen && p.isDark {
                // Darker behind the panes, so the grey glass stands out.
                Color.black.opacity(0.42)
            }
            if style.settings.pattern {
                StarLattice().stroke(p.accent.opacity(0.10), lineWidth: 0.8)
            }
            if style.settings.isGlass && !fullScreen {
                LinearGradient(stops: [
                    .init(color: .white.opacity(p.isDark ? 0.16 : 0.55), location: 0),
                    .init(color: .white.opacity(p.isDark ? 0.05 : 0.18), location: 0.38),
                    .init(color: .white.opacity(0), location: 0.40),
                    .init(color: .white.opacity(p.isDark ? 0.06 : 0.20), location: 1)
                ], startPoint: .topLeading, endPoint: .bottomTrailing)
                if rim {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(GlassRim.gradient(strong: true), lineWidth: 1.4)
                }
            }
        }
    }
}

enum GlassRim {
    static func gradient(strong: Bool) -> LinearGradient {
        LinearGradient(colors: [.white.opacity(strong ? 0.75 : 0.55), .white.opacity(0.08), .white.opacity(strong ? 0.35 : 0.25)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// A smaller pane sitting on the background.
struct GlassPane<S: InsettableShape>: View {
    let style: WidgetStyle
    let shape: S

    var body: some View {
        if style.settings.isGlass {
            shape.fill(LinearGradient(colors: [.white.opacity(style.palette.isDark ? 0.26 : 0.70), .white.opacity(style.palette.isDark ? 0.08 : 0.30)],
                                      startPoint: .top, endPoint: .bottom))
                .overlay { shape.strokeBorder(GlassRim.gradient(strong: false), lineWidth: 0.8) }
        } else {
            shape.fill(style.palette.faint)
        }
    }
}

extension View {
    @ViewBuilder
    func glassPane<S: InsettableShape>(_ style: WidgetStyle, in shape: S, visible: Bool = true) -> some View {
        if visible {
            background { GlassPane(style: style, shape: shape) }
        } else {
            self
        }
    }
}

struct StarLattice: Shape {
    var tile: CGFloat = 46

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var y: CGFloat = 0
        while y <= rect.height + tile {
            var x: CGFloat = 0
            while x <= rect.width + tile {
                StarLattice.addStar(to: &path, center: CGPoint(x: x, y: y), radius: tile * 0.5)
                x += tile
            }
            y += tile
        }
        return path
    }

    static func addStar(to path: inout Path, center: CGPoint, radius: CGFloat) {
        // {8/2} star outline: inner radius is where the two squares cross.
        let inner = radius * 0.7654
        for i in 0..<16 {
            let r = i % 2 == 0 ? radius : inner
            let angle = CGFloat(i) * .pi / 8
            let point = CGPoint(x: center.x + r * cos(angle), y: center.y + r * sin(angle))
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
    }
}

struct StarShape: InsettableShape {
    var inset: CGFloat = 0
    func inset(by amount: CGFloat) -> StarShape {
        var copy = self
        copy.inset += amount
        return copy
    }
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height) / 2 - inset
        StarLattice.addStar(to: &path, center: CGPoint(x: rect.midX, y: rect.midY), radius: max(0, radius))
        return path
    }
}
