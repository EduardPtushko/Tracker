//
//  CategoryTableViewCell.swift
//  Tracker
//
//  Created by Eduard Ptushko on 26.11.2026.
//

import UIKit

final class CategoryTableViewCell: UITableViewCell {

    private enum Layout {
        static let horizontalInset: CGFloat = 16
        static let elementSpacing: CGFloat = 12
        static let separatorHeight: CGFloat = 0.5
        static let checkImageSize: CGFloat = 24
        static let contentViewHeight: CGFloat = 75
        static let titleFontSize: CGFloat = 17
    }

    static let identifier = String(describing: CategoryTableViewCell.self)

    // MARK: - UI Elements

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(
            ofSize: Layout.titleFontSize,
            weight: .regular
        )
        label.textColor = .trackerBlack
        label.numberOfLines = 2
        return label
    }()

    private lazy var checkImage: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(
            pointSize: Layout.checkImageSize,
            weight: .medium
        )
        imageView.tintColor = .trackerBlue
        return imageView
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .trackerGray
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupView()
        setupConstraints()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        checkImage.image = nil
        separatorView.isHidden = false
    }

    // MARK: - Private Methods

    private func setupView() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .trackerBackgroundDay
        contentView.addSubviews([titleLabel, checkImage, separatorView])
    }

    private func setupConstraints() {
        let contentHeightConstraint = contentView.heightAnchor.constraint(
            equalToConstant: Layout.contentViewHeight
        )
        contentHeightConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            contentHeightConstraint,

            titleLabel.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            titleLabel.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
            ),
            titleLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: checkImage.leadingAnchor,
                constant: -Layout.elementSpacing
            ),

            checkImage.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.horizontalInset
            ),
            checkImage.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
            ),
            checkImage.widthAnchor.constraint(
                equalToConstant: Layout.checkImageSize
            ),
            checkImage.heightAnchor.constraint(
                equalToConstant: Layout.checkImageSize
            ),

            separatorView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            separatorView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.horizontalInset
            ),
            separatorView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor
            ),
            separatorView.heightAnchor.constraint(
                equalToConstant: Layout.separatorHeight
            ),
        ])
    }

    // MARK: - Public Methods

    func showSeparator(_ isVisible: Bool) {
        separatorView.isHidden = !isVisible
    }

    func configure(with category: String, isChecked: Bool = false) {
        titleLabel.text = category
        checkImage.image =
            isChecked ? UIImage(systemName: SystemImage.checkmark) : nil
    }
}

// MARK: - Preview

#Preview {
    final class PreviewTableViewController: UITableViewController {
        private let items: [(title: String, isChecked: Bool)] = [
            ("Важное", true),
            ("Радостные мелочи", false),
            ("Самочувствие и здоровье", false),
        ]

        override func viewDidLoad() {
            super.viewDidLoad()
            tableView.register(
                CategoryTableViewCell.self,
                forCellReuseIdentifier: CategoryTableViewCell.identifier
            )
            tableView.separatorStyle = .none
        }

        override func tableView(
            _ tableView: UITableView,
            numberOfRowsInSection section: Int
        ) -> Int {
            items.count
        }

        override func tableView(
            _ tableView: UITableView,
            cellForRowAt indexPath: IndexPath
        ) -> UITableViewCell {
            guard
                let cell = tableView.dequeueReusableCell(
                    withIdentifier: CategoryTableViewCell.identifier,
                    for: indexPath
                ) as? CategoryTableViewCell
            else {
                return UITableViewCell()
            }

            let item = items[indexPath.row]
            let isLastRow = indexPath.row == items.count - 1

            cell.configure(with: item.title, isChecked: item.isChecked)
            cell.showSeparator(!isLastRow)
            return cell
        }
    }

    return PreviewTableViewController(style: .insetGrouped)
}
