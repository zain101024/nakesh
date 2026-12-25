import AppIntents
import Foundation
import WidgetKit

struct Quote {
    let text: String
    let source: String
}

enum Quotes {
    static let quran: [Quote] = [
        Quote(text: "فَإِنَّ مَعَ الْعُسْرِ يُسْرًا", source: "الشرح ٥"),
        Quote(text: "أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", source: "الرعد ٢٨"),
        Quote(text: "وَقُل رَّبِّ زِدْنِي عِلْمًا", source: "طه ١١٤"),
        Quote(text: "إِنَّ اللَّهَ مَعَ الصَّابِرِينَ", source: "البقرة ١٥٣"),
        Quote(text: "وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ", source: "الحديد ٤"),
        Quote(text: "لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ", source: "إبراهيم ٧"),
        Quote(text: "ادْعُونِي أَسْتَجِبْ لَكُمْ", source: "غافر ٦٠"),
        Quote(text: "وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ", source: "الضحى ٥"),
        Quote(text: "وَتَوَكَّلْ عَلَى الْحَيِّ الَّذِي لَا يَمُوتُ", source: "الفرقان ٥٨"),
        Quote(text: "وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ", source: "الأعراف ١٥٦"),
        Quote(text: "إِنَّ رَبِّي قَرِيبٌ مُّجِيبٌ", source: "هود ٦١"),
        Quote(text: "وَاللَّهُ خَيْرُ الرَّازِقِينَ", source: "الجمعة ١١"),
        Quote(text: "فَاذْكُرُونِي أَذْكُرْكُمْ", source: "البقرة ١٥٢"),
        Quote(text: "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ", source: "آل عمران ١٧٣"),
        Quote(text: "وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ", source: "الطلاق ٣"),
        Quote(text: "لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ", source: "الزمر ٥٣")
    ]

    static let adhkar: [Quote] = [
        Quote(text: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ", source: "ذكر"),
        Quote(text: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ", source: "ذكر"),
        Quote(text: "أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ", source: "استغفار"),
        Quote(text: "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ", source: "الصلاة على النبي ﷺ"),
        Quote(text: "سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ", source: "ذكر"),
        Quote(text: "رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا", source: "الصباح والمساء"),
        Quote(text: "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ", source: "الصباح والمساء"),
        Quote(text: "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي", source: "دعاء")
    ]

    static let wisdom: [Quote] = [
        Quote(text: "من جدّ وجد، ومن زرع حصد", source: "مثل عربي"),
        Quote(text: "الصبر مفتاح الفرج", source: "مثل عربي"),
        Quote(text: "خير الكلام ما قلّ ودلّ", source: "مثل عربي"),
        Quote(text: "العلم في الصغر كالنقش على الحجر", source: "مثل عربي"),
        Quote(text: "في التأني السلامة وفي العجلة الندامة", source: "مثل عربي"),
        Quote(text: "رُبَّ أخٍ لك لم تلده أمك", source: "مثل عربي"),
        Quote(text: "من سار على الدرب وصل", source: "مثل عربي"),
        Quote(text: "الوقت كالسيف إن لم تقطعه قطعك", source: "مثل عربي")
    ]

    static func list(_ category: QuoteCategory) -> [Quote] {
        switch category {
        case .quran: return quran
        case .adhkar: return adhkar
        case .wisdom: return wisdom
        }
    }

    static func key(_ category: QuoteCategory) -> String { "quote.\(category.rawValue)" }

    /// Changes every four hours by itself, and once more for each tap.
    static func current(_ category: QuoteCategory, at date: Date) -> Quote {
        let items = list(category)
        let taps = Store.defaults.integer(forKey: key(category))
        let slot = Int(date.timeIntervalSince1970 / 14400)
        return items[(slot + taps) % items.count]
    }
}

struct NextQuoteIntent: AppIntent {
    static var title: LocalizedStringResource = "النص التالي"
    static var isDiscoverable: Bool = false

    @Parameter(title: "المحتوى") var category: QuoteCategory

    init() {}
    init(category: QuoteCategory) { self.category = category }

    func perform() async throws -> some IntentResult {
        let key = Quotes.key(category)
        Store.defaults.set(Store.defaults.integer(forKey: key) + 1, forKey: key)
        return .result()
    }
}

struct TasbihTapIntent: AppIntent {
    static var title: LocalizedStringResource = "تسبيحة"
    init() {}
    func perform() async throws -> some IntentResult {
        Tasbih.add()
        return .result()
    }
}

struct TasbihNextIntent: AppIntent {
    static var title: LocalizedStringResource = "الذكر التالي"
    static var isDiscoverable: Bool = false
    init() {}
    func perform() async throws -> some IntentResult {
        Tasbih.nextPhrase()
        return .result()
    }
}
