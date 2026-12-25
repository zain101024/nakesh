import AppIntents
import SwiftUI

enum ThemeChoice: String, Codable, CaseIterable, Identifiable {
    case app, midnight, midnightGold, gray, slate, olive, sage, stone, custom
    var id: String { rawValue }

    /// Themes from older versions fall back to the default.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ThemeChoice(rawValue: raw) ?? .midnight
    }

    var title: String {
        switch self {
        case .app: return "زي التطبيق"
        case .midnight: return "ليلي"
        case .midnightGold: return "ليلي وذهبي"
        case .gray: return "رمادي"
        case .slate: return "كحلي"
        case .olive: return "زيتي"
        case .sage: return "أخضر هادي"
        case .stone: return "حجري"
        case .custom: return "ألواني"
        }
    }

    static var selectable: [ThemeChoice] { allCases.filter { $0 != .app } }
}

enum FontChoice: String, Codable, CaseIterable, Identifiable {
    case app, scheherazade, naskh, quran, katibeh, mirza, lateef, nastaliq, ruqaa, rakkas, jomhuria, kufi, qahiri, messiri, alexandria, system
    var id: String { rawValue }

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = FontChoice(rawValue: raw) ?? .scheherazade
    }

    var title: String {
        switch self {
        case .app: return "زي التطبيق"
        case .scheherazade: return "شهرزاد"
        case .naskh: return "نسخ"
        case .quran: return "مصحف"
        case .katibeh: return "كتيبة"
        case .mirza: return "ميرزا"
        case .lateef: return "لطيف"
        case .nastaliq: return "نستعليق"
        case .ruqaa: return "رقعة"
        case .rakkas: return "ركّاز"
        case .jomhuria: return "جمهورية"
        case .kufi: return "كوفي"
        case .qahiri: return "كوفي قاهري"
        case .messiri: return "المسيري"
        case .alexandria: return "إسكندرية"
        case .system: return "خط الآيفون"
        }
    }

    /// PostScript name, and a factor that evens out how large each font draws.
    var face: (name: String, scale: CGFloat)? {
        switch self {
        case .app, .system: return nil
        case .scheherazade: return ("ScheherazadeNew-Bold", 1.0)
        case .naskh: return ("Amiri-Bold", 1.0)
        case .quran: return ("AmiriQuran-Regular", 0.92)
        case .katibeh: return ("Katibeh-Regular", 1.15)
        case .mirza: return ("Mirza-Bold", 1.0)
        case .lateef: return ("Lateef-Bold", 1.2)
        case .nastaliq: return ("Gulzar-Regular", 0.85)
        case .ruqaa: return ("ArefRuqaa-Bold", 1.0)
        case .rakkas: return ("Rakkas-Regular", 1.05)
        case .jomhuria: return ("Jomhuria-Regular", 1.35)
        case .kufi: return ("ReemKufi", 0.92)
        case .qahiri: return ("Qahiri-Regular", 1.1)
        case .messiri: return ("ElMessiri-Regular", 0.85)
        case .alexandria: return ("Alexandria-Regular", 0.75)
        }
    }

    static var selectable: [FontChoice] { allCases.filter { $0 != .app } }
}

enum QuoteCategory: String, AppEnum, Codable, CaseIterable, Identifiable {
    case quran, hadith, adhkar, wisdom
    var id: String { rawValue }

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "المحتوى"
    static var caseDisplayRepresentations: [QuoteCategory: DisplayRepresentation] = [
        .quran: "آيات",
        .hadith: "أحاديث",
        .adhkar: "أذكار",
        .wisdom: "حكم"
    ]
    var title: String {
        switch self {
        case .quran: return "آيات"
        case .hadith: return "أحاديث"
        case .adhkar: return "أذكار"
        case .wisdom: return "حكم"
        }
    }
}

enum MethodChoice: String, Codable, CaseIterable, Identifiable {
    case auto, egypt, ummAlQura, mwl, dubai, kuwait, qatar, karachi, isna
    var id: String { rawValue }
    var title: String {
        switch self {
        case .auto: return "تلقائي حسب المدينة"
        case .egypt: return "الهيئة المصرية للمساحة"
        case .ummAlQura: return "أم القرى"
        case .mwl: return "رابطة العالم الإسلامي"
        case .dubai: return "الإمارات"
        case .kuwait: return "الكويت"
        case .qatar: return "قطر"
        case .karachi: return "جامعة كراتشي"
        case .isna: return "أمريكا الشمالية"
        }
    }
    var params: MethodParams {
        switch self {
        case .auto, .mwl: return MethodParams(fajr: 18, isha: 17, minutes: [0, 0, 1, 0, 0, 0])
        case .egypt: return MethodParams(fajr: 19.5, isha: 17.5, minutes: [0, 0, 1, 0, 0, 0])
        case .ummAlQura: return MethodParams(fajr: 18.5, isha: 0, ishaMinutes: 90, ramadanIshaMinutes: 120)
        case .dubai: return MethodParams(fajr: 18.2, isha: 18.2, minutes: [0, -3, 3, 3, 3, 0])
        case .kuwait: return MethodParams(fajr: 18, isha: 17.5)
        case .qatar: return MethodParams(fajr: 18, isha: 0, ishaMinutes: 90)
        case .karachi: return MethodParams(fajr: 18, isha: 18, minutes: [0, 0, 1, 0, 0, 0])
        case .isna: return MethodParams(fajr: 15, isha: 15, minutes: [0, 0, 1, 0, 0, 0])
        }
    }
}

