import Foundation

struct Endpoint {
    let path: String
    var method: String = "GET"
    var queryItems: [URLQueryItem] = []

    func makeURL(baseURL: URL) -> URL? {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: true)
        components?.path = path
        components?.queryItems = queryItems.isEmpty ? nil : queryItems
        return components?.url
    }
}
