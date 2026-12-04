import SwiftUI

struct CanvasEngineView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var canvasScale: CGFloat = 0.82
    @State private var showCenterGuideX = false
    @State private var showCenterGuideY = false
    @State private var activeDimensionText: String? = nil
    
    let refW: CGFloat = 390
    let refH: CGFloat = 844
    
    var body: some View {
        ZStack {
            Color(hex: "#090B10")
                .onTapGesture { store.selectedElementId = nil }
            
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    Button(action: { canvasScale = max(0.5, canvasScale - 0.1) }) {
                        Image(systemName: "minus.magnifyingglass")
                    }
                    Text("\(Int(canvasScale * 100))%")
                        .font(.caption.monospacedDigit())
                    Button(action: { canvasScale = min(1.3, canvasScale + 0.1) }) {
                        Image(systemName: "plus.magnifyingglass")
                    }
                    
                    if store.selectedElementId != nil {
                        Divider().frame(height: 16)
                        Button(action: { store.swapElementOrder(direction: -1) }) {
                            Label("تبديل للخلف", systemImage: "arrow.up.arrow.down")
                                .font(.caption2)
                        }
                        Button(action: { store.swapElementOrder(direction: 1) }) {
                            Label("تبديل للأمام", systemImage: "arrow.down.arrow.up")
                                .font(.caption2)
                        }
                        Button(action: { store.duplicateSelectedElement() }) {
                            Image(systemName: "plus.square.on.square")
                        }
                        Button(action: { store.deleteSelectedElement() }) {
                            Image(systemName: "trash")
                                .foregroundColor(Color(hex: "#EF4444"))
                        }
                    }
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(hex: "#141720"))
                .cornerRadius(10)
                
                if let dim = activeDimensionText {
                    Text(dim)
                        .font(.caption.bold().monospacedDigit())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#00E5FF"))
                        .foregroundColor(.black)
                        .cornerRadius(6)
                }
                
                GeometryReader { geo in
                    let fitScale = min((geo.size.width - 24) / refW, (geo.size.height - 16) / refH) * canvasScale
                    
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 36)
                            .fill(Color(hex: store.currentScreen?.backgroundColorHex ?? "#0F172A"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 36)
                                    .stroke(Color(hex: "#2D3548"), lineWidth: 4)
                            )
                            .shadow(color: .black.opacity(0.6), radius: 20)
                            .onTapGesture { store.selectedElementId = nil }
                        
                        if showCenterGuideX {
                            Rectangle()
                                .fill(Color(hex: "#00E5FF"))
                                .frame(width: 1, height: refH)
                                .position(x: refW / 2, y: refH / 2)
                        }
                        if showCenterGuideY {
                            Rectangle()
                                .fill(Color(hex: "#00E5FF"))
                                .frame(width: refW, height: 1)
                                .position(x: refW / 2, y: refH / 2)
                        }
                        
                        if let elements = store.currentScreen?.elements {
                            ForEach(elements) { element in
                                if element.visible {
                                    CanvasElementNode(
                                        element: element,
                                        isSelected: store.selectedElementId == element.id,
                                        onSelect: { store.selectedElementId = element.id },
                                        onUpdate: { updated, showGuides in
                                            var el = updated
                                            let centerX = el.frame.x + el.frame.width / 2
                                            if abs(centerX - refW / 2) < 6 {
                                                el.frame.x = (refW - el.frame.width) / 2
                                                showCenterGuideX = showGuides
                                            } else {
                                                showCenterGuideX = false
                                            }
                                            let centerY = el.frame.y + el.frame.height / 2
                                            if abs(centerY - refH / 2) < 6 {
                                                el.frame.y = (refH - el.frame.height) / 2
                                                showCenterGuideY = showGuides
                                            } else {
                                                showCenterGuideY = false
                                            }
                                            activeDimensionText = showGuides ? "X:\(Int(el.frame.x)) Y:\(Int(el.frame.y)) | W:\(Int(el.frame.width))×H:\(Int(el.frame.height))" : nil
                                            store.updateElement(el, recordUndo: false)
                                        },
                                        onDragEnded: {
                                            showCenterGuideX = false
                                            showCenterGuideY = false
                                            activeDimensionText = nil
                                            store.recordSnapshot()
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .frame(width: refW, height: refH)
                    .scaleEffect(fitScale)
                    .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .padding(.vertical, 6)
        }
    }
}

struct CanvasElementNode: View {
    let element: CanvasElement
    let isSelected: Bool
    let onSelect: () -> Void
    let onUpdate: (CanvasElement, Bool) -> Void
    let onDragEnded: () -> Void
    
    @State private var startFrame: ElementFrame? = nil
    
    var body: some View {
        ZStack {
            WidgetVisualRenderer(element: element, overrideText: nil, overrideBg: nil)
                .frame(width: element.frame.width, height: element.frame.height)
                .contentShape(Rectangle())
                .onTapGesture { onSelect() }
                .gesture(
                    DragGesture()
                        .onChanged { val in
                            guard !element.locked else { return }
                            if startFrame == nil { startFrame = element.frame; onSelect() }
                            var copy = element
                            copy.frame.x = max(0, min(390 - copy.frame.width, (startFrame?.x ?? 0) + val.translation.width))
                            copy.frame.y = max(0, min(844 - copy.frame.height, (startFrame?.y ?? 0) + val.translation.height))
                            onUpdate(copy, true)
                        }
                        .onEnded { _ in
                            startFrame = nil
                            onDragEnded()
                        }
                )
            
            if isSelected {
                Rectangle()
                    .stroke(Color(hex: "#00E5FF"), lineWidth: 2)
                    .frame(width: element.frame.width, height: element.frame.height)
                    .allowsHitTesting(false)
                
                ResizeHandleView(alignment: .topLeading, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .topTrailing, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .bottomLeading, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .bottomTrailing, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .top, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .bottom, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .leading, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
                ResizeHandleView(alignment: .trailing, element: element, onUpdate: onUpdate, onEnded: onDragEnded)
            }
        }
        .frame(width: element.frame.width, height: element.frame.height)
        .position(x: element.frame.x + element.frame.width / 2, y: element.frame.y + element.frame.height / 2)
    }
}

struct ResizeHandleView: View {
    let alignment: Alignment
    let element: CanvasElement
    let onUpdate: (CanvasElement, Bool) -> Void
    let onEnded: () -> Void
    
    @State private var initialFrame: ElementFrame? = nil
    
    var offsetPoint: CGPoint {
        let hw = element.frame.width / 2
        let hh = element.frame.height / 2
        switch alignment {
        case .topLeading: return CGPoint(x: -hw, y: -hh)
        case .topTrailing: return CGPoint(x: hw, y: -hh)
        case .bottomLeading: return CGPoint(x: -hw, y: hh)
        case .bottomTrailing: return CGPoint(x: hw, y: hh)
        case .top: return CGPoint(x: 0, y: -hh)
        case .bottom: return CGPoint(x: 0, y: hh)
        case .leading: return CGPoint(x: -hw, y: 0)
        case .trailing: return CGPoint(x: hw, y: 0)
        default: return .zero
        }
    }
    
    var body: some View {
        Circle()
            .fill(Color.white)
            .overlay(Circle().stroke(Color(hex: "#00E5FF"), lineWidth: 2.5))
            .frame(width: 14, height: 14)
            .offset(x: offsetPoint.x, y: offsetPoint.y)
            .gesture(
                DragGesture()
                    .onChanged { val in
                        if initialFrame == nil { initialFrame = element.frame }
                        guard let base = initialFrame else { return }
                        var copy = element
                        let dx = val.translation.width
                        let dy = val.translation.height
                        
                        if alignment == .trailing || alignment == .topTrailing || alignment == .bottomTrailing {
                            copy.frame.width = max(24, base.width + dx)
                        }
                        if alignment == .leading || alignment == .topLeading || alignment == .bottomLeading {
                            let newW = max(24, base.width - dx)
                            copy.frame.x = base.x + (base.width - newW)
                            copy.frame.width = newW
                        }
                        if alignment == .bottom || alignment == .bottomLeading || alignment == .bottomTrailing {
                            copy.frame.height = max(20, base.height + dy)
                        }
                        if alignment == .top || alignment == .topLeading || alignment == .topTrailing {
                            let newH = max(20, base.height - dy)
                            copy.frame.y = base.y + (base.height - newH)
                            copy.frame.height = newH
                        }
                        onUpdate(copy, true)
                    }
                    .onEnded { _ in
                        initialFrame = nil
                        onEnded()
                    }
            )
    }
}

struct WidgetVisualRenderer: View {
    let element: CanvasElement
    let overrideText: String?
    let overrideBg: String?
    
    var body: some View {
        let displayText = overrideText ?? element.style.text
        let bgHex = overrideBg ?? element.style.backgroundColorHex
        
        Group {
            switch element.type {
            case .heading, .text:
                Text(displayText)
                    .font(.system(size: element.style.fontSize, weight: element.style.isBold ? .bold : .regular))
                    .foregroundColor(Color(hex: element.style.textColorHex))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(hex: bgHex))
                    .cornerRadius(element.style.cornerRadius)
                
            case .button:
                HStack(spacing: 8) {
                    if !element.style.iconName.isEmpty {
                        Image(systemName: element.style.iconName)
                    }
                    Text(displayText)
                }
                .font(.system(size: element.style.fontSize, weight: element.style.isBold ? .bold : .semibold))
                .foregroundColor(Color(hex: element.style.textColorHex))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    Group {
                        if element.style.useGradient {
                            LinearGradient(colors: [Color(hex: bgHex), Color(hex: element.style.gradientEndHex)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        } else {
                            Color(hex: bgHex)
                        }
                    }
                )
                .cornerRadius(element.style.cornerRadius)
                
            case .iconButton, .fab:
                Image(systemName: element.style.iconName.isEmpty ? "plus" : element.style.iconName)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(hex: bgHex))
                    .clipShape(Circle())
                
            case .textField, .passwordField, .textArea:
                HStack {
                    Text(displayText.isEmpty ? element.style.placeholder : displayText)
                        .foregroundColor(displayText.isEmpty ? .gray : Color(hex: element.style.textColorHex))
                        .font(.system(size: element.style.fontSize))
                    Spacer()
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: bgHex))
                .cornerRadius(element.style.cornerRadius)
                .overlay(RoundedRectangle(cornerRadius: element.style.cornerRadius).stroke(Color(hex: "#334155"), lineWidth: 1))
                
            case .toggleSwitch:
                HStack {
                    Text(displayText.isEmpty ? "خيار التفعيل" : displayText)
                        .foregroundColor(.white)
                    Spacer()
                    Toggle("", isOn: .constant(element.style.toggleState))
                        .labelsHidden()
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: "#1E2330"))
                .cornerRadius(12)
                
            case .slider:
                Slider(value: .constant(element.style.sliderValue))
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
            case .progressBar:
                ProgressView(value: 0.65)
                    .tint(Color(hex: bgHex))
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
            case .imageView:
                ZStack {
                    RoundedRectangle(cornerRadius: element.style.cornerRadius)
                        .fill(Color(hex: "#1E293B"))
                    VStack(spacing: 6) {
                        Image(systemName: "photo.fill")
                            .font(.largeTitle)
                            .foregroundColor(Color(hex: "#38BDF8"))
                        Text("صورة")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
            default:
                RoundedRectangle(cornerRadius: element.style.cornerRadius)
                    .fill(Color(hex: bgHex))
                    .overlay(
                        Text(element.type.arabicTitle)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    )
            }
        }
        .opacity(element.style.opacity)
        .overlay(
            RoundedRectangle(cornerRadius: element.style.cornerRadius)
                .stroke(Color(hex: element.style.borderColorHex), lineWidth: element.style.borderWidth)
        )
    }
}
