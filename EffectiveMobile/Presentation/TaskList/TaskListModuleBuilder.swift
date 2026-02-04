import UIKit

enum TaskListModuleBuilder {

    static func build() -> UIViewController {
        let view = TaskListViewController()

        let apiClient = APIClient()
        let todosService = TodosService(client: apiClient)

        let stack = CoreDataStack.shared
        let localStore = TodoLocalStore(stack: stack)

        let repo = TodoRepositoryImpl(local: localStore, service: todosService)

        let interactor = TaskListInteractor(repo: repo)
        let router = TaskListRouter(viewController: view, repo: repo)
        let presenter = TaskListPresenter(
            view: view,
            interactor: interactor,
            router: router
        )

        interactor.output = presenter
        view.presenter = presenter

        return view
    }
}
