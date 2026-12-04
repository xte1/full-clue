import SwiftUI

struct LivePreviewView: View {
    @EnvironmentObject var store: ProjectStore
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("المعاينة التفاعلية الحية")
                    .font(.subheadline.bold())
                    .foregroundColor(Color(hex: "#10B981"))
                Spacer()
                Button(action: { store.resetSimulator() }) {
                    Label("إعادة تشغيل", systemImage: "arrow.clockwise")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "#1E2330"))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 14)
            
            GeometryReader { geo in
                let fitScale = min((geo.size.width - 24) / 390, (geo.size.height - 10) / 844) * 0.88
                
                ZStack(alignment: .topLeading) {
                    let screen = store.activeProject?.screens[safe: store.runtimeCurrentScreenIndex] ?? store.currentScreen
                    
                    RoundedRectangle(cornerRadius: 36)
                        .fill(Color(hex: screen?.backgroundColorHex ?? "#0F172A"))
                        .overlay(RoundedRectangle(cornerRadius: 36).stroke(Color(hex: "#10B981"), lineWidth: 3))
                    
                    if let elements = screen?.elements {
                        ForEach(elements) { el in
                            let isVis = store.runtimeVisibility[el.id] ?? el.visible
                            if isVis {
                                WidgetVisualRenderer(
                                    element: el,
                                    overrideText: store.runtimeTexts[el.id],
                                    overrideBg: store.runtimeBgColors[el.id]
                                )
                                .frame(width: el.frame.width, height: el.frame.height)
                                .position(x: el.frame.x + el.frame.width / 2, y: el.frame.y + el.frame.height / 2)
                                .onTapGesture {
                                    store.triggerElementClick(el.id)
                                }
                            }
                        }
                    }
                    
                    if let toast = store.runtimeToast {
                        VStack {
                            Spacer()
                            Text(toast)
                                .font(.subheadline.bold())
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.black.opacity(0.85))
                                .foregroundColor(.white)
                                .cornerRadius(20)
                                .padding(.bottom, 40)
                        }
                        .frame(width: 390, height: 844)
                    }
                }
                .frame(width: 390, height: 844)
                .scaleEffect(fitScale)
                .frame(width: geo.size.width, height: geo.size.height)
            }
            
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(store.runtimeLogs, id: \.self) { log in
                        Text(log)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(hex: "#00E5FF"))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
            }
            .frame(height: 85)
            .background(Color(hex: "#141720"))
            .cornerRadius(10)
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
        }
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
