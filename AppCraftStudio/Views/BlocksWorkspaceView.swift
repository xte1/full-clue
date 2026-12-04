import SwiftUI

struct BlocksWorkspaceView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var selectedOpcode: BlockOpcode = .eventOnClick
    @State private var targetElId: String = ""
    @State private var param1: String = ""
    @State private var param2: String = ""
    @State private var newVarName: String = ""
    @State private var newVarInit: String = "0"
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("متغيرات الشاشة")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HStack {
                        TextField("اسم المتغير", text: $newVarName)
                            .textFieldStyle(.roundedBorder)
                        TextField("القيمة الأولية", text: $newVarInit)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 90)
                        Button("إضافة") {
                            guard !newVarName.isEmpty else { return }
                            store.addVariable(name: newVarName, type: Int(newVarInit) != nil ? "number" : "string", initial: newVarInit)
                            newVarName = ""
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    
                    if let vars = store.currentScreen?.variables, !vars.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(vars) { v in
                                    Text("\(v.name) = \(v.initialValue)")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color(hex: "#DC2626"))
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color(hex: "#141720"))
                .cornerRadius(14)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("إضافة بلوك برمجي جديد")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Picker("نوع البلوك", selection: $selectedOpcode) {
                        ForEach(BlockOpcode.allCases, id: \.self) { op in
                            Text(op.rawValue).tag(op)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(8)
                    .background(Color(hex: "#1E2330"))
                    .cornerRadius(10)
                    
                    if let elements = store.currentScreen?.elements, !elements.isEmpty {
                        Picker("العنصر المستهدف", selection: $targetElId) {
                            Text("بدون عنصر محدد").tag("")
                            ForEach(elements) { el in
                                Text("\(el.type.arabicTitle) (\(el.id))").tag(el.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(8)
                        .background(Color(hex: "#1E2330"))
                        .cornerRadius(10)
                    }
                    
                    TextField("المعامل الأول (النص / اسم المتغير / اسم الشاشة)", text: $param1)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("المعامل الثاني (القيمة / الزيادة)", text: $param2)
                        .textFieldStyle(.roundedBorder)
                    
                    Button(action: {
                        let blk = LogicBlock(opcode: selectedOpcode, targetElementId: targetElId, param1: param1, param2: param2)
                        store.addBlock(blk)
                        param1 = ""; param2 = ""
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("تركيب البلوك في السلسلة")
                        }
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selectedOpcode.category.color)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
                .background(Color(hex: "#141720"))
                .cornerRadius(14)
                
                Text("سلسلة البلوكات البرمجية (\(store.currentScreen?.blocks.count ?? 0))")
                    .font(.headline)
                    .foregroundColor(.white)
                
                if let blocks = store.currentScreen?.blocks {
                    ForEach(blocks) { blk in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(blk.opcode.rawValue)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                HStack(spacing: 8) {
                                    if !blk.targetElementId.isEmpty {
                                        Text("العنصر: \(blk.targetElementId)")
                                    }
                                    if !blk.param1.isEmpty {
                                        Text("[\(blk.param1)]")
                                    }
                                    if !blk.param2.isEmpty {
                                        Text("[\(blk.param2)]")
                                    }
                                }
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                            }
                            Spacer()
                            Button(action: { store.removeBlock(id: blk.id) }) {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(12)
                        .background(blk.opcode.category.color)
                        .cornerRadius(12)
                        .padding(.leading, (blk.opcode == .eventOnClick || blk.opcode == .eventOnScreenCreate) ? 0 : 18)
                    }
                }
            }
            .padding()
        }
    }
}
