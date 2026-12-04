import SwiftUI

struct ProjectsDashboardView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var showNewModal = false
    @State private var newName = ""
    @State private var newBundle = "com.appcraft.myapp"
    @State private var newDir = "rtl"
    @State private var searchText = ""
    
    var filteredProjects: [AppProject] {
        if searchText.isEmpty { return store.projects }
        return store.projects.filter { $0.name.localizedCaseInsensitiveContains(searchText) || $0.bundleId.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#090B10").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header Card
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("AppCraft Studio")
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundColor(.white)
                                Text("صانع التطبيقات المرئي المتكامل (IPA + APK)")
                                    .font(.caption)
                                    .foregroundColor(Color(hex: "#94A3B8"))
                            }
                            Spacer()
                            Button(action: {
                                newName = ""
                                newBundle = "com.appcraft.app\(Int.random(in: 10...99))"
                                showNewModal = true
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus.circle.fill")
                                    Text("مشروع جديد")
                                        .fontWeight(.bold)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color(hex: "#2F80ED"))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(Color(hex: "#141720"))
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#232836"), lineWidth: 1))
                        
                        // Search
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            TextField("ابحث عن مشروع...", text: $searchText)
                                .foregroundColor(.white)
                        }
                        .padding(12)
                        .background(Color(hex: "#141720"))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "#232836"), lineWidth: 1))
                        
                        // Starter Templates
                        Text("قوالب البدء السريع")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                TemplateCard(title: "تطبيق تفاعلي", icon: "sparkles", color: "#2F80ED") {
                                    store.createNewProject(name: "تطبيق تفاعلي", bundleId: "com.appcraft.interactive", direction: "rtl")
                                }
                                TemplateCard(title: "متجر إلكتروني", icon: "bag.fill", color: "#10B981") {
                                    store.createNewProject(name: "متجري", bundleId: "com.appcraft.store", direction: "rtl")
                                }
                                TemplateCard(title: "مشغل وسائط", icon: "play.circle.fill", color: "#8B5CF6") {
                                    store.createNewProject(name: "ميديا بلاير", bundleId: "com.appcraft.media", direction: "rtl")
                                }
                                TemplateCard(title: "شاشة فارغة", icon: "rectangle.dashed", color: "#F59E0B") {
                                    var empty = AppProject(name: "مشروع فارغ", bundleId: "com.appcraft.blank", screens: [
                                        AppScreen(name: "الرئيسية", isInitial: true, elements: [], variables: [], blocks: [])
                                    ])
                                    empty.id = UUID().uuidString
                                    store.projects.insert(empty, at: 0)
                                    store.saveProjects()
                                    store.openProject(empty)
                                }
                            }
                        }
                        
                        // Saved Projects
                        Text("مشاريعي المحفوظة (\(filteredProjects.count))")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        ForEach(filteredProjects) { project in
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(LinearGradient(colors: [Color(hex: "#2F80ED"), Color(hex: "#1D4ED8")], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 52, height: 52)
                                    Image(systemName: "hammer.fill")
                                        .foregroundColor(.white)
                                        .font(.title3)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(project.name)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(project.bundleId)
                                        .font(.caption)
                                        .foregroundColor(Color(hex: "#94A3B8"))
                                    HStack(spacing: 6) {
                                        Text("iOS + Android")
                                            .font(.system(size: 10, weight: .bold))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color(hex: "#1E2330"))
                                            .foregroundColor(Color(hex: "#00E5FF"))
                                            .cornerRadius(6)
                                        Text("\(project.screens.count) شاشات")
                                            .font(.system(size: 10))
                                            .foregroundColor(.gray)
                                    }
                                }
                                Spacer()
                                
                                Button(action: { store.openProject(project) }) {
                                    Text("فتح")
                                        .font(.subheadline.bold())
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(Color(hex: "#2F80ED"))
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                                
                                Button(action: { store.deleteProject(project) }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(Color(hex: "#EF4444"))
                                        .padding(8)
                                }
                            }
                            .padding()
                            .background(Color(hex: "#141720"))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#232836"), lineWidth: 1))
                        }
                    }
                    .padding()
                }
            }
            .sheet(isPresented: $showNewModal) {
                NavigationStack {
                    Form {
                        Section("بيانات التطبيق الأساسية") {
                            TextField("اسم التطبيق", text: $newName)
                            TextField("Bundle ID (مثال: com.studio.app)", text: $newBundle)
                                .autocapitalization(.none)
                            Picker("اتجاه الواجهة", selection: $newDir) {
                                Text("عربي (RTL)").tag("rtl")
                                Text("إنجليزي (LTR)").tag("ltr")
                            }
                        }
                    }
                    .navigationTitle("تهيئة مشروع جديد")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("إلغاء") { showNewModal = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("إنشاء") {
                                store.createNewProject(name: newName, bundleId: newBundle, direction: newDir)
                                showNewModal = false
                            }
                        }
                    }
                }
                .preferredColorScheme(.dark)
            }
        }
    }
}

struct TemplateCard: View {
    let title: String
    let icon: String
    let color: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Color(hex: color))
                Text(title)
                    .font(.caption.bold())
                    .foregroundColor(.white)
            }
            .frame(width: 115, height: 85)
            .background(Color(hex: "#141720"))
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "#232836"), lineWidth: 1))
        }
    }
}
