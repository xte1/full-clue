import Foundation
import SwiftUI
import Combine

@MainActor
class ProjectStore: ObservableObject {
    @Published var projects: [AppProject] = []
    @Published var activeProject: AppProject?
    @Published var activeScreenIndex: Int = 0
    @Published var selectedElementId: String?
    @Published var selectedTab: Int = 0
    
    // Undo / Redo Stacks
    @Published var undoStack: [AppProject] = []
    @Published var redoStack: [AppProject] = []
    
    // Live Simulator Runtime State
    @Published var runtimeTexts: [String: String] = [:]
    @Published var runtimeBgColors: [String: String] = [:]
    @Published var runtimeVisibility: [String: Bool] = [:]
    @Published var runtimeVariables: [String: String] = [:]
    @Published var runtimeToast: String? = nil
    @Published var runtimeLogs: [String] = []
    @Published var runtimeCurrentScreenIndex: Int = 0
    
    private let storageKey = "appcraft_saved_projects_v1"
    
    init() {
        loadProjects()
        if projects.isEmpty {
            let starter = Self.createDefaultProject()
            projects = [starter]
            saveProjects()
        }
    }
    
    var currentScreen: AppScreen? {
        guard let proj = activeProject, proj.screens.indices.contains(activeScreenIndex) else { return nil }
        return proj.screens[activeScreenIndex]
    }
    
    var selectedElement: CanvasElement? {
        guard let screen = currentScreen, let id = selectedElementId else { return nil }
        return screen.elements.first(where: { $0.id == id })
    }
    
    func openProject(_ project: AppProject) {
        activeProject = project
        activeScreenIndex = 0
        selectedElementId = nil
        undoStack.removeAll()
        redoStack.removeAll()
        resetSimulator()
    }
    
    func closeProject() {
        saveActiveProject()
        activeProject = nil
        selectedElementId = nil
    }
    
    func recordSnapshot() {
        guard let proj = activeProject else { return }
        undoStack.append(proj)
        if undoStack.count > 50 { undoStack.removeFirst() }
        redoStack.removeAll()
    }
    
    func undo() {
        guard let current = activeProject, let previous = undoStack.popLast() else { return }
        redoStack.append(current)
        activeProject = previous
        saveActiveProject()
    }
    
    func redo() {
        guard let current = activeProject, let next = redoStack.popLast() else { return }
        undoStack.append(current)
        activeProject = next
        saveActiveProject()
    }
    
    func saveActiveProject() {
        guard let proj = activeProject else { return }
        if let idx = projects.firstIndex(where: { $0.id == proj.id }) {
            projects[idx] = proj
        } else {
            projects.append(proj)
        }
        saveProjects()
    }
    
    func saveProjects() {
        if let data = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    func loadProjects() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([AppProject].self, from: data) {
            projects = decoded
        }
    }
    
    func createNewProject(name: String, bundleId: String, direction: String) {
        var proj = Self.createDefaultProject()
        proj.id = UUID().uuidString
        proj.name = name.isEmpty ? "تطبيق جديد" : name
        proj.bundleId = bundleId.isEmpty ? "com.appcraft.newapp" : bundleId
        proj.direction = direction
        projects.insert(proj, at: 0)
        saveProjects()
        openProject(proj)
    }
    
    func deleteProject(_ project: AppProject) {
        projects.removeAll { $0.id == project.id }
        saveProjects()
    }
    
    func addScreen(name: String) {
        guard activeProject != nil else { return }
        recordSnapshot()
        let newScreen = AppScreen(
            name: name.isEmpty ? "شاشة \((activeProject?.screens.count ?? 0) + 1)" : name,
            isInitial: false,
            backgroundColorHex: "#0F172A",
            elements: [],
            variables: [],
            blocks: []
        )
        activeProject?.screens.append(newScreen)
        activeScreenIndex = (activeProject?.screens.count ?? 1) - 1
        selectedElementId = nil
        saveActiveProject()
    }
    
