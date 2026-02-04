import Foundation

public enum TodoError: Error, LocalizedError, Equatable {
    case unknown
    case notFound
    case validation(String)

    public var errorDescription: String? {
        switch self {
        case .unknown:
            return "Unknown error"
        case .notFound:
            return "Item not found"
        case .validation(let msg):
            return msg
        }
    }
}
