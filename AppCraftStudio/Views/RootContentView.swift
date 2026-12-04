import SwiftUI

struct RootContentView: View {
    @EnvironmentObject var store: ProjectStore
    
    var body: some View {
        ZStack {
            Color(hex: "#090B10").ignoresSafeArea()
            if store.activeProject != nil {
                EditorWorkspaceView()
            } else {
                ProjectsDashboardView()
            }
        }
    }
}
