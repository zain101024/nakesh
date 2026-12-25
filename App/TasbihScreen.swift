import SwiftUI

struct TasbihScreen: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        let style = model.style.onDark
        ZStack {
            Backdrop()
            VStack(spacing: 20) {
                Menu {
                    ForEach(Tasbih.phrases.indices, id: \.self) { i in
                        Button(Tasbih.phrases[i]) { model.select(phrase: i) }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(Tasbih.phrases[model.phraseIndex]).font(style.font(34, bold: true))
                        Image(systemName: "chevron.down").font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(style.palette.text)
                }
                Spacer()
                Button { model.tap() } label: { ring(style) }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.impact, trigger: model.count)
                    .accessibilityLabel("تسبيحة، العدد \(model.count)")
                Spacer()
                HStack {
                    Text(verbatim: "اليوم: \(style.digits(model.today))").font(style.ui(16)).foregroundStyle(style.palette.soft)
                    Spacer()
                    Button { model.resetCounter() } label: {
                        Label("تصفير", systemImage: "arrow.counterclockwise").foregroundStyle(style.palette.accent)
                    }
                }
            }
            .padding(28)
        }
        .modifier(ClearTabBar())
    }

    private func ring(_ style: WidgetStyle) -> some View {
        let inRound = model.count == 0 ? 0 : (model.count - 1) % Tasbih.target + 1
        return ZStack {
            GlassPane(style: style, shape: Circle()).padding(26)
            BeadRing(style: style, filled: inRound)
            Text(style.digits(model.count)).font(style.ui(88, .thin)).foregroundStyle(style.palette.fade)
                .lineLimit(1).minimumScaleFactor(0.4).padding(60)
        }
        .frame(maxWidth: 320, maxHeight: 320)
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Circle())
    }
}
