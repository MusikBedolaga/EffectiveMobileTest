import UIKit

final class TaskListViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let activity = UIActivityIndicatorView(style: .medium)
    private let searchController = UISearchController(searchResultsController: nil)

    private let bottomBar = UIView()
    private let bottomCountLabel = UILabel()
    private let bottomComposeButton = UIButton(type: .system)

    private var items: [TaskListItemViewModel] = []

    var presenter: TaskListPresenterProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter?.viewDidLoad()
    }

    private func setupUI() {
        view.backgroundColor = Constants.Colors.bg

        setupNavBar()
        setupTable()
        setupSearch()
        setupBottomBar()
    }

    private func setupNavBar() {
        title = Constants.Text.title
        navigationController?.navigationBar.prefersLargeTitles = true

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Constants.Colors.bg
        appearance.largeTitleTextAttributes = [.foregroundColor: Constants.Colors.primary]
        appearance.titleTextAttributes = [.foregroundColor: Constants.Colors.primary]
        appearance.shadowColor = .clear

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor = Constants.Colors.accent

        activity.hidesWhenStopped = true
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: activity)
    }

    private func setupTable() {
        tableView.backgroundColor = Constants.Colors.bg
        tableView.separatorColor = Constants.Colors.separator
        tableView.separatorInset = Constants.Layout.separatorInset
        tableView.showsVerticalScrollIndicator = false

        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 76

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TaskListCell.self, forCellReuseIdentifier: Constants.Reuse.cell)

        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupSearch() {
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchResultsUpdater = self
        searchController.searchBar.delegate = self

        navigationItem.searchController = searchController
        definesPresentationContext = true

        let tf = searchController.searchBar.searchTextField
        tf.textColor = Constants.Colors.primary
        tf.backgroundColor = Constants.Colors.searchBg
        tf.attributedPlaceholder = NSAttributedString(
            string: Constants.Text.searchPlaceholder,
            attributes: [.foregroundColor: Constants.Colors.secondary]
        )
    }

    // MARK: Bottom Bar

    private func setupBottomBar() {
        bottomBar.backgroundColor = Constants.Colors.bottomBarBg
        bottomBar.translatesAutoresizingMaskIntoConstraints = false

        bottomCountLabel.font = Constants.Fonts.footer
        bottomCountLabel.textColor = Constants.Colors.footer
        bottomCountLabel.translatesAutoresizingMaskIntoConstraints = false

        bottomComposeButton.setImage(
            UIImage(systemName: Constants.Icons.compose),
            for: .normal
        )
        bottomComposeButton.tintColor = Constants.Colors.accent
        bottomComposeButton.translatesAutoresizingMaskIntoConstraints = false
        bottomComposeButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)

        view.addSubview(bottomBar)
        bottomBar.addSubview(bottomCountLabel)
        bottomBar.addSubview(bottomComposeButton)

        NSLayoutConstraint.activate([
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomBar.heightAnchor.constraint(equalToConstant: 56),

            bottomCountLabel.centerXAnchor.constraint(equalTo: bottomBar.centerXAnchor),
            bottomCountLabel.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),

            bottomComposeButton.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -16),
            bottomComposeButton.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor)
        ])

        tableView.contentInset.bottom = 56
        tableView.scrollIndicatorInsets.bottom = 56
    }

    private func updateBottomBar() {
        bottomCountLabel.text = "\(items.count) \(declineTasks(items.count))"
    }

    private func declineTasks(_ count: Int) -> String {
        let mod10 = count % 10
        let mod100 = count % 100
        if mod10 == 1 && mod100 != 11 { return "задача" }
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return "задачи" }
        return "задач"
    }

    @objc private func addTapped() {
        presenter?.didTapAdd()
    }
}

// MARK: - TaskListViewProtocol

extension TaskListViewController: TaskListViewProtocol {

    func showLoading() {
        activity.startAnimating()
    }

    func hideLoading() {
        activity.stopAnimating()
    }

    func showTodos(_ items: [TaskListItemViewModel]) {
        self.items = items
        tableView.reloadData()
        updateBottomBar()
    }

    func showError(_ message: String) {
        let alert = UIAlertController(title: Constants.Text.errorTitle, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: Constants.Text.ok, style: .default))
        present(alert, animated: true)
    }
}


// MARK: - UITableViewDataSource

