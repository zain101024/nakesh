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
        Quote(text: "لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ", source: "الزمر ٥٣"),
        Quote(text: "إِنَّ مَعَ الْعُسْرِ يُسْرًا", source: "الشرح ٦"),
        Quote(text: "وَاصْبِرْ وَمَا صَبْرُكَ إِلَّا بِاللَّهِ", source: "النحل ١٢٧"),
        Quote(text: "وَقُولُوا لِلنَّاسِ حُسْنًا", source: "البقرة ٨٣"),
        Quote(text: "لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا", source: "البقرة ٢٨٦"),
        Quote(text: "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ", source: "البقرة ٢٠١"),
        Quote(text: "وَإِذَا مَرِضْتُ فَهُوَ يَشْفِينِ", source: "الشعراء ٨٠"),
        Quote(text: "رَبِّ اشْرَحْ لِي صَدْرِي", source: "طه ٢٥"),
        Quote(text: "وَيَسِّرْ لِي أَمْرِي", source: "طه ٢٦"),
        Quote(text: "إِنَّ اللَّهَ لَا يُضِيعُ أَجْرَ الْمُحْسِنِينَ", source: "التوبة ١٢٠"),
        Quote(text: "وَمَا تَوْفِيقِي إِلَّا بِاللَّهِ", source: "هود ٨٨"),
        Quote(text: "نَصْرٌ مِّنَ اللَّهِ وَفَتْحٌ قَرِيبٌ", source: "الصف ١٣"),
        Quote(text: "هَلْ جَزَاءُ الْإِحْسَانِ إِلَّا الْإِحْسَانُ", source: "الرحمن ٦٠"),
        Quote(text: "قُلْ هُوَ اللَّهُ أَحَدٌ", source: "الإخلاص ١"),
        Quote(text: "وَاللَّهُ يُحِبُّ الصَّابِرِينَ", source: "آل عمران ١٤٦")
    ]

    static let hadith: [Quote] = [
        Quote(text: "إنما الأعمال بالنيات", source: "رواه البخاري"),
        Quote(text: "الدين النصيحة", source: "رواه مسلم"),
        Quote(text: "الطهور شطر الإيمان", source: "رواه مسلم"),
        Quote(text: "لا ضرر ولا ضرار", source: "رواه ابن ماجه"),
        Quote(text: "خيركم من تعلم القرآن وعلمه", source: "رواه البخاري"),
        Quote(text: "الكلمة الطيبة صدقة", source: "رواه البخاري"),
        Quote(text: "يسروا ولا تعسروا، وبشروا ولا تنفروا", source: "رواه البخاري"),
        Quote(text: "من لا يرحم لا يرحم", source: "رواه البخاري"),
        Quote(text: "المسلم من سلم المسلمون من لسانه ويده", source: "رواه البخاري"),
        Quote(text: "لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه", source: "رواه البخاري"),
        Quote(text: "من كان يؤمن بالله واليوم الآخر فليقل خيرا أو ليصمت", source: "رواه البخاري"),
        Quote(text: "إن الله جميل يحب الجمال", source: "رواه مسلم"),
        Quote(text: "تبسمك في وجه أخيك لك صدقة", source: "رواه الترمذي"),
        Quote(text: "اتق الله حيثما كنت، وأتبع السيئة الحسنة تمحها، وخالق الناس بخلق حسن", source: "رواه الترمذي"),
        Quote(text: "من سلك طريقا يلتمس فيه علما سهل الله له به طريقا إلى الجنة", source: "رواه مسلم"),
        Quote(text: "كلكم راع، وكلكم مسئول عن رعيته", source: "رواه البخاري"),
        Quote(text: "الحياء لا يأتي إلا بخير", source: "رواه البخاري"),
        Quote(text: "ليس الشديد بالصرعة، إنما الشديد الذي يملك نفسه عند الغضب", source: "رواه البخاري"),
        Quote(text: "من غشنا فليس منا", source: "رواه مسلم"),
        Quote(text: "إن الله رفيق يحب الرفق في الأمر كله", source: "رواه البخاري")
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
        case .hadith: return hadith
        case .adhkar: return adhkar
        case .wisdom: return wisdom
        }
    }

    static func key(_ category: QuoteCategory) -> String { "quote.\(category.rawValue)" }

    /// Changes by itself every `minutes`, and once more for each tap.
    static func current(_ category: QuoteCategory, at date: Date, minutes: Int) -> Quote {
        let items = list(category)
        let taps = Store.defaults.integer(forKey: key(category))
        let slot = Int(date.timeIntervalSince1970 / Double(max(1, minutes) * 60))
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
