import Foundation

protocol APIClientProtocol {
    func request<T: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<T, NetworkError>) -> Void
    )
}

final class APIClient {

    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(
        baseURL: URL = URL(string: "https://dummyjson.com")!,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
    }
}

// MARK: - APIClientProtocol
extension APIClient: APIClientProtocol {
    func request<T: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        guard let url = endpoint.makeURL(baseURL: baseURL) else {
            DispatchQueue.main.async {
                completion(.failure(.invalidURL))
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        NetworkLogger.logRequest(request)

        session.dataTask(with: request) { [weak self] data, response, error in
            if let error {
                NetworkLogger.logError(error)
                DispatchQueue.main.async {
                    completion(.failure(.transport(error)))
                }
                return
            }

            NetworkLogger.logResponse(data: data, response: response)

            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                DispatchQueue.main.async {
                    completion(.failure(.httpStatus(http.statusCode)))
                }
                return
            }

            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }

            do {
                guard let self else { return }
                let decoded = try self.decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                NetworkLogger.logError(error)
                DispatchQueue.main.async {
                    completion(.failure(.decoding(error)))
                }
            }
        }.resume()
    }
}
