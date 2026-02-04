import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case httpStatus(Int)
    case decoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .noData: return "No data"
        case .httpStatus(let code): return "HTTP error: \(code)"
        case .decoding: return "Decoding error"
        case .transport(let err): return err.localizedDescription
        }
    }
}
