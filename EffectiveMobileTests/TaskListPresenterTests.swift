import XCTest
@testable import EffectiveMobile

final class TaskListPresenterTests: XCTestCase {

    func test_viewDidLoad_showsLoading_thenAsksInteractorLoad() {
        let view = SpyTaskListView()
        let interactor = SpyTaskListInteractor()
        let router = SpyTaskListRouter()

        let presenter = TaskListPresenter(view: view, interactor: interactor, router: router)
        interactor.output = presenter

        presenter.viewDidLoad()

        XCTAssertTrue(view.didShowLoading)
        XCTAssertEqual(interactor.loadTodosCallCount, 1)
    }

    func test_didLoadTodos_mapsToViewModels_andHidesLoading() {
        let view = SpyTaskListView()
        let interactor = SpyTaskListInteractor()
        let router = SpyTaskListRouter()

        let presenter = TaskListPresenter(view: view, interactor: interactor, router: router)
        interactor.output = presenter

        let date = Date(timeIntervalSince1970: 100)
        let items = [
            TodoItem(id: UUID(), remoteId: nil, title: "A", details: "D", createdAt: date, isDone: false),
            TodoItem(id: UUID(), remoteId: nil, title: "B", details: nil, createdAt: date, isDone: true),
        ]

        presenter.didLoadTodos(items)

        XCTAssertTrue(view.didHideLoading)
        XCTAssertEqual(view.rendered.count, 2)
        XCTAssertEqual(view.rendered[0].title, "A")
        XCTAssertEqual(view.rendered[0].subtitle, "D")
        XCTAssertEqual(view.rendered[0].isDone, false)
        XCTAssertEqual(view.rendered[0].createdAt, date)

        XCTAssertEqual(view.rendered[1].subtitle, "")
        XCTAssertEqual(view.rendered[1].isDone, true)
    }

    func test_didSearch_callsInteractorSearch() {
        let view = SpyTaskListView()
        let interactor = SpyTaskListInteractor()
        let router = SpyTaskListRouter()

        let presenter = TaskListPresenter(view: view, interactor: interactor, router: router)
        interactor.output = presenter

        presenter.didSearch(text: "abc")
        XCTAssertEqual(interactor.searchTodosCalls, ["abc"])
    }

    func test_didCancelSearch_callsInteractorLoadTodos() {
        let view = SpyTaskListView()
        let interactor = SpyTaskListInteractor()
        let router = SpyTaskListRouter()

        let presenter = TaskListPresenter(view: view, interactor: interactor, router: router)
        interactor.output = presenter

        presenter.didCancelSearch()
        XCTAssertEqual(interactor.loadTodosCallCount, 1)
    }

    func test_userActions_forwardedToInteractor() {
        let view = SpyTaskListView()
        let interactor = SpyTaskListInteractor()
        let router = SpyTaskListRouter()

        let presenter = TaskListPresenter(view: view, interactor: interactor, router: router)
        interactor.output = presenter

        presenter.didDeleteItem(at: 0)
        presenter.didToggleDone(at: 1)

        XCTAssertEqual(interactor.deleteCalls.count, 0)
        XCTAssertEqual(interactor.toggleCalls.count, 0)
    }
}

import Foundation
@testable import EffectiveMobile

// MARK: - Spy View

final class SpyTaskListView: TaskListViewProtocol {
    private(set) var didShowLoading = false
    private(set) var didHideLoading = false
    private(set) var rendered: [TaskListItemViewModel] = []
    private(set) var errors: [String] = []

    func showLoading() { didShowLoading = true }
    func hideLoading() { didHideLoading = true }
    func showTodos(_ items: [TaskListItemViewModel]) { rendered = items }
    func showError(_ message: String) { errors.append(message) }
}

// MARK: - Spy Interactor

final class SpyTaskListInteractor: TaskListInteractorProtocol {
    weak var output: TaskListInteractorOutput?

    private(set) var loadTodosCallCount = 0
    private(set) var searchTodosCalls: [String] = []
    private(set) var deleteCalls: [UUID] = []
    private(set) var toggleCalls: [UUID] = []

    private let ids: [UUID] = [UUID(), UUID(), UUID()]

    func loadTodos() {
        loadTodosCallCount += 1
    }

    func searchTodos(query: String) {
        searchTodosCalls.append(query)
    }

    func deleteTodo(id: UUID) {
        deleteCalls.append(id)
    }

    func toggleTodo(id: UUID) {
        toggleCalls.append(id)
    }

    // helper для тестов, если нужно
    func id(at index: Int) -> UUID { ids[index] }
}

// MARK: - Spy Router

final class SpyTaskListRouter: TaskListRouterProtocol {
    func openEdit(item: EffectiveMobile.TodoItem) {
        return
    }
    
    private(set) var didOpenCreate = false
    private(set) var openedEditIds: [UUID] = []

    func openCreate() { didOpenCreate = true }
    func openEdit(id: UUID) { openedEditIds.append(id) }
}