extension TaskListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let vm = items[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: Constants.Reuse.cell, for: indexPath) as! TaskListCell
        cell.configure(title: vm.title, details: vm.subtitle, date: vm.createdAt, isDone: vm.isDone)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension TaskListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter?.didSelectItem(at: indexPath.row)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let delete = UIContextualAction(style: .destructive, title: Constants.Text.delete) { [weak self] _, _, done in
            self?.presenter?.didDeleteItem(at: indexPath.row)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }

    func tableView(_ tableView: UITableView,
                   leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let toggle = UIContextualAction(style: .normal, title: Constants.Text.done) { [weak self] _, _, done in
            self?.presenter?.didToggleDone(at: indexPath.row)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [toggle])
    }

    func tableView(_ tableView: UITableView,
                   contextMenuConfigurationForRowAt indexPath: IndexPath,
                   point: CGPoint) -> UIContextMenuConfiguration? {

        let vm = items[indexPath.row]

        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let edit = UIAction(title: Constants.Text.edit, image: UIImage(systemName: Constants.Icons.edit)) { _ in
                self?.presenter?.didSelectItem(at: indexPath.row)
            }

            let share = UIAction(title: Constants.Text.share, image: UIImage(systemName: Constants.Icons.share)) { _ in
                let text = vm.subtitle.isEmpty ? vm.title : "\(vm.title)\n\n\(vm.subtitle)"
                let vc = UIActivityViewController(activityItems: [text], applicationActivities: nil)
                self?.present(vc, animated: true)
            }

            let delete = UIAction(title: Constants.Text.delete, image: UIImage(systemName: Constants.Icons.trash), attributes: .destructive) { _ in
                self?.presenter?.didDeleteItem(at: indexPath.row)
            }

            return UIMenu(children: [edit, share, delete])
        }
    }
}

// MARK: - UISearchResultsUpdating

extension TaskListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        presenter?.didSearch(text: searchController.searchBar.text ?? "")
    }
}

// MARK: - UISearchBarDelegate

extension TaskListViewController: UISearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        presenter?.didCancelSearch()
    }
}

// MARK: - Constants

private enum Constants {

    enum Text {
        static let title = "Задачи"
        static let searchPlaceholder = "Search"
        static let errorTitle = "Ошибка"
        static let ok = "OK"
        static let edit = "Редактировать"
        static let share = "Поделиться"
        static let delete = "Удалить"
        static let done = "Done"
    }

    enum Reuse {
        static let cell = "TaskListCell"
    }

    enum Icons {
        static let todo = "circle"
        static let done = "checkmark.circle.fill"
        static let compose = "square.and.pencil"
        static let edit = "pencil"
        static let share = "square.and.arrow.up"
        static let trash = "trash"
    }

    enum Fonts {
        static let title = UIFont.systemFont(ofSize: 17, weight: .semibold)
        static let details = UIFont.systemFont(ofSize: 13, weight: .regular)
        static let date = UIFont.systemFont(ofSize: 12, weight: .regular)
        static let footer = UIFont.systemFont(ofSize: 12, weight: .regular)
    }

    enum Colors {
        static let bg = UIColor.black
        static let primary = UIColor.white
        static let secondary = UIColor(white: 0.65, alpha: 1.0)
        static let date = UIColor(white: 0.45, alpha: 1.0)
        static let footer = UIColor(white: 0.55, alpha: 1.0)
        static let separator = UIColor(white: 0.18, alpha: 1.0)
        static let circle = UIColor(white: 0.28, alpha: 1.0)
        static let accent = UIColor.systemYellow
        static let searchBg = UIColor(white: 0.12, alpha: 1.0)
        static let fabBg = UIColor(white: 0.12, alpha: 1.0)
        static let bottomBarBg = UIColor(white: 0.12, alpha: 1)
        static let bottomBarHeight: CGFloat = 56
    }

    enum Layout {
        static let separatorInset = UIEdgeInsets(top: 0, left: 50, bottom: 0, right: 16)

        static let footerHeight: CGFloat = 44

        static let fabSize: CGFloat = 44
        static let fabTrailing: CGFloat = 18
        static let fabBottom: CGFloat = 18

        static let iconLeading: CGFloat = 16
        static let iconTop: CGFloat = 14
        static let iconSize: CGFloat = 22

        static let textLeading: CGFloat = 12
        static let textTrailing: CGFloat = 16
        static let textTop: CGFloat = 12
        static let textBottom: CGFloat = 12
    }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "dd/MM/yy"
        return f
    }()
}
