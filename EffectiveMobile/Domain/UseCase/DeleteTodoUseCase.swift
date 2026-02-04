import Foundation

public protocol DeleteTodoUseCase {
    func execute(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)
}

public final class DeleteTodoUseCaseImpl {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension DeleteTodoUseCaseImpl: DeleteTodoUseCase {
    public func execute(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        repo.delete(id: id, completion: completion)
    }
}
