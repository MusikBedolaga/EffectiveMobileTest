import UIKit

final class TaskListRouter: TaskListRouterProtocol {

    private weak var viewController: UIViewController?
    private let repo: TodoRepository

    init(viewController: UIViewController, repo: TodoRepository) {
        self.viewController = viewController
        self.repo = repo
    }

    func openCreate() {
        let vc = TaskEditorModuleBuilder.build(repo: repo, mode: .create)
        viewController?.navigationController?.pushViewController(vc, animated: true)
    }

    func openEdit(item: TodoItem) {
        let vc = TaskEditorModuleBuilder.build(repo: repo, mode: .edit(item))
        viewController?.navigationController?.pushViewController(vc, animated: true)
    }
}
