import Foundation

enum TaskEditorMode {
    case create
    case edit(TodoItem)
}

protocol TaskEditorViewProtocol: AnyObject {
    func show(title: String, details: String, dateText: String)
    func showError(_ message: String)
}

protocol TaskEditorPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didTapSave(title: String, details: String)
    func didTapDelete()
}

protocol TaskEditorInteractorProtocol: AnyObject {
    var output: TaskEditorInteractorOutput? { get set }
    func create(title: String, details: String)
    func update(item: TodoItem, title: String, details: String)
    func delete(id: UUID)
}

protocol TaskEditorInteractorOutput: AnyObject {
    func didFinish()
    func didFail(_ error: Error)
}

protocol TaskEditorRouterProtocol: AnyObject {
    func close()
}
