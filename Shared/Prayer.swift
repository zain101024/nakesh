import Foundation

enum PrayerKind: Int, CaseIterable, Identifiable {
    case fajr, sunrise, dhuhr, asr, maghrib, isha
    var id: Int { rawValue }
    var symbol: String {
        switch self {
        case .fajr: return "moon.haze.fill"
        case .sunrise: return "sunrise.fill"
        case .dhuhr: return "sun.max.fill"
        case .asr: return "sun.min.fill"
        case .maghrib: return "sunset.fill"
        case .isha: return "moon.stars.fill"
        }
    }
    func name(friday: Bool = false) -> String {
        switch self {
        case .fajr: return "الفجر"
        case .sunrise: return "الشروق"
        case .dhuhr: return friday ? "الجمعة" : "الظهر"
        case .asr: return "العصر"
        case .maghrib: return "المغرب"
        case .isha: return "العشاء"
        }
    }
}

struct PrayerTime: Identifiable {
    let kind: PrayerKind
    let date: Date
    let friday: Bool
    var id: Int { kind.rawValue }
    var name: String { kind.name(friday: friday) }
    /// Vowelled, for calligraphy.
    var art: String {
        switch kind {
        case .fajr: return "الفَجْر"
        case .sunrise: return "الشُّرُوق"
        case .dhuhr: return friday ? "الجُمُعَة" : "الظُّهْر"
        case .asr: return "العَصْر"
        case .maghrib: return "المَغْرِب"
        case .isha: return "العِشَاء"
        }
    }
}

struct MethodParams {
    var fajr: Double
    var isha: Double
    var ishaMinutes: Int = 0
    var ramadanIshaMinutes: Int = 0
    /// fajr, sunrise, dhuhr, asr, maghrib, isha
    var minutes: [Int] = [0, 0, 0, 0, 0, 0]
}

struct Place: Equatable {
    var name: String
    var latitude: Double
    var longitude: Double
    var timeZone: TimeZone
    var method: MethodChoice
}

enum PrayerEngine {
    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func wrap(_ x: Double, _ m: Double) -> Double {
        let r = x.truncatingRemainder(dividingBy: m)
        return r < 0 ? r + m : r
    }

    static func julian(_ y: Int, _ m: Int, _ d: Int) -> Double {
        var year = Double(y)
        var month = Double(m)
        if month <= 2 { year -= 1; month += 12 }
        let a = floor(year / 100)
        let b = 2 - a + floor(a / 4)
        let first = floor(365.25 * (year + 4716))
        let second = floor(30.6001 * (month + 1))
        return first + second + Double(d) + b - 1524.5
    }

    private static func sun(_ jd: Double) -> (declination: Double, equation: Double) {
        let n = jd - 2451545.0
        let g = rad(wrap(357.529 + 0.98560028 * n, 360))
        let q = wrap(280.459 + 0.98564736 * n, 360)
        let l = rad(wrap(q + 1.915 * sin(g) + 0.020 * sin(2 * g), 360))
        let e = rad(23.439 - 0.00000036 * n)
        let ra = wrap(deg(atan2(cos(e) * sin(l), cos(l))) / 15, 24)
        var eq = q / 15 - ra
        if eq > 12 { eq -= 24 }
        if eq < -12 { eq += 24 }
        return (deg(asin(sin(e) * sin(l))), eq)
    }

    /// Hours are UTC, counted from UTC midnight of the civil day.
    static func hours(year: Int, month: Int, day: Int, latitude: Double, longitude: Double,
                      params: MethodParams, hanafi: Bool) -> [Double] {
        let base = julian(year, month, day) - longitude / 360

        func noon(_ t: Double) -> Double { 12 - sun(base + t / 24).equation }

        func angleTime(_ angle: Double, _ t: Double, before: Bool) -> Double? {
            let decl = rad(sun(base + t / 24).declination)
            let lat = rad(latitude)
            let top = -sin(rad(angle)) - sin(decl) * sin(lat)
            let ratio = top / (cos(decl) * cos(lat))
            if ratio < -1 || ratio > 1 { return nil }
            let offset = deg(acos(ratio)) / 15
            return noon(t) + (before ? -offset : offset)
        }

        let dhuhr = noon(12)
        let sunrise = angleTime(0.833, 6, before: true) ?? 6
        let sunset = angleTime(0.833, 18, before: false) ?? 18
        let night = 24 - (sunset - sunrise)

        let factor: Double = hanafi ? 2 : 1
        let asrDecl = sun(base + 13.0 / 24).declination
        let asrAngle = -deg(atan(1 / (factor + tan(rad(abs(latitude - asrDecl))))))
        let asr = angleTime(asrAngle, 13, before: false) ?? (dhuhr + sunset) / 2

        // Angle-based fallback keeps Fajr and Isha sensible at high latitudes.
        let fajrLimit = sunrise - night * params.fajr / 60
        let fajr = max(angleTime(params.fajr, 5, before: true) ?? fajrLimit, fajrLimit)

        var isha: Double
        if params.ishaMinutes > 0 {
            isha = sunset + Double(params.ishaMinutes) / 60
        } else {
            let limit = sunset + night * params.isha / 60
            isha = min(angleTime(params.isha, 18, before: false) ?? limit, limit)
        }
        return [fajr, sunrise, dhuhr, asr, sunset, isha].map { $0 - longitude / 15 }
    }

    static func times(on date: Date, place: Place, settings: AppSettings) -> [PrayerTime] {
        var local = Calendar(identifier: .gregorian)
        local.timeZone = place.timeZone
        let c = local.dateComponents([.year, .month, .day, .weekday], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let year = c.year ?? 2026, month = c.month ?? 1, day = c.day ?? 1
        guard let midnight = utc.date(from: DateComponents(year: year, month: month, day: day)) else { return [] }

        var params = place.method.params
        if params.ramadanIshaMinutes > 0 {
            var hijri = Calendar(identifier: .islamicUmmAlQura)
            hijri.timeZone = place.timeZone
            if hijri.component(.month, from: date) == 9 { params.ishaMinutes = params.ramadanIshaMinutes }
        }
        let raw = hours(year: year, month: month, day: day,
                        latitude: place.latitude, longitude: place.longitude,
                        params: params, hanafi: settings.hanafiAsr)
        return PrayerKind.allCases.map { kind in
            let i = kind.rawValue
            let extra = params.minutes[i] + (i < settings.adjustments.count ? settings.adjustments[i] : 0)
            let minute = (raw[i] * 60).rounded() + Double(extra)
            return PrayerTime(kind: kind, date: midnight.addingTimeInterval(minute * 60), friday: c.weekday == 6)
        }
    }

    struct Moment {
        let previous: PrayerTime
        let next: PrayerTime
        let today: [PrayerTime]
    }

    static func moment(at now: Date, place: Place, settings: AppSettings) -> Moment? {
        let today = times(on: now, place: place, settings: settings)
        let yesterday = times(on: now.addingTimeInterval(-86400), place: place, settings: settings)
        let tomorrow = times(on: now.addingTimeInterval(86400), place: place, settings: settings)
        let all = (yesterday + today + tomorrow).filter { $0.kind != .sunrise }
        guard let next = all.first(where: { $0.date > now }),
              let previous = all.last(where: { $0.date <= now }) else { return nil }
        return Moment(previous: previous, next: next, today: today)
    }
}
