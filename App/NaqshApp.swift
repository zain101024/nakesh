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
                .tint(model.style.palette.accent)
                .preferredColorScheme(model.style.palette.isDark ? .dark : .light)
                .onChange(of: phase) { _, new in
                    if new == .active { model.refreshCounter() }
                    if new == .background { WidgetCenter.shared.reloadAllTimelines() }
                }
        }
    }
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

/// The themed glass backdrop, edge to edge behind every screen.
struct Backdrop: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        ThemeBackground(style: model.style, fullScreen: true).ignoresSafeArea()
    }
}

extension View {
    /// Clears the system's opaque layers so the backdrop fills the whole screen.
    func onBackdrop() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background { Backdrop() }
            .toolbarBackground(.hidden, for: .navigationBar)
            .modifier(ClearTabBar())
    }

    func glassRows() -> some View {
        listRowBackground(Rectangle().fill(.ultraThinMaterial))
    }
}

/// iOS 26 draws its own glass tab bar; earlier systems get a thin material.
struct ClearTabBar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
        } else {
            content.toolbarBackground(.ultraThinMaterial, for: .tabBar)
        }
    }
}

/// Draws a widget exactly as on the home screen, sized so a medium one spans the screen.
struct WidgetPreview<Content: View>: View {
    let style: WidgetStyle
    let size: WSize
    @ViewBuilder let content: () -> Content

    static var scale: CGFloat {
        let width = min(UIScreen.main.bounds.width, 500)
        return (width - 32) / WSize.medium.frame.width
    }

    var body: some View {
        let k = Self.scale
        content()
            .padding(14)
            .frame(width: size.frame.width, height: size.frame.height)
            .background { ThemeBackground(style: style) }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .scaleEffect(k)
            .frame(width: size.frame.width * k, height: size.frame.height * k)
            .shadow(color: .black.opacity(0.22), radius: 14, y: 8)
            .allowsHitTesting(false)
    }
}