enum CityChoice: String, AppEnum, Codable, CaseIterable, Identifiable {
    case app, cairo, alexandria, giza, mansoura, assiut, luxor, aswan
    case makkah, madinah, riyadh, jeddah, dammam
    case dubai, abuDhabi, kuwait, doha, manama, muscat
    case amman, jerusalem, baghdad, khartoum, tunis, algiers, casablanca, istanbul, london, newYork
    var id: String { rawValue }

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "المدينة"
    static var caseDisplayRepresentations: [CityChoice: DisplayRepresentation] = [
        .app: "زي التطبيق",
        .cairo: "القاهرة", .alexandria: "الإسكندرية", .giza: "الجيزة", .mansoura: "المنصورة",
        .assiut: "أسيوط", .luxor: "الأقصر", .aswan: "أسوان",
        .makkah: "مكة المكرمة", .madinah: "المدينة المنورة", .riyadh: "الرياض", .jeddah: "جدة", .dammam: "الدمام",
        .dubai: "دبي", .abuDhabi: "أبوظبي", .kuwait: "الكويت", .doha: "الدوحة", .manama: "المنامة", .muscat: "مسقط",
        .amman: "عمّان", .jerusalem: "القدس", .baghdad: "بغداد", .khartoum: "الخرطوم",
        .tunis: "تونس", .algiers: "الجزائر", .casablanca: "الدار البيضاء",
        .istanbul: "إسطنبول", .london: "لندن", .newYork: "نيويورك"
    ]

    static var selectable: [CityChoice] { allCases.filter { $0 != .app } }

    var place: Place {
        switch self {
        case .app, .cairo: return make("القاهرة", 30.0444, 31.2357, "Africa/Cairo", .egypt)
        case .alexandria: return make("الإسكندرية", 31.2001, 29.9187, "Africa/Cairo", .egypt)
        case .giza: return make("الجيزة", 30.0131, 31.2089, "Africa/Cairo", .egypt)
        case .mansoura: return make("المنصورة", 31.0409, 31.3785, "Africa/Cairo", .egypt)
        case .assiut: return make("أسيوط", 27.1809, 31.1837, "Africa/Cairo", .egypt)
        case .luxor: return make("الأقصر", 25.6872, 32.6396, "Africa/Cairo", .egypt)
        case .aswan: return make("أسوان", 24.0889, 32.8998, "Africa/Cairo", .egypt)
        case .makkah: return make("مكة المكرمة", 21.4225, 39.8262, "Asia/Riyadh", .ummAlQura)
        case .madinah: return make("المدينة المنورة", 24.4672, 39.6111, "Asia/Riyadh", .ummAlQura)
        case .riyadh: return make("الرياض", 24.7136, 46.6753, "Asia/Riyadh", .ummAlQura)
        case .jeddah: return make("جدة", 21.4858, 39.1925, "Asia/Riyadh", .ummAlQura)
        case .dammam: return make("الدمام", 26.4207, 50.0888, "Asia/Riyadh", .ummAlQura)
        case .dubai: return make("دبي", 25.2048, 55.2708, "Asia/Dubai", .dubai)
        case .abuDhabi: return make("أبوظبي", 24.4539, 54.3773, "Asia/Dubai", .dubai)
        case .kuwait: return make("الكويت", 29.3759, 47.9774, "Asia/Kuwait", .kuwait)
        case .doha: return make("الدوحة", 25.2854, 51.5310, "Asia/Qatar", .qatar)
        case .manama: return make("المنامة", 26.2285, 50.5860, "Asia/Bahrain", .ummAlQura)
        case .muscat: return make("مسقط", 23.5880, 58.3829, "Asia/Muscat", .mwl)
        case .amman: return make("عمّان", 31.9539, 35.9106, "Asia/Amman", .mwl)
        case .jerusalem: return make("القدس", 31.7683, 35.2137, "Asia/Jerusalem", .egypt)
        case .baghdad: return make("بغداد", 33.3152, 44.3661, "Asia/Baghdad", .mwl)
        case .khartoum: return make("الخرطوم", 15.5007, 32.5599, "Africa/Khartoum", .egypt)
        case .tunis: return make("تونس", 36.8065, 10.1815, "Africa/Tunis", .mwl)
        case .algiers: return make("الجزائر", 36.7538, 3.0588, "Africa/Algiers", .mwl)
        case .casablanca: return make("الدار البيضاء", 33.5731, -7.5898, "Africa/Casablanca", .mwl)
        case .istanbul: return make("إسطنبول", 41.0082, 28.9784, "Europe/Istanbul", .mwl)
        case .london: return make("لندن", 51.5074, -0.1278, "Europe/London", .mwl)
        case .newYork: return make("نيويورك", 40.7128, -74.0060, "America/New_York", .isna)
        }
    }

    private func make(_ name: String, _ lat: Double, _ lon: Double, _ zone: String, _ method: MethodChoice) -> Place {
        Place(name: name, latitude: lat, longitude: lon,
              timeZone: TimeZone(identifier: zone) ?? .current, method: method)
    }
}

extension AppSettings {
    /// The place to compute for; `.app` follows the city or GPS fix chosen in the app.
    func place(for choice: CityChoice = .app) -> Place {
        var result: Place
        if choice != .app {
            result = choice.place
        } else if useGPS {
            result = Place(name: gpsName, latitude: latitude, longitude: longitude,
                           timeZone: .current, method: nearestCity.place.method)
        } else {
            result = city.place
        }
        if method != .auto { result.method = method }
        return result
    }

    private var nearestCity: CityChoice {
        func distance(_ c: CityChoice) -> Double {
            let p = c.place
            let dx = (p.longitude - longitude) * cos(latitude * .pi / 180)
            let dy = p.latitude - latitude
            return dx * dx + dy * dy
        }
        return CityChoice.selectable.min { distance($0) < distance($1) } ?? .cairo
    }
}
