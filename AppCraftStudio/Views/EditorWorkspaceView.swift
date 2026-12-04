import SwiftUI

struct EditorWorkspaceView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var showAllWidgets = false
    @State private var showAddScreenAlert = false
    @State private var newScreenName = ""
    
    let tabs = ["التصميم", "البلوكات", "المعاينة", "الملفات", "التصدير"]
    
    var body: some View {
        VStack(spacing: 0) {
            // 1. Top Header Bar
            HStack(spacing: 12) {
                Button(action: { store.closeProject() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 34, height: 34)
                        .background(Color(hex: "#1E2330"))
                        .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.activeProject?.name ?? "مشروع")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text(store.activeProject?.bundleId ?? "")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .foregroundColor(store.undoStack.isEmpty ? .gray : .white)
                        .frame(width: 34, height: 34)
                        .background(Color(hex: "#1E2330"))
                        .clipShape(Circle())
                }
                .disabled(store.undoStack.isEmpty)
                
                Button(action: { store.redo() }) {
                    Image(systemName: "arrow.uturn.forward")
                        .foregroundColor(store.redoStack.isEmpty ? .gray : .white)
                        .frame(width: 34, height: 34)
                        .background(Color(hex: "#1E2330"))
                        .clipShape(Circle())
                }
                .disabled(store.redoStack.isEmpty)
                
                Button(action: {
                    store.saveActiveProject()
                    let gen = UINotificationFeedbackGenerator()
                    gen.notificationOccurred(.success)
                }) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Color(hex: "#2F80ED"))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color(hex: "#141720"))
            
            // 2. Main 5-Mode Switcher
            HStack(spacing: 4) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Button(action: {
                        store.selectedTab = index
                        if index == 2 { store.resetSimulator() }
                    }) {
                        Text(tabs[index])
                            .font(.system(size: 12, weight: store.selectedTab == index ? .bold : .medium))
                            .foregroundColor(store.selectedTab == index ? .white : Color(hex: "#94A3B8"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(store.selectedTab == index ? Color(hex: "#2F80ED") : Color.clear)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(4)
            .background(Color(hex: "#141720"))
            .cornerRadius(12)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            
            // 3. Screen Selector Bar
            if let screens = store.activeProject?.screens {
                HStack(spacing: 8) {
                    Menu {
                        ForEach(Array(screens.enumerated()), id: \.element.id) { idx, scr in
                            Button(scr.name) {
                                store.activeScreenIndex = idx
                                store.selectedElementId = nil
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "rectangle.stack.fill")
                                .foregroundColor(Color(hex: "#00E5FF"))
                            Text(store.currentScreen?.name ?? "الرئيسية")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: "#1E2330"))
                        .cornerRadius(8)
                    }
                    
                    if screens.count > 1 {
                        Button(action: { store.deleteCurrentScreen() }) {
                            Image(systemName: "trash")
                                .font(.caption)
                                .foregroundColor(Color(hex: "#EF4444"))
                                .padding(6)
                                .background(Color(hex: "#1E2330"))
                                .cornerRadius(8)
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        newScreenName = ""
                        showAddScreenAlert = true
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("شاشة")
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: "#1E2330"))
                        .foregroundColor(Color(hex: "#00E5FF"))
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 6)
            }
            
            // Main Workspace Body based on Active Tab
            switch store.selectedTab {
            case 0:
                designTabContent
            case 1:
                BlocksWorkspaceView()
            case 2:
                LivePreviewView()
            case 3:
                FilesCodeView()
            case 4:
                ExportBuildView()
            default:
                designTabContent
            }
        }
        .alert("إضافة شاشة جديدة", isPresented: $showAddScreenAlert) {
            TextField("اسم الشاشة (مثال: الإعدادات)", text: $newScreenName)
            Button("إضافة") { store.addScreen(name: newScreenName) }
            Button("إلغاء", role: .cancel) {}
        }
        .sheet(isPresented: $showAllWidgets) {
            AllWidgetsSheetView()
        }
    }
    
    var designTabContent: some View {
        VStack(spacing: 0) {
            // 4. Quick Widget Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    let quickTypes: [ElementType] = [.heading, .text, .button, .textField, .imageView, .cardView, .toggleSwitch, .slider, .webView]
                    ForEach(quickTypes) { wType in
                        Button(action: { store.addElement(wType) }) {
                            HStack(spacing: 5) {
                                Image(systemName: wType.sfSymbol)
                                    .font(.caption)
                                    .foregroundColor(Color(hex: "#2F80ED"))
                                Text(wType.arabicTitle)
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Color(hex: "#141720"))
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: "#232836"), lineWidth: 1))
                        }
                    }
                    
                    Button(action: { showAllWidgets = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.grid.2x2.fill")
                            Text("المزيد (26)")
                        }
                        .font(.caption2.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color(hex: "#2F80ED"))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            
            // 5. Interactive Device Canvas
            CanvasEngineView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // 6. Dynamic Property Inspector
            PropertyInspectorView()
        }
    }
}

struct AllWidgetsSheetView: View {
    @EnvironmentObject var store: ProjectStore
    @Environment(\.dismiss) var dismiss
    
    var categories: [String] {
        Array(Set(ElementType.allCases.map { $0.category })).sorted()
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(categories, id: \.self) { cat in
                    Section(cat) {
                        ForEach(ElementType.allCases.filter { $0.category == cat }) { item in
                            Button(action: {
                                store.addElement(item)
                                dismiss()
                            }) {
                                HStack {
                                    Image(systemName: item.sfSymbol)
                                        .foregroundColor(Color(hex: "#2F80ED"))
                                        .frame(width: 28)
                                    Text(item.arabicTitle)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(item.rawValue)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("مكتبة العناصر الكاملة")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
