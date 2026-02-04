import Foundation

public protocol ImportTodosIfNeededUseCase {
    func execute(completion: @escaping (Result<Bool, Error>) -> Void)
}

public final class ImportTodosIfNeededUseCaseImpl  {
    private let repo: TodoRepository
    init(repo: TodoRepository) { self.repo = repo }
}

extension ImportTodosIfNeededUseCaseImpl: ImportTodosIfNeededUseCase {
    public func execute(completion: @escaping (Result<Bool, Error>) -> Void) {
        repo.importIfNeeded(completion: completion)
    }
}
