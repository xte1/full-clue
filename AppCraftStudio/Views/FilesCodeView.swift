import SwiftUI

struct FilesCodeView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var selectedFile = 0
    
    var body: some View {
        VStack(spacing: 10) {
            Picker("الملف المولد", selection: $selectedFile) {
                Text("SwiftUI (iOS)").tag(0)
                Text("Kotlin (Android)").tag(1)
                Text("project.json").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            if let proj = store.activeProject {
                let files = CodeTranspiler.generateBuildRepoFiles(for: proj)
                let content: String = {
                    switch selectedFile {
                    case 0: return files["Sources/GeneratedApp.swift"] ?? ""
                    case 1: return files["android/MainActivity.kt"] ?? ""
                    default: return files["project.json"] ?? ""
                    }
                }()
                
                HStack {
                    Text("جاهز للتصدير والرفع إلى GitHub")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Spacer()
                    Button(action: {
                        UIPasteboard.general.string = content
                    }) {
                        Label("نسخ الكود", systemImage: "doc.on.doc")
                            .font(.caption.bold())
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)
                
                ScrollView {
                    Text(content)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Color(hex: "#E2E8F0"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                .background(Color(hex: "#141720"))
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
    }
}
