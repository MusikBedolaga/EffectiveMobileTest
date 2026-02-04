import Foundation

public protocol TodoRepository {
    func fetchAll(completion: @escaping (Result<[TodoItem], Error>) -> Void)
    func search(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void)

    func create(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void)
    func update(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void)
    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void)

    func importIfNeeded(completion: @escaping (Result<Bool, Error>) -> Void)
}
