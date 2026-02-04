import Foundation

enum NetworkLogger {

    static var isEnabled: Bool = true

    static func logRequest(_ request: URLRequest) {
        guard isEnabled else { return }

        print("""
        ⬆️ [REQUEST]
        URL: \(request.url?.absoluteString ?? "nil")
        Method: \(request.httpMethod ?? "nil")
        Headers: \(request.allHTTPHeaderFields ?? [:])
        """)
    }

    static func logResponse(data: Data?, response: URLResponse?) {
        guard isEnabled else { return }

        if let http = response as? HTTPURLResponse {
            print("""
            ⬇️ [RESPONSE]
            Status: \(http.statusCode)
            URL: \(http.url?.absoluteString ?? "nil")
            """)
        }

        if let data,
           let body = String(data: data, encoding: .utf8) {
            print("""
            📦 [BODY]
            \(body.prefix(500))
            """)
        }
    }

    static func logError(_ error: Error) {
        guard isEnabled else { return }
        print("❌ [ERROR] \(error)")
    }
}
