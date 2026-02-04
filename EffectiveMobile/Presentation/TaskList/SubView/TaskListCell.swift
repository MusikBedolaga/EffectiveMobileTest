import UIKit

final class TaskListCell: UITableViewCell {

    private let icon = UIImageView()
    private let titleLabel = UILabel()
    private let detailsLabel = UILabel()
    private let dateLabel = UILabel()
    private let stack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        backgroundColor = TaskListStyle.bg
        selectionStyle = .none

        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.contentMode = .scaleAspectFit

        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = TaskListStyle.primary
        titleLabel.numberOfLines = 1

        detailsLabel.font = .systemFont(ofSize: 13, weight: .regular)
        detailsLabel.textColor = TaskListStyle.secondary
        detailsLabel.numberOfLines = 2

        dateLabel.font = .systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = UIColor(white: 0.45, alpha: 1.0)
        dateLabel.numberOfLines = 1

        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(detailsLabel)
        stack.addArrangedSubview(dateLabel)

        contentView.addSubview(icon)
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            icon.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            icon.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            icon.widthAnchor.constraint(equalToConstant: 22),
            icon.heightAnchor.constraint(equalToConstant: 22),

            stack.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }

    func configure(title: String, details: String, date: Date, isDone: Bool) {
        let circle = UIImage(systemName: isDone ? "checkmark.circle.fill" : "circle")
        icon.image = circle
        icon.tintColor = isDone ? TaskListStyle.accent : TaskListStyle.separator

        if isDone {
            let attr = NSAttributedString(
                string: title,
                attributes: [
                    .foregroundColor: TaskListStyle.secondary,
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .strikethroughColor: TaskListStyle.secondary
                ]
            )
            titleLabel.attributedText = attr
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = title
            titleLabel.textColor = TaskListStyle.primary
        }

        detailsLabel.text = details
        dateLabel.text = TaskListStyle.dateString(date)
    }
}
