import Foundation
import SwiftUI

// MARK: - Universal Project AST Schema
struct AppProject: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var bundleId: String
    var versionName: String = "1.0.0"
    var versionCode: Int = 1
    var direction: String = "rtl"
    var theme: String = "dark"
    var referenceWidth: CGFloat = 390
    var referenceHeight: CGFloat = 844
    var permissions: [String] = ["INTERNET"]
    var screens: [AppScreen]
    var githubRepo: String = ""
    var githubToken: String = ""
}

struct AppScreen: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var isInitial: Bool = false
    var backgroundColorHex: String = "#0F172A"
    var elements: [CanvasElement]
    var variables: [ProjectVariable]
    var blocks: [LogicBlock]
}

enum ElementType: String, Codable, CaseIterable, Identifiable {
    case heading = "Heading"
    case text = "Text"
    case button = "Button"
    case iconButton = "IconButton"
    case fab = "FAB"
    case textField = "TextField"
    case passwordField = "PasswordField"
    case textArea = "TextArea"
    case toggleSwitch = "Switch"
    case checkbox = "Checkbox"
    case slider = "Slider"
    case progressBar = "ProgressBar"
    case imageView = "ImageView"
    case vectorIcon = "VectorIcon"
    case cardView = "CardView"
    case vStack = "VStack"
    case hStack = "HStack"
    case gridLayout = "GridLayout"
    case listView = "ListView"
    case webView = "WebView"
    case appBar = "AppBar"
    case tabBar = "TabBar"
    case mapView = "MapView"
    case datePicker = "DatePicker"
    case divider = "Divider"
    case spacer = "Spacer"
    
    var id: String { rawValue }
    
    var arabicTitle: String {
        switch self {
        case .heading: return "عنوان رئيسي"
        case .text: return "نص عادي"
        case .button: return "زر قياسي"
        case .iconButton: return "زر أيقونة"
        case .fab: return "زر عائم"
        case .textField: return "حقل إدخال"
        case .passwordField: return "كلمة مرور"
        case .textArea: return "مربع نص"
        case .toggleSwitch: return "مفتاح تبديل"
        case .checkbox: return "مربع اختيار"
        case .slider: return "شريط تمرير"
        case .progressBar: return "مؤشر تحميل"
        case .imageView: return "صورة"
        case .vectorIcon: return "أيقونة"
        case .cardView: return "بطاقة زجاجية"
        case .vStack: return "حاوية عمودية"
        case .hStack: return "حاوية أفقية"
        case .gridLayout: return "شبكة مرنة"
        case .listView: return "قائمة ديناميكية"
        case .webView: return "عارض ويب"
        case .appBar: return "شريط علوي"
        case .tabBar: return "شريط تبويب"
        case .mapView: return "خريطة"
        case .datePicker: return "منتقي تاريخ"
        case .divider: return "فاصل بصري"
        case .spacer: return "مسافة فارغة"
        }
    }
    
    var sfSymbol: String {
        switch self {
        case .heading: return "textformat.size"
        case .text: return "text.alignright"
        case .button: return "rectangle.and.hand.point.up.left.filled"
        case .iconButton: return "star.circle.fill"
        case .fab: return "plus.circle.fill"
        case .textField: return "character.cursor.ibeam"
        case .passwordField: return "lock.rectangle"
        case .textArea: return "doc.plaintext"
        case .toggleSwitch: return "switch.2"
        case .checkbox: return "checkmark.square"
        case .slider: return "slider.horizontal.3"
        case .progressBar: return "progress.indicator"
        case .imageView: return "photo.fill"
        case .vectorIcon: return "sparkles"
        case .cardView: return "rectangle.portrait.on.rectangle.portrait"
        case .vStack: return "rectangle.split.1x2"
        case .hStack: return "rectangle.split.2x1"
        case .gridLayout: return "square.grid.2x2"
        case .listView: return "list.bullet.rectangle"
        case .webView: return "globe"
        case .appBar: return "menubar.rectangle"
        case .tabBar: return "dock.rectangle"
        case .mapView: return "map.fill"
        case .datePicker: return "calendar"
        case .divider: return "minus"
        case .spacer: return "arrow.up.and.down"
        }
    }
    
