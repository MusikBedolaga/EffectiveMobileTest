import Foundation

final class TaskEditorInteractor: TaskEditorInteractorProtocol {

    weak var output: TaskEditorInteractorOutput?

    private let repo: TodoRepository
    private let mode: TaskEditorMode

    init(repo: TodoRepository, mode: TaskEditorMode) {
        self.repo = repo
        self.mode = mode
    }

    func create(title: String, details: String) {
        let item = TodoItem(
            title: title,
            details: details.isEmpty ? nil : details,
            createdAt: Date(),
            isDone: false
        )

        repo.create(item) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                DispatchQueue.main.async { self.output?.didFinish() }
            case .failure(let e):
                DispatchQueue.main.async { self.output?.didFail(e) }
            }
        }
    }

    func update(item: TodoItem, title: String, details: String) {
        var updated = item
        updated.title = title
        updated.details = details.isEmpty ? nil : details

        repo.update(updated) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                DispatchQueue.main.async { self.output?.didFinish() }
            case .failure(let e):
                DispatchQueue.main.async { self.output?.didFail(e) }
            }
        }
    }

    func delete(id: UUID) {
        repo.delete(id: id) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                DispatchQueue.main.async { self.output?.didFinish() }
            case .failure(let e):
                DispatchQueue.main.async { self.output?.didFail(e) }
            }
        }
    }
}
