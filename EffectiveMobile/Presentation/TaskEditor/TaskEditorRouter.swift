import UIKit

final class TaskEditorRouter: TaskEditorRouterProtocol {

    private weak var viewController: UIViewController?

    init(viewController: UIViewController) {
        self.viewController = viewController
    }

    func close() {
        viewController?.navigationController?.popViewController(animated: true)
    }
}
