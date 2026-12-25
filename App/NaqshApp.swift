import SwiftUI
import WidgetKit

@main
struct NaqshApp: App {
    @StateObject private var model = AppModel()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .tint(Theme.brand)
                .onChange(of: phase) { _, new in
                    if new == .active { model.refreshCounter() }
                    if new == .background { WidgetCenter.shared.reloadAllTimelines() }
                }
        }
    }
}

enum Theme {
    static let brand = Color(hex: 0x0F7C80)
}

@MainActor
final class AppModel: ObservableObject {
    @Published var settings: AppSettings {
        didSet {
            guard settings != oldValue else { return }
            settings.save()
            scheduleReload()
        }
    }
    @Published private(set) var count = Tasbih.count
    @Published private(set) var phraseIndex = Tasbih.phraseIndex
    @Published private(set) var today = Tasbih.total(on: Date())
    private var reload: Task<Void, Never>?

    init() { settings = AppSettings.load() }

    var style: WidgetStyle { WidgetStyle(settings: settings) }

    private func scheduleReload() {
        reload?.cancel()
        reload = Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            if !Task.isCancelled { WidgetCenter.shared.reloadAllTimelines() }
        }
    }

    func refreshCounter() {
        count = Tasbih.count
        phraseIndex = Tasbih.phraseIndex
        today = Tasbih.total(on: Date())
    }
    func tap() { Tasbih.add(); refreshCounter() }
    func resetCounter() { Tasbih.reset(); refreshCounter() }
    func select(phrase: Int) {
        Tasbih.phraseIndex = phrase
        Tasbih.reset()
        refreshCounter()
    }
}

struct RootView: View {
    /// `-tab 2` on launch opens a given tab; used for automated screenshots.
    @State private var tab = UserDefaults.standard.integer(forKey: "tab")

    var body: some View {
        TabView(selection: $tab) {
            GalleryView().tabItem { Label("الويدجز", systemImage: "square.grid.2x2.fill") }.tag(0)
            StudioView().tabItem { Label("الاستوديو", systemImage: "paintpalette.fill") }.tag(1)
            PrayerScreen().tabItem { Label("الصلاة", systemImage: "moon.stars.fill") }.tag(2)
            TasbihScreen().tabItem { Label("السبحة", systemImage: "circle.dotted.circle") }.tag(3)
        }
    }
}

/// Draws a widget at its real size on the themed background.
struct WidgetPreview<Content: View>: View {
    let style: WidgetStyle
    let size: WSize
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(width: size.frame.width, height: size.frame.height)
            .background(ThemeBackground(style: style))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.14), radius: 10, y: 5)
            .allowsHitTesting(false)
    }
}
