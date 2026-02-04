import Foundation

final class TaskEditorPresenter {

    private weak var view: TaskEditorViewProtocol?
    private let interactor: TaskEditorInteractorProtocol
    private let router: TaskEditorRouterProtocol
    private let mode: TaskEditorMode

    init(view: TaskEditorViewProtocol,
         interactor: TaskEditorInteractorProtocol,
         router: TaskEditorRouterProtocol,
         mode: TaskEditorMode) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.mode = mode
    }

    private func dateString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "dd/MM/yy"
        return f.string(from: date)
    }
}

// MARK: - TaskEditorPresenterProtocol
extension TaskEditorPresenter: TaskEditorPresenterProtocol {

    func viewDidLoad() {
        switch mode {
        case .create:
            view?.show(title: "", details: "", dateText: dateString(Date()))
        case .edit(let item):
            view?.show(
                title: item.title,
                details: item.details ?? "",
                dateText: dateString(item.createdAt)
            )
        }
    }

    func didTapSave(title: String, details: String) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty {
            view?.showError("Название не может быть пустым")
            return
        }

        switch mode {
        case .create:
            interactor.create(title: t, details: details)
        case .edit(let item):
            interactor.update(item: item, title: t, details: details)
        }
    }

    func didTapDelete() {
        switch mode {
        case .create:
            router.close()
        case .edit(let item):
            interactor.delete(id: item.id)
        }
    }
}

// MARK: - TaskEditorInteractorOutput
extension TaskEditorPresenter: TaskEditorInteractorOutput {
    func didFinish() {
        router.close()
    }

    func didFail(_ error: Error) {
        view?.showError(error.localizedDescription)
    }
}
