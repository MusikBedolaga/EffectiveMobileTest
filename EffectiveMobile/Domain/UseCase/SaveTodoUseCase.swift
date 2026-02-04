import Foundation

public protocol SaveTodoUseCase {
    func create(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void)
    func update(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void)
}

public final class SaveTodoUseCaseImpl {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension SaveTodoUseCaseImpl: SaveTodoUseCase {
    public func create(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        let trimmed = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(.failure(TodoError.validation("Название задачи не может быть пустым")))
            return
        }
        repo.create(item, completion: completion)
    }

    public func update(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        let trimmed = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(.failure(TodoError.validation("Название задачи не может быть пустым")))
            return
        }
        repo.update(item, completion: completion)
    }
}
