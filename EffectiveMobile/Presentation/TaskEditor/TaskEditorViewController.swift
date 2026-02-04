import UIKit

final class TaskEditorViewController: UIViewController {

    var presenter: TaskEditorPresenterProtocol?

    private let dateLabel = UILabel()
    private let titleField = UITextField()
    private let detailsView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter?.viewDidLoad()
    }

    private func setupUI() {
        view.backgroundColor = .black
        navigationController?.navigationBar.tintColor = .systemYellow

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Сохранить",
            style: .done,
            target: self,
            action: #selector(saveTapped)
        )

        titleField.font = .systemFont(ofSize: 34, weight: .bold)
        titleField.textColor = .white
        titleField.placeholder = "Название"
        titleField.translatesAutoresizingMaskIntoConstraints = false

        dateLabel.font = .systemFont(ofSize: 14)
        dateLabel.textColor = UIColor(white: 0.55, alpha: 1)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false

        detailsView.font = .systemFont(ofSize: 17)
        detailsView.textColor = .white
        detailsView.backgroundColor = .clear
        detailsView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(titleField)
        view.addSubview(dateLabel)
        view.addSubview(detailsView)

        NSLayoutConstraint.activate([
            titleField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            titleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            dateLabel.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 8),
            dateLabel.leadingAnchor.constraint(equalTo: titleField.leadingAnchor),

            detailsView.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 16),
            detailsView.leadingAnchor.constraint(equalTo: titleField.leadingAnchor),
            detailsView.trailingAnchor.constraint(equalTo: titleField.trailingAnchor),
            detailsView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    @objc private func saveTapped() {
        presenter?.didTapSave(
            title: titleField.text ?? "",
            details: detailsView.text ?? ""
        )
    }
}

// MARK: - TaskEditorViewProtocol

extension TaskEditorViewController: TaskEditorViewProtocol {

    func show(title: String, details: String, dateText: String) {
        titleField.text = title
        detailsView.text = details
        dateLabel.text = dateText
        self.title = title.isEmpty ? "Новая задача" : ""
    }

    func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
