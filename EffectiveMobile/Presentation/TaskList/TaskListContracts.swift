import Foundation

struct TaskListItemViewModel {
    let id: UUID
    let title: String
    let subtitle: String
    let createdAt: Date
    let isDone: Bool
}

protocol TaskListViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func showTodos(_ items: [TaskListItemViewModel])
    func showError(_ message: String)
}

protocol TaskListPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didTapAdd()
    func didSearch(text: String)
    func didCancelSearch()
    func didSelectItem(at index: Int)
    func didDeleteItem(at index: Int)
    func didToggleDone(at index: Int)
}

protocol TaskListInteractorProtocol: AnyObject {
    var output: TaskListInteractorOutput? { get set }
    func loadTodos()
    func searchTodos(query: String)
    func deleteTodo(id: UUID)
    func toggleTodo(id: UUID)
}

protocol TaskListInteractorOutput: AnyObject {
    func didLoadTodos(_ items: [TodoItem])
    func didFail(_ error: Error)
}

protocol TaskListRouterProtocol: AnyObject {
    func openCreate()
    func openEdit(item: TodoItem)
}
