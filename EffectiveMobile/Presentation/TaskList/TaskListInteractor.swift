import Foundation

final class TaskListInteractor: TaskListInteractorProtocol {

    weak var output: TaskListInteractorOutput?

    private let repo: TodoRepository
    private var currentItems: [TodoItem] = []

    init(repo: TodoRepository) {
        self.repo = repo
    }

    func loadTodos() {
        repo.importIfNeeded { [weak self] result in
            guard let self else { return }

            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    self.output?.didFail(error)
                }

            case .success:
                self.repo.fetchAll { [weak self] fetchResult in
                    guard let self else { return }
                    switch fetchResult {
                    case .failure(let error):
                        DispatchQueue.main.async {
                            self.output?.didFail(error)
                        }
                    case .success(let items):
                        self.currentItems = items
                        DispatchQueue.main.async {
                            self.output?.didLoadTodos(items)
                        }
                    }
                }
            }
        }
    }

    func searchTodos(query: String) {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty {
            loadTodos()
            return
        }

        repo.search(query: q) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    self.output?.didFail(error)
                }
            case .success(let items):
                self.currentItems = items
                DispatchQueue.main.async {
                    self.output?.didLoadTodos(items)
                }
            }
        }
    }

    func deleteTodo(id: UUID) {
        repo.delete(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    self.output?.didFail(error)
                }
            case .success:
                self.loadTodos()
            }
        }
    }

    func toggleTodo(id: UUID) {
        guard let existing = currentItems.first(where: { $0.id == id }) else {
            output?.didFail(NSError(domain: "Todo", code: 404))
            return
        }

        var updated = existing
        updated.isDone.toggle()

        repo.update(updated) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    self.output?.didFail(error)
                }
            case .success:
                self.loadTodos()
            }
        }
    }
}
