import Foundation

public protocol ToggleTodoUseCase {
    func execute(item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void)
}

public final class ToggleTodoUseCaseImpl {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension ToggleTodoUseCaseImpl: ToggleTodoUseCase {
    public func execute(item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        var updated = item
        updated.isDone.toggle()
        repo.update(updated, completion: completion)
    }
}
