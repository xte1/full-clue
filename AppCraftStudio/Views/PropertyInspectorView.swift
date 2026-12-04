import SwiftUI

struct PropertyInspectorView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var inspectorTab = 0
    
    let presetColors = ["#2F80ED", "#10B981", "#EF4444", "#F59E0B", "#8B5CF6", "#EC4899", "#0F172A", "#1E293B", "#FFFFFF", "#00000000"]
    
    var body: some View {
        VStack(spacing: 8) {
            if let el = store.selectedElement {
                HStack {
                    Text("\(el.type.arabicTitle) (\(el.id))")
                        .font(.caption.bold())
                        .foregroundColor(Color(hex: "#00E5FF"))
                    Spacer()
                    Picker("", selection: $inspectorTab) {
                        Text("الأبعاد").tag(0)
                        Text("المظهر").tag(1)
                        Text("الزوايا والحدود").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 210)
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        if inspectorTab == 0 {
                            StepperCard(title: "العرض W", value: Int(el.frame.width)) { newW in
                                var copy = el; copy.frame.width = CGFloat(max(24, min(390, newW)))
                                store.updateElement(copy, recordUndo: true)
                            }
                            StepperCard(title: "الارتفاع H", value: Int(el.frame.height)) { newH in
                                var copy = el; copy.frame.height = CGFloat(max(20, min(800, newH)))
                                store.updateElement(copy, recordUndo: true)
                            }
                            Button("ملء العرض 100%") {
                                var copy = el; copy.frame.x = 16; copy.frame.width = 358
                                store.updateElement(copy, recordUndo: true)
                            }
                            .buttonStyle(.borderedProminent)
                            .font(.caption.bold())
                            
                            Button("توسيط أفقياً") {
                                var copy = el; copy.frame.x = (390 - el.frame.width) / 2
                                store.updateElement(copy, recordUndo: true)
                            }
                            .buttonStyle(.bordered)
                            .font(.caption.bold())
                        } else if inspectorTab == 1 {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("النص المعروض").font(.system(size: 10)).foregroundColor(.gray)
                                TextField("النص...", text: Binding(
                                    get: { el.style.text },
                                    set: { val in
                                        var copy = el; copy.style.text = val
                                        store.updateElement(copy)
                                    }
                                ))
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 160)
                            }
                            
                            StepperCard(title: "حجم الخط", value: Int(el.style.fontSize)) { newS in
                                var copy = el; copy.style.fontSize = CGFloat(max(10, min(64, newS)))
                                store.updateElement(copy)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("لون الخلفية").font(.system(size: 10)).foregroundColor(.gray)
                                HStack(spacing: 6) {
                                    ForEach(presetColors, id: \.self) { hex in
                                        Circle()
                                            .fill(Color(hex: hex))
                                            .frame(width: 24, height: 24)
                                            .overlay(Circle().stroke(Color.white, lineWidth: el.style.backgroundColorHex == hex ? 2 : 0.5))
                                            .onTapGesture {
                                                var copy = el; copy.style.backgroundColorHex = hex
                                                store.updateElement(copy, recordUndo: true)
                                            }
                                    }
                                }
                            }
                        } else {
                            StepperCard(title: "استدارة الحواف", value: Int(el.style.cornerRadius)) { newR in
                                var copy = el; copy.style.cornerRadius = CGFloat(max(0, min(100, newR)))
                                store.updateElement(copy)
                            }
                            StepperCard(title: "سمك الإطار", value: Int(el.style.borderWidth)) { newB in
                                var copy = el; copy.style.borderWidth = CGFloat(max(0, min(10, newB)))
                                store.updateElement(copy)
                            }
                            Toggle("تدرج لوني", isOn: Binding(
                                get: { el.style.useGradient },
                                set: { val in
                                    var copy = el; copy.style.useGradient = val
                                    store.updateElement(copy)
                                }
                            ))
                            .font(.caption)
                            .foregroundColor(.white)
                            .frame(width: 120)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                }
            } else {
                HStack {
                    Image(systemName: "hand.tap.fill")
                        .foregroundColor(Color(hex: "#00E5FF"))
                    Text("انقر على أي عنصر في الهاتف لتغيير حجمه أو خصائصه")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#94A3B8"))
                    Spacer()
                }
                .padding(14)
            }
        }
        .background(Color(hex: "#141720"))
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color(hex: "#232836")), alignment: .top)
    }
}

struct StepperCard: View {
    let title: String
    let value: Int
    let onChange: (Int) -> Void
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.gray)
            HStack(spacing: 8) {
                Button("-") { onChange(value - 4) }
                    .frame(width: 24, height: 24)
                    .background(Color(hex: "#1E2330"))
                    .cornerRadius(6)
                Text("\(value)")
                    .font(.caption.bold().monospacedDigit())
                    .frame(minWidth: 32)
                Button("+") { onChange(value + 4) }
                    .frame(width: 24, height: 24)
                    .background(Color(hex: "#1E2330"))
                    .cornerRadius(6)
            }
            .foregroundColor(.white)
        }
        .padding(8)
        .background(Color(hex: "#090B10"))
        .cornerRadius(10)
    }
}