    var category: String {
        switch self {
        case .cardView, .vStack, .hStack, .gridLayout, .spacer, .divider:
            return "حاويات وتخطيط"
        case .heading, .text, .textField, .passwordField, .textArea, .toggleSwitch, .checkbox:
            return "نصوص وإدخال"
        case .button, .iconButton, .fab, .slider, .progressBar, .tabBar:
            return "أزرار وتفاعل"
        case .imageView, .vectorIcon, .listView, .webView:
            return "وسائط وقوائم"
        case .appBar, .mapView, .datePicker:
            return "عناصر نظام"
        }
    }
}

struct ElementFrame: Codable, Equatable {
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat
}

struct ElementStyle: Codable, Equatable {
    var text: String
    var placeholder: String = "اكتب هنا..."
    var iconName: String = "sparkles"
    var fontSize: CGFloat = 16
    var isBold: Bool = false
    var textColorHex: String = "#FFFFFF"
    var backgroundColorHex: String = "#2F80ED"
    var useGradient: Bool = false
    var gradientEndHex: String = "#1D4ED8"
    var cornerRadius: CGFloat = 14
    var borderWidth: CGFloat = 0
    var borderColorHex: String = "#00E5FF"
    var shadowRadius: CGFloat = 0
    var opacity: Double = 1.0
    var sliderValue: Double = 0.5
    var toggleState: Bool = true
    var urlString: String = "https://apple.com"
}

struct CanvasElement: Identifiable, Codable, Equatable {
    var id: String
    var type: ElementType
    var zIndex: Int
    var locked: Bool = false
    var visible: Bool = true
    var frame: ElementFrame
    var style: ElementStyle
}

struct ProjectVariable: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var type: String
    var initialValue: String
}

enum BlockCategory: String, Codable, CaseIterable {
    case events = "الأحداث"
    case control = "التحكم"
    case operators = "العمليات"
    case variables = "المتغيرات"
    case ui = "الواجهة"
    case screens = "الشاشات"
    case network = "الشبكة API"
    case storage = "التخزين والنظام"
    
    var color: Color {
        switch self {
        case .events: return Color(hex: "#F59E0B")
        case .control: return Color(hex: "#EA580C")
        case .operators: return Color(hex: "#10B981")
        case .variables: return Color(hex: "#DC2626")
        case .ui: return Color(hex: "#2563EB")
        case .screens: return Color(hex: "#7C3AED")
        case .network: return Color(hex: "#0891B2")
        case .storage: return Color(hex: "#475569")
        }
    }
}

enum BlockOpcode: String, Codable, CaseIterable {
    case eventOnClick = "عند النقر على عنصر"
    case eventOnScreenCreate = "عند تهيئة الشاشة"
    case uiSetText = "اجعل نص العنصر يساوي"
    case uiSetBgColor = "اجعل لون خلفية العنصر"
    case uiSetVisible = "اجعل ظهور العنصر"
    case uiShowToast = "أظهر رسالة منبثقة (Toast)"
    case varSet = "اجعل قيمة المتغير تساوي"
    case varIncrement = "زد قيمة المتغير الرقمي بمقدار"
    case screenNavigate = "انتقل إلى الشاشة"
    case screenOpenURL = "افتح رابط في المتصفح"
    case controlWait = "انتظر (ثواني)"
    case controlIfEquals = "إذا كان نص العنصر يساوي"
    case networkHttpGet = "أرسل طلب HTTP GET إلى"
    case storageSave = "احفظ في التخزين الدائم"
    case deviceVibrate = "اهتزاز الجهاز (Haptic)"
    case deviceCopy = "انسخ النص إلى الحافظة"
    
    var category: BlockCategory {
        switch self {
        case .eventOnClick, .eventOnScreenCreate: return .events
        case .uiSetText, .uiSetBgColor, .uiSetVisible, .uiShowToast: return .ui
        case .varSet, .varIncrement: return .variables
        case .screenNavigate, .screenOpenURL: return .screens
        case .controlWait, .controlIfEquals: return .control
        case .networkHttpGet: return .network
        case .storageSave, .deviceVibrate, .deviceCopy: return .storage
        }
    }
}

struct LogicBlock: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var opcode: BlockOpcode
    var targetElementId: String = ""
    var param1: String = ""
    var param2: String = ""
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 47, 128, 237)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
