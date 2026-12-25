import CoreLocation
import SwiftUI

struct PrayerScreen: View {
    @EnvironmentObject private var model: AppModel
    @StateObject private var locator = Locator()

    var body: some View {
        NavigationStack {
            Form {
                Section { table }
                Group {
                Section("المكان") {
                    Toggle("استخدم موقعي الحالي", isOn: gps)
                    if let message = locator.message {
                        Text(message).font(.footnote).foregroundStyle(.secondary)
                    }
                    if !model.settings.useGPS {
                        Picker("المدينة", selection: $model.settings.city) {
                            ForEach(CityChoice.selectable) { Text($0.place.name).tag($0) }
                        }
                    }
                }
                Section("الحساب") {
                    Picker("الطريقة", selection: $model.settings.method) {
                        ForEach(MethodChoice.allCases) { Text($0.title).tag($0) }
                    }
                    Toggle("العصر على المذهب الحنفي", isOn: $model.settings.hanafiAsr)
                }
                Section("تعديل بالدقائق") {
                    ForEach(PrayerKind.allCases) { kind in
                        Stepper(value: $model.settings.adjustments[kind.rawValue], in: -30...30) {
                            row(kind.name(), signed(model.settings.adjustments[kind.rawValue]))
                        }
                    }
                }
                Section("التاريخ الهجري") {
                    Stepper(value: $model.settings.hijriOffset, in: -2...2) {
                        row("فرق الأيام", signed(model.settings.hijriOffset))
                    }
                }
                }
                .glassRows()
            }
            .onBackdrop()
            .navigationTitle("الصلاة")
        }
        .onChange(of: locator.fix) { _, fix in
            guard let fix else { return }
            var s = model.settings
            s.latitude = fix.latitude
            s.longitude = fix.longitude
            s.gpsName = fix.name
            s.useGPS = true
            model.settings = s
        }
    }

    private var gps: Binding<Bool> {
        Binding(
            get: { model.settings.useGPS },
            set: { on in
                if on { locator.request() } else { model.settings.useGPS = false }
            }
        )
    }

    private var table: some View {
        TimelineView(.everyMinute) { timeline in
            let style = model.style
            WidgetPreview(style: style, size: .large) {
                PrayerView(date: timeline.date, style: style, place: model.settings.place(), size: .large)
            }
            .frame(maxWidth: .infinity)
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }

    private func signed(_ n: Int) -> String { n > 0 ? "+\(n)" : "\(n)" }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary).monospacedDigit().environment(\.layoutDirection, .leftToRight)
        }
    }
}

struct LocationFix: Equatable {
    var latitude: Double
    var longitude: Double
    var name: String
}

final class Locator: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var fix: LocationFix?
    @Published var message: String?
    private let manager = CLLocationManager()
    private var wanted = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func request() {
        wanted = true
        fix = nil
        message = "جارٍ تحديد الموقع…"
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .denied, .restricted: denied()
        default: manager.requestLocation()
        }
    }

    private func denied() {
        wanted = false
        message = "الموقع مقفول. افتحه من الإعدادات أو اختر مدينة من القائمة."
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard wanted else { return }
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse: manager.requestLocation()
        case .denied, .restricted: denied()
        default: break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard wanted, let location = locations.last else { return }
        wanted = false
        CLGeocoder().reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "ar")) { [weak self] marks, _ in
            let name = marks?.first?.locality ?? marks?.first?.administrativeArea ?? "موقعي"
            DispatchQueue.main.async {
                self?.message = nil
                self?.fix = LocationFix(latitude: location.coordinate.latitude,
                                        longitude: location.coordinate.longitude, name: name)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        wanted = false
        message = "تعذّر تحديد الموقع. جرّب مرة ثانية أو اختر مدينة."
    }
}
