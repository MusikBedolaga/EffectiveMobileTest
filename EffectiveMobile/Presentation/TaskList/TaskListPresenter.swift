import Foundation

final class TaskListPresenter {

    private weak var view: TaskListViewProtocol?
    private let interactor: TaskListInteractorProtocol
    private let router: TaskListRouterProtocol

    private var todos: [TodoItem] = []

    init(view: TaskListViewProtocol,
         interactor: TaskListInteractorProtocol,
         router: TaskListRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    private func item(at index: Int) -> TodoItem? {
        guard index >= 0, index < todos.count else { return nil }
        return todos[index]
    }

    private func makeVM(_ items: [TodoItem]) -> [TaskListItemViewModel] {
        items.map {
            TaskListItemViewModel(
                id: $0.id,
                title: $0.title,
                subtitle: $0.details ?? "",
                createdAt: $0.createdAt,
                isDone: $0.isDone
            )
        }
    }
}

// MARK: - TaskListPresenterProtocol
extension TaskListPresenter: TaskListPresenterProtocol {

    func viewDidLoad() {
        view?.showLoading()
        interactor.loadTodos()
    }

    func didTapAdd() {
        router.openCreate()
    }

    func didSearch(text: String) {
        interactor.searchTodos(query: text)
    }

    func didCancelSearch() {
        view?.showLoading()
        interactor.loadTodos()
    }

    func didSelectItem(at index: Int) {
        guard let todo = item(at: index) else { return }
        router.openEdit(item: todo)
    }

    func didDeleteItem(at index: Int) {
        guard let todo = item(at: index) else { return }
        view?.showLoading()
        interactor.deleteTodo(id: todo.id)
    }

    func didToggleDone(at index: Int) {
        guard let todo = item(at: index) else { return }
        view?.showLoading()
        interactor.toggleTodo(id: todo.id)
    }
}

// MARK: - TaskListInteractorOutput
extension TaskListPresenter: TaskListInteractorOutput {

    func didLoadTodos(_ items: [TodoItem]) {
        self.todos = items
        view?.hideLoading()
        view?.showTodos(makeVM(items))
    }

    func didFail(_ error: Error) {
        view?.hideLoading()
        view?.showError(error.localizedDescription)
    }
}
