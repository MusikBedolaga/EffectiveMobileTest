import Foundation

public protocol SearchTodosUseCase {
    func execute(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void)
}

public final class SearchTodosUseCaseImpl {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension SearchTodosUseCaseImpl: SearchTodosUseCase {
    public func execute(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        repo.search(query: query, completion: completion)
    }
}
