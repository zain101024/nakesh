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
    var soft: Color { text.opacity(0.70) }
    var dim: Color { text.opacity(0.42) }
    var faint: Color { text.opacity(0.18) }
    /// Large figures dissolve towards the bottom.
    var fade: LinearGradient {
        LinearGradient(colors: [text, text.opacity(0.45)], startPoint: .top, endPoint: .bottom)
    }

    private static func make(_ t: UInt32, _ b: UInt32, _ x: UInt32, _ a: UInt32, _ g: UInt32) -> Palette {
        let r = Double((t >> 16) & 0xFF), gr = Double((t >> 8) & 0xFF), bl = Double(t & 0xFF)
        let luminance = 0.299 * r + 0.587 * gr + 0.114 * bl
        return Palette(top: Color(hex: t), bottom: Color(hex: b), text: Color(hex: x),
                       accent: Color(hex: a), glow: Color(hex: g), isDark: luminance < 140)
    }

    static func resolve(_ theme: ThemeChoice, _ s: AppSettings) -> Palette {
        switch theme {
        case .app: return s.theme == .app ? resolve(.midnight, s) : resolve(s.theme, s)
        case .midnight: return make(0x3B3D3F, 0x1C1D1E, 0xF4F4F2, 0xFFFFFF, 0xFFFFFF)
        case .midnightGold: return make(0x45474A, 0x242527, 0xF5DDA0, 0xF3CB70, 0xFFFFFF)
        case .gray: return make(0x7A7D82, 0x4D5055, 0xFFFFFF, 0xFFFFFF, 0xFFFFFF)
        case .slate: return make(0x5C6D86, 0x374560, 0xF7F5EF, 0xFFFFFF, 0xFFFFFF)
        case .olive: return make(0x66624E, 0x47442F, 0xF7F5EA, 0xFFFFFF, 0xFFFFFF)
        case .sage: return make(0x6E7D65, 0x45523C, 0xF6F8F1, 0xFFFFFF, 0xFFFFFF)
        case .stone: return make(0xE9E6DF, 0xD0CCC3, 0x2B2A28, 0x2B2A28, 0xFFFFFF)
        case .custom: return make(s.customTop, s.customBottom, s.customText, s.customAccent, 0xD9DCE2)
        }
    }
}

/// Ids carry a version: a placed widget cannot change its configuration type.
enum WidgetKind: String, CaseIterable, Identifiable {
    case prayer, prayerTable, hijri, month, digital, analog, quran, hadith, adhkar, wisdom, tasbih, progress
    var id: String { "naqsh2." + rawValue }
    var title: String {
        switch self {
        case .prayer: return "مواقيت الصلاة"
        case .prayerTable: return "جدول الصلاة"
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
        self.fontChoice = chosen == .app ? .scheherazade : chosen
    }

    /// Uses the theme picked for this widget in the app, if any.
    init(kind: WidgetKind, settings: AppSettings = .load()) {
        self.init(settings: settings, theme: settings.widgetThemes?[kind.rawValue] ?? .app)
    }

    /// Calligraphy: names, verses, phrases.
    func font(_ size: CGFloat, bold: Bool = true) -> Font {
        guard let face = fontChoice.face else { return .system(size: size * 0.8, weight: .semibold) }
        return .custom(face.name, fixedSize: size * face.scale)
    }

    /// Figures and labels stay in the system face, so the calligraphy leads.
    func ui(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font { .system(size: size, weight: weight) }

    /// App screens are always dark, whatever the widgets use.
    var onDark: WidgetStyle {
        var copy = self
        if !palette.isDark { copy.palette = Palette.resolve(.midnight, settings) }
        return copy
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

    static let weekdayArts = ["الأَحَد", "الإِثْنَيْن", "الثُّلَاثَاء", "الأَرْبِعَاء", "الخَمِيس", "الجُمُعَة", "السَّبْت"]
    static let hijriMonthArts = ["مُحَرَّم", "صَفَر", "رَبِيع الأَوَّل", "رَبِيع الآخِر", "جُمَادَى الأُولَى", "جُمَادَى الآخِرَة", "رَجَب", "شَعْبَان", "رَمَضَان", "شَوَّال", "ذُو القَعْدَة", "ذُو الحِجَّة"]
    var weekdayArt: String { DateInfo.weekdayArts[DateInfo.weekdays.firstIndex(of: weekday) ?? 0] }
    var hijriMonthArt: String { DateInfo.hijriMonthArts[DateInfo.hijriMonths.firstIndex(of: hijriMonth) ?? 0] }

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

/// A quiet pane: soft gradient, light falling from the top, and a thin edge that catches it.
struct ThemeBackground: View {
    let style: WidgetStyle
    var corner: CGFloat = 24
    var rim = true

    var body: some View {
        let p = style.palette
        ZStack {
            LinearGradient(colors: [p.top, p.bottom], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [.white.opacity(p.isDark ? 0.10 : 0.45), .white.opacity(0)],
                           center: UnitPoint(x: 0.5, y: -0.1), startRadius: 0, endRadius: 240)
            if rim {
                RoundedRectangle(cornerRadius: corner, style: .continuous).strokeBorder(GlassRim.edge, lineWidth: 1)
            }
        }
    }
}

enum GlassRim {
    static let edge = LinearGradient(stops: [
        .init(color: .white.opacity(0.55), location: 0),
        .init(color: .white.opacity(0.10), location: 0.22),
        .init(color: .white.opacity(0.06), location: 0.78),
        .init(color: .white.opacity(0.42), location: 1)
    ], startPoint: .top, endPoint: .bottom)
}

/// A smaller pane sitting on the background.
struct GlassPane<S: InsettableShape>: View {
    let style: WidgetStyle
    let shape: S

    var body: some View {
        shape.fill(LinearGradient(colors: [style.palette.text.opacity(0.17), style.palette.text.opacity(0.07)],
                                  startPoint: .top, endPoint: .bottom))
            .overlay { shape.strokeBorder(GlassRim.edge, lineWidth: 0.7) }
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

