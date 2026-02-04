import UIKit

enum TaskEditorModuleBuilder {

    static func build(repo: TodoRepository, mode: TaskEditorMode) -> UIViewController {
        let view = TaskEditorViewController()
        let router = TaskEditorRouter(viewController: view)
        let interactor = TaskEditorInteractor(repo: repo, mode: mode)
        let presenter = TaskEditorPresenter(view: view, interactor: interactor, router: router, mode: mode)

        interactor.output = presenter
        view.presenter = presenter
        return view
    }
}
