import Foundation

protocol TodosServiceProtocol {
    func fetchTodos(completion: @escaping (Result<[TodoDTO], NetworkError>) -> Void)
}

final class TodosService {
    private let client: APIClientProtocol

    init(client: APIClientProtocol) {
        self.client = client
    }
}

// MARK: - TodosServiceProtocol
extension TodosService: TodosServiceProtocol {
    func fetchTodos(completion: @escaping (Result<[TodoDTO], NetworkError>) -> Void) {
        client.request(APIEndpoints.Todos.list) { (result: Result<TodosResponseDTO, NetworkError>) in
            switch result {
            case .success(let dto):
                completion(.success(dto.todos))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