    func deleteCurrentScreen() {
        guard activeProject != nil, activeProject!.screens.count > 1,
              activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        activeProject!.screens.remove(at: activeScreenIndex)
        activeScreenIndex = max(0, activeScreenIndex - 1)
        selectedElementId = nil
        saveActiveProject()
    }
    
    func addElement(_ type: ElementType) {
        guard activeProject != nil, activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        let count = activeProject!.screens[activeScreenIndex].elements.count + 1
        let id = "\(type.rawValue.lowercased())_\(count)"
        
        var defaultW: CGFloat = 240
        var defaultH: CGFloat = 52
        var defaultText = type.arabicTitle
        var bgHex = "#2F80ED"
        let textHex = "#FFFFFF"
        
        switch type {
        case .heading:
            defaultW = 320; defaultH = 44; defaultText = "عنوان رئيسي جديد"; bgHex = "#00000000"
        case .text:
            defaultW = 300; defaultH = 36; defaultText = "نص توضيحي قابل للتعديل"; bgHex = "#00000000"
        case .button:
            defaultW = 260; defaultH = 54; defaultText = "اضغط هنا"; bgHex = "#2F80ED"
        case .iconButton, .fab:
            defaultW = 56; defaultH = 56; defaultText = ""; bgHex = "#10B981"
        case .textField, .passwordField:
            defaultW = 300; defaultH = 50; defaultText = ""; bgHex = "#1E293B"
        case .textArea:
            defaultW = 300; defaultH = 110; defaultText = ""; bgHex = "#1E293B"
        case .cardView, .vStack, .hStack, .gridLayout:
            defaultW = 330; defaultH = 150; defaultText = ""; bgHex = "#1E2330"
        case .imageView:
            defaultW = 280; defaultH = 160; defaultText = ""; bgHex = "#1E293B"
        case .divider:
            defaultW = 320; defaultH = 2; defaultText = ""; bgHex = "#334155"
        default:
            break
        }
        
        let offsetY = CGFloat(60 + (count * 28) % 450)
        let newEl = CanvasElement(
            id: id,
            type: type,
            zIndex: count,
            frame: ElementFrame(x: (390 - defaultW) / 2, y: offsetY, width: defaultW, height: defaultH),
            style: ElementStyle(text: defaultText, fontSize: type == .heading ? 24 : 16, isBold: type == .heading || type == .button, textColorHex: textHex, backgroundColorHex: bgHex)
        )
        activeProject!.screens[activeScreenIndex].elements.append(newEl)
        selectedElementId = newEl.id
        saveActiveProject()
    }
    
    func updateElement(_ updated: CanvasElement, recordUndo: Bool = false) {
        guard activeProject != nil,
              activeProject!.screens.indices.contains(activeScreenIndex),
              let idx = activeProject!.screens[activeScreenIndex].elements.firstIndex(where: { $0.id == updated.id }) else { return }
        if recordUndo { recordSnapshot() }
        activeProject!.screens[activeScreenIndex].elements[idx] = updated
        saveActiveProject()
    }
    
    func deleteSelectedElement() {
        guard let id = selectedElementId, activeProject != nil,
              activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        activeProject!.screens[activeScreenIndex].elements.removeAll { $0.id == id }
        selectedElementId = nil
        saveActiveProject()
    }
    
    func duplicateSelectedElement() {
        guard let el = selectedElement, activeProject != nil,
              activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        var copy = el
        copy.id = "\(el.type.rawValue.lowercased())_\(Int.random(in: 100...999))"
        copy.frame.x = min(el.frame.x + 16, 390 - el.frame.width)
        copy.frame.y = min(el.frame.y + 24, 844 - el.frame.height)
        copy.zIndex += 1
        activeProject!.screens[activeScreenIndex].elements.append(copy)
        selectedElementId = copy.id
        saveActiveProject()
    }
    
