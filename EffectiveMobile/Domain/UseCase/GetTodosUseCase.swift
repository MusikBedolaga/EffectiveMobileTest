import Foundation

public protocol GetTodosUseCase {
    func execute(completion: @escaping (Result<[TodoItem], Error>) -> Void)
}

public final class GetTodosUseCaseImpl  {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension GetTodosUseCaseImpl: GetTodosUseCase {
    public func execute(completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        repo.fetchAll(completion: completion)
    }
}
