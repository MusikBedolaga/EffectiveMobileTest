import Foundation

final class TodoRepositoryImpl: TodoRepository {

    private let local: TodoLocalStore
    private let service: TodosServiceProtocol

    init(local: TodoLocalStore, service: TodosServiceProtocol) {
        self.local = local
        self.service = service
    }

    func fetchAll(completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        local.fetchAll(completion: completion)
    }

    func search(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        local.search(query: query, completion: completion)
    }

    func create(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        local.create(item, completion: completion)
    }

    func update(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        local.update(item, completion: completion)
    }

    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        local.delete(id: id, completion: completion)
    }

    func importIfNeeded(completion: @escaping (Result<Bool, Error>) -> Void) {
        local.isEmpty { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let e):
                completion(.failure(e))
            case .success(let empty):
                guard empty else { completion(.success(false)); return }

                self.service.fetchTodos { serviceResult in
                    switch serviceResult {
                    case .failure(let e):
                        completion(.failure(e))
                    case .success(let dtos):
                        // DTO -> Domain (простой маппинг)
                        let now = Date()
                        let items: [TodoItem] = dtos.map { dto in
                            TodoItem(
                                remoteId: dto.id,
                                title: dto.todo,
                                details: nil,
                                createdAt: now,
                                isDone: dto.completed
                            )
                        }
                        self.local.upsertMany(items) { saveResult in
                            switch saveResult {
                            case .failure(let e): completion(.failure(e))
                            case .success: completion(.success(true))
                            }
                        }
                    }
                }
            }
        }
    }
}