    func swapElementOrder(direction: Int) {
        guard let id = selectedElementId, activeProject != nil,
              activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        var list = activeProject!.screens[activeScreenIndex].elements
        guard let idx = list.firstIndex(where: { $0.id == id }) else { return }
        let targetIdx = idx + direction
        guard list.indices.contains(targetIdx) else { return }
        recordSnapshot()
        
        let tempFrame = list[idx].frame
        list[idx].frame = list[targetIdx].frame
        list[targetIdx].frame = tempFrame
        list.swapAt(idx, targetIdx)
        
        activeProject!.screens[activeScreenIndex].elements = list
        saveActiveProject()
    }
    
    func addBlock(_ block: LogicBlock) {
        guard activeProject != nil, activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        activeProject!.screens[activeScreenIndex].blocks.append(block)
        saveActiveProject()
    }
    
    func removeBlock(id: String) {
        guard activeProject != nil, activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        activeProject!.screens[activeScreenIndex].blocks.removeAll { $0.id == id }
        saveActiveProject()
    }
    
    func addVariable(name: String, type: String, initial: String) {
        guard activeProject != nil, activeProject!.screens.indices.contains(activeScreenIndex) else { return }
        recordSnapshot()
        let v = ProjectVariable(name: name, type: type, initialValue: initial)
        activeProject!.screens[activeScreenIndex].variables.append(v)
        saveActiveProject()
    }
    
    // MARK: - Live Runtime Interpreter
    func resetSimulator() {
        runtimeTexts.removeAll()
        runtimeBgColors.removeAll()
        runtimeVisibility.removeAll()
        runtimeVariables.removeAll()
        runtimeLogs = ["[System] تم تشغيل المحاكي الفوري بنجاح."]
        runtimeCurrentScreenIndex = 0
        
        guard let proj = activeProject else { return }
        for screen in proj.screens {
            for v in screen.variables {
                runtimeVariables[v.name] = v.initialValue
            }
            for el in screen.elements {
                runtimeTexts[el.id] = el.style.text
                runtimeBgColors[el.id] = el.style.backgroundColorHex
                runtimeVisibility[el.id] = el.visible
            }
        }
        executeTrigger(opcode: .eventOnScreenCreate, elementId: nil)
    }
    
    func triggerElementClick(_ elementId: String) {
        runtimeLogs.append("[Event] النقر على: \(elementId)")
        executeTrigger(opcode: .eventOnClick, elementId: elementId)
    }
    
