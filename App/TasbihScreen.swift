import SwiftUI

struct TasbihScreen: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        let style = model.style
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
                    Text(verbatim: "اليوم: \(style.digits(model.today))").font(style.font(18)).foregroundStyle(style.palette.soft)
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
        let fraction = Double(inRound) / Double(Tasbih.target)
        return ZStack {
            GlassPane(style: style, shape: Circle())
            Circle().stroke(style.palette.faint, lineWidth: 16)
            Circle().trim(from: 0, to: fraction)
                .stroke(style.palette.accent, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .environment(\.layoutDirection, .leftToRight)
                .animation(.snappy, value: fraction)
            StarShape().stroke(style.palette.accent.opacity(0.35), lineWidth: 1).padding(30)
            Text(style.digits(model.count)).font(style.font(84, bold: true)).foregroundStyle(style.palette.text)
                .lineLimit(1).minimumScaleFactor(0.4).padding(60)
        }
        .frame(maxWidth: 280, maxHeight: 280)
        .contentShape(Circle())
    }
}
