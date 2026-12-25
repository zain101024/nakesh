import Foundation

/// Storage shared by the app and the widgets.
/// Re-signing tools rename app groups, so the real group is read from the provisioning profile.
enum Store {
    static let groupID: String? = findGroup()
    static let defaults: UserDefaults = groupID.flatMap { UserDefaults(suiteName: $0) } ?? .standard
    static var isShared: Bool { groupID != nil }

    private static func findGroup() -> String? {
        var candidates = provisionedGroups()
        if let alt = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] {
            candidates += alt
        }
        candidates.sort { a, b in
            let an = a.contains("naqsh"), bn = b.contains("naqsh")
            return an == bn ? a < b : an
        }
        candidates.append("group.com.naqsh.widgets")
        return candidates.first {
            FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
        }
    }

    private static func provisionedGroups() -> [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url),
              let start = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex)
        else { return [] }
        let xml = Data(data[start.lowerBound..<end.upperBound])
        guard let object = try? PropertyListSerialization.propertyList(from: xml, options: [], format: nil),
              let plist = object as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any]
        else { return [] }
        return entitlements["com.apple.security.application-groups"] as? [String] ?? []
    }
}

struct AppSettings: Codable, Equatable {
    var theme: ThemeChoice = .midnight
    var font: FontChoice = .scheherazade
    var customTop: UInt32 = 0x3A3C3E
    var customBottom: UInt32 = 0x1D1E1F
    var customText: UInt32 = 0xFFFFFF
    var customAccent: UInt32 = 0xF4CB6C
    var pattern = false
    var arabicDigits = true
    var use24h = false
    var hijriOffset = 0
    var city: CityChoice = .cairo
    var useGPS = false
    var latitude = 30.0444
    var longitude = 31.2357
    var gpsName = "موقعي"
    var method: MethodChoice = .auto
    var hanafiAsr = false
    var adjustments: [Int] = [0, 0, 0, 0, 0, 0]
    var widgetThemes: [String: ThemeChoice]?
    // Added in 1.2; optional so settings saved by older versions still load.
    var glass: Bool?
    var quoteMinutes: Int?

    static let quoteIntervals = [1, 5, 15, 30, 60, 240]
    var isGlass: Bool {
        get { glass ?? true }
        set { glass = newValue }
    }
    var quoteEvery: Int {
        get { quoteMinutes ?? 5 }
        set { quoteMinutes = newValue }
    }

    private static let key = "settings.v1"

    static func load() -> AppSettings {
        guard let data = Store.defaults.data(forKey: key),
              let value = try? JSONDecoder().decode(AppSettings.self, from: data)
        else { return AppSettings() }
        return value
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            Store.defaults.set(data, forKey: AppSettings.key)
        }
    }
}

enum Tasbih {
    static let phrases = ["سُبْحَانَ اللَّه", "الْحَمْدُ لِلَّه", "اللَّهُ أَكْبَر", "لَا إِلَهَ إِلَّا اللَّه", "أَسْتَغْفِرُ اللَّه"]
    static let target = 33

    static var count: Int {
        get { Store.defaults.integer(forKey: "tasbih.count") }
        set { Store.defaults.set(newValue, forKey: "tasbih.count") }
    }
    static var phraseIndex: Int {
        get { min(max(Store.defaults.integer(forKey: "tasbih.phrase"), 0), phrases.count - 1) }
        set { Store.defaults.set(newValue, forKey: "tasbih.phrase") }
    }
    private static func dayKey(_ date: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return "tasbih.day.\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }
    static func total(on date: Date) -> Int {
        Store.defaults.integer(forKey: dayKey(date))
    }
    static func add() {
        count += 1
        let key = dayKey(Date())
        Store.defaults.set(Store.defaults.integer(forKey: key) + 1, forKey: key)
    }
    static func reset() { count = 0 }
    static func nextPhrase() {
        phraseIndex = (phraseIndex + 1) % phrases.count
        count = 0
    }
}