    private func executeTrigger(opcode: BlockOpcode, elementId: String?) {
        guard let proj = activeProject, proj.screens.indices.contains(runtimeCurrentScreenIndex) else { return }
        let blocks = proj.screens[runtimeCurrentScreenIndex].blocks
        var activeChain = false
        
        for blk in blocks {
            if blk.opcode == .eventOnClick || blk.opcode == .eventOnScreenCreate {
                if blk.opcode == opcode && (elementId == nil || blk.targetElementId == elementId || blk.targetElementId.isEmpty) {
                    activeChain = true
                } else {
                    activeChain = false
                }
                continue
            }
            
            guard activeChain else { continue }
            
            switch blk.opcode {
            case .uiSetText:
                let resolved = resolveVariables(in: blk.param1)
                runtimeTexts[blk.targetElementId] = resolved
                runtimeLogs.append("[UI] تغيير نص \(blk.targetElementId) -> \(resolved)")
            case .uiSetBgColor:
                runtimeBgColors[blk.targetElementId] = blk.param1
                runtimeLogs.append("[UI] تغيير لون \(blk.targetElementId) -> \(blk.param1)")
            case .uiSetVisible:
                let vis = blk.param1.lowercased() != "false" && blk.param1 != "مخفي"
                runtimeVisibility[blk.targetElementId] = vis
            case .uiShowToast:
                let msg = resolveVariables(in: blk.param1)
                runtimeToast = msg
                runtimeLogs.append("[Toast] \(msg)")
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    if self.runtimeToast == msg { self.runtimeToast = nil }
                }
            case .varSet:
                runtimeVariables[blk.param1] = resolveVariables(in: blk.param2)
                runtimeLogs.append("[Var] \(blk.param1) = \(runtimeVariables[blk.param1] ?? "")")
            case .varIncrement:
                let cur = Double(runtimeVariables[blk.param1] ?? "0") ?? 0
                let delta = Double(blk.param2) ?? 1
                let res = cur + delta
                let formatted = res.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(res)) : String(res)
                runtimeVariables[blk.param1] = formatted
                runtimeLogs.append("[Var] \(blk.param1) += \(delta) -> \(formatted)")
            case .screenNavigate:
                if let targetIdx = proj.screens.firstIndex(where: { $0.name == blk.param1 || $0.id == blk.param1 }) {
                    runtimeCurrentScreenIndex = targetIdx
                    runtimeLogs.append("[Nav] الانتقال إلى شاشة: \(blk.param1)")
                }
            case .screenOpenURL:
                if let url = URL(string: blk.param1) {
                    UIApplication.shared.open(url)
                }
            case .deviceVibrate:
                let gen = UIImpactFeedbackGenerator(style: .medium)
                gen.impactOccurred()
                runtimeLogs.append("[Device] اهتزاز تفاعلي")
            case .deviceCopy:
                UIPasteboard.general.string = resolveVariables(in: blk.param1)
                runtimeLogs.append("[Device] تم النسخ للحافظة")
            case .storageSave:
                UserDefaults.standard.set(resolveVariables(in: blk.param2), forKey: "sim_\(blk.param1)")
                runtimeLogs.append("[Storage] حفظ \(blk.param1)")
            case .networkHttpGet:
                runtimeLogs.append("[HTTP GET] جاري الاتصال بـ \(blk.param1)...")
            default:
                break
            }
        }
    }
    
    private func resolveVariables(in text: String) -> String {
        var result = text
        for (k, v) in runtimeVariables {
            result = result.replacingOccurrences(of: "{\(k)}", with: v)
            result = result.replacingOccurrences(of: "$\(k)", with: v)
        }
        return result
    }
    
    static func createDefaultProject() -> AppProject {
        let lbl = CanvasElement(
            id: "lbl_welcome",
            type: .heading,
            zIndex: 1,
            frame: ElementFrame(x: 24, y: 90, width: 342, height: 50),
            style: ElementStyle(text: "مرحباً بك في AppCraft", fontSize: 26, isBold: true, textColorHex: "#F8FAFC", backgroundColorHex: "#00000000")
        )
        let sub = CanvasElement(
            id: "lbl_counter",
            type: .text,
            zIndex: 2,
            frame: ElementFrame(x: 45, y: 155, width: 300, height: 40),
            style: ElementStyle(text: "عدد الضغطات: 0", fontSize: 18, isBold: false, textColorHex: "#38BDF8", backgroundColorHex: "#00000000")
        )
        let btn = CanvasElement(
            id: "btn_primary",
            type: .button,
            zIndex: 3,
            frame: ElementFrame(x: 45, y: 230, width: 300, height: 56),
            style: ElementStyle(text: "اضغط للتجربة الحية", iconName: "sparkles", fontSize: 18, isBold: true, textColorHex: "#FFFFFF", backgroundColorHex: "#2F80ED", useGradient: true, gradientEndHex: "#1D4ED8", cornerRadius: 16)
        )
        
        let homeScreen = AppScreen(
            name: "الرئيسية",
            isInitial: true,
            backgroundColorHex: "#0F172A",
            elements: [lbl, sub, btn],
            variables: [ProjectVariable(name: "العداد", type: "number", initialValue: "0")],
            blocks: [
                LogicBlock(opcode: .eventOnClick, targetElementId: "btn_primary"),
                LogicBlock(opcode: .varIncrement, param1: "العداد", param2: "1"),
                LogicBlock(opcode: .uiSetText, targetElementId: "lbl_counter", param1: "عدد الضغطات: {العداد}"),
                LogicBlock(opcode: .deviceVibrate),
                LogicBlock(opcode: .uiShowToast, param1: "تم التحديث بنجاح! ({العداد})")
            ]
        )
        
        return AppProject(
            name: "تطبيقي الأول",
            bundleId: "com.appcraft.firstapp",
            screens: [homeScreen]
        )
    }
}
