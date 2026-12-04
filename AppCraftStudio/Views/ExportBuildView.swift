import SwiftUI

struct ExportBuildView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var buildLogs: [String] = []
    @State private var isBuilding = false
    @State private var exportSuccess = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("مركز بناء وتصدير IPA + APK")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    Text("يقوم المحرك بترجمة شاشاتك وبلوكاتك إلى مشروع SwiftUI أصلي مع ملفات XcodeGen و GitHub Actions لإنتاج ملف .ipa غير موقع جاهز للتثبيت عبر TrollStore أو SideStore أو Feather.")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#94A3B8"))
                }
                .padding()
                .background(Color(hex: "#141720"))
                .cornerRadius(14)
                
                Button(action: startTranspileAndPackage) {
                    HStack {
                        Image(systemName: "hammer.fill")
                        Text(isBuilding ? "جاري الترجمة والتجهيز..." : "توليد حزمة المشروع الكاملة (SwiftUI + Workflow)")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(hex: "#2F80ED"))
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
                .disabled(isBuilding)
                
                if !buildLogs.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("سجل الترجمة والبناء (Build Terminal)")
                            .font(.caption.bold())
                            .foregroundColor(Color(hex: "#00E5FF"))
                        ForEach(buildLogs, id: \.self) { line in
                            Text(line)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(hex: "#141720"))
                    .cornerRadius(12)
                }
                
                if exportSuccess, let proj = store.activeProject {
                    let repoFiles = CodeTranspiler.generateBuildRepoFiles(for: proj)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("تم توليد جميع ملفات المستودع بنجاح:")
                            .font(.subheadline.bold())
                            .foregroundColor(Color(hex: "#10B981"))
                        
                        ForEach(Array(repoFiles.keys.sorted()), id: \.self) { fileName in
                            HStack {
                                Image(systemName: "doc.text.fill")
                                    .foregroundColor(Color(hex: "#2F80ED"))
                                Text(fileName)
                                    .font(.caption.monospaced())
                                    .foregroundColor(.white)
                                Spacer()
                                Button("نسخ") {
                                    UIPasteboard.general.string = repoFiles[fileName]
                                }
                                .font(.caption.bold())
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                    .padding()
                    .background(Color(hex: "#141720"))
                    .cornerRadius(14)
                }
            }
            .padding()
        }
    }
    
    func startTranspileAndPackage() {
        guard let proj = store.activeProject else { return }
        isBuilding = true
        exportSuccess = false
        buildLogs = ["[1/4] قراءة شجرة المشروع: \(proj.name) (\(proj.bundleId))..."]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            buildLogs.append("[2/4] ترجمة \(proj.screens.count) شاشات و \(proj.screens.flatMap { $0.elements }.count) عناصر إلى SwiftUI...")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            buildLogs.append("[3/4] توليد project.yml وملف .github/workflows/build.yml...")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            buildLogs.append("[4/4] اكتملت الترجمة! انسخ الملفات أو ارفعها إلى GitHub لتشغيل macos-latest runner وإنتاج App.ipa.")
            isBuilding = false
            exportSuccess = true
        }
    }
}
