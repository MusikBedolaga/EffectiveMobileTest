import UIKit

enum TaskListStyle {
    static let bg = UIColor.black
    static let primary = UIColor.white
    static let secondary = UIColor(white: 0.65, alpha: 1.0)
    static let separator = UIColor(white: 0.18, alpha: 1.0)
    static let accent = UIColor.systemYellow

    static func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "dd/MM/yy"
        return f.string(from: date)
    }
}
