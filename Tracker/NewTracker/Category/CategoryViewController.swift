//
//  CategoryViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 03.11.2026.
//

import UIKit

final class CategoryViewController: UIViewController {

    private enum Layout {
        static let tableTopInset: CGFloat = 24
        static let tableHorizontalInset: CGFloat = 16
        static let tableBottomInset: CGFloat = 90
        static let buttonHorizontalInset: CGFloat = 20
        static let buttonBottomSpacing: CGFloat = 16
        static let emptyStateHorizontalInset: CGFloat = 16
    }

    // MARK: - Callbacks

    var didTapCategory: ((String) -> Void)?

    // MARK: - Private Properties

    private let viewModel: CategoryViewModel
    private let emptyStateView = EmptyStateView()
    private let addCategoryButton = TrackerButton(title: L10n.Category.addTitle)

    // MARK: - UI Elements

    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .trackerWhite
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(
            top: Layout.tableTopInset,
            left: 0,
            bottom: Layout.tableBottomInset,
            right: 0
        )

        return tableView
    }()

    // MARK: - Init

    init(
        viewModel: CategoryViewModel = CategoryViewModel()
    ) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        setupView()
        setupConstraints()
        setupBinding()
        viewModel.viewDidLoad()
    }

    // MARK: - Private Methods

    private func setupView() {
        view.backgroundColor = .trackerWhite
        title = L10n.Category.title
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.configure(
            image: UIImage(resource: .emptyListPlaceholder),
            text: L10n.Category.emptyState
        )

        view.addSubviews([tableView, emptyStateView, addCategoryButton])
        tableView.register(
            SelectionTableViewCell.self,
            forCellReuseIdentifier: SelectionTableViewCell.identifier
        )
        tableView.delegate = self
        tableView.dataSource = self
    }

    private func setupBinding() {
        addCategoryButton.addAction(
            UIAction { [weak self] _ in
                self?.presentCategoryEditor()
            },
            for: .touchUpInside
        )

        viewModel.onCategoryStateChanged = { [weak self] update in
            guard let self else { return }
            let count = self.viewModel.categories.count

            switch update {
            case .reload:
                self.tableView.reloadData()
            case .delete(let row):
                if count == 0 {
                    self.tableView.reloadData()
                } else {
                    self.tableView.deleteRows(
                        at: [IndexPath(row: row, section: 0)],
                        with: .automatic
                    )
                    self.updateSeparators()
                }
            case .insert(let row):
                if count == 1 {
                    self.tableView.reloadData()
                } else {
                    self.tableView.insertRows(
                        at: [IndexPath(row: row, section: 0)],
                        with: .automatic
                    )
                    self.updateSeparators()
                }
            }

            self.updateUI()
        }

        viewModel.onCategorySelected = { [weak self] chosenCategory in
            self?.didTapCategory?(chosenCategory)
            self?.navigationController?.popViewController(animated: true)
        }

        viewModel.onError = { [weak self] message in
            self?.showErrorAlert(message: message)
        }
    }

    private func updateSeparators() {
        let lastRow = viewModel.categories.count - 1
        for indexPath in tableView.indexPathsForVisibleRows ?? [] {
            if let cell = tableView.cellForRow(at: indexPath)
                as? SelectionTableViewCell
            {
                cell.showSeparator(indexPath.row != lastRow)
            }
        }
    }

    private func presentCategoryEditor(editing category: String? = nil) {
        let editorViewController = CategoryEditorViewController(text: category)
        editorViewController.didTapReadyButton = { [weak self] title in
            if let category {
                try self?.viewModel.updateCategory(
                    oldTitle: category,
                    newTitle: title
                )
            } else {
                try self?.viewModel.addCategory(for: title)
            }
        }

        present(
            UINavigationController(
                rootViewController: editorViewController
            ),
            animated: true
        )
    }

    private func presentDeleteConfirmation(for category: String) {
        let alert = UIAlertController(
            title: nil,
            message: L10n.Category.message,
            preferredStyle: .actionSheet
        )
        alert.addAction(
            UIAlertAction(
                title: L10n.Common.delete,
                style: .destructive,
                handler: { [weak self] _ in
                    self?.viewModel.deleteCategory(for: category)
                }
            )
        )
        alert.addAction(
            UIAlertAction(title: L10n.Common.cancel, style: .cancel)
        )
        present(alert, animated: true)
    }

    private func showErrorAlert(message: String) {
        DispatchQueue.main.async { [weak self] in
            let alert = UIAlertController(
                title: L10n.Common.error,
                message: message,
                preferredStyle: .alert
            )
            alert.addAction(
                UIAlertAction(title: L10n.Common.ok, style: .default)
            )
            self?.present(alert, animated: true)
        }
    }

    private func updateUI() {
        let isEmpty = viewModel.categories.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    private func setupConstraints() {
        tableView.edgesToSuperview(
            insets: UIEdgeInsets(
                top: 0,
                left: Layout.tableHorizontalInset,
                bottom: 0,
                right: Layout.tableHorizontalInset
            )
        )

        NSLayoutConstraint.activate([
            emptyStateView.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            ),
            emptyStateView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.emptyStateHorizontalInset
            ),
            emptyStateView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.emptyStateHorizontalInset
            ),

            addCategoryButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.buttonHorizontalInset
            ),
            addCategoryButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.buttonHorizontalInset
            ),
            addCategoryButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.buttonBottomSpacing
            ),
        ])
    }
}

// MARK: - UITableViewDataSource

extension CategoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        viewModel.categories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        guard
            let cell = tableView.dequeueReusableCell(
                withIdentifier: SelectionTableViewCell.identifier,
                for: indexPath
            ) as? SelectionTableViewCell
        else {
            return UITableViewCell()
        }
        let isFirst = indexPath.row == 0
        let isLast = indexPath.row == viewModel.categories.count - 1
        let category = viewModel.categories[indexPath.row]
        let isSelected = viewModel.isCategorySelected(at: indexPath.row)

        cell.configure(with: category, isChecked: isSelected)
        cell.showSeparator(!isLast)
        cell.configureCorners(isFirst: isFirst, isLast: isLast)

        return cell
    }
}

// MARK: - UITableViewDataDelegate

extension CategoryViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.selectCategory(at: indexPath.row)
    }

    func tableView(
        _ tableView: UITableView,
        contextMenuConfigurationForRowAt indexPath: IndexPath,
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        let category = viewModel.categories[indexPath.row]

        return UIContextMenuConfiguration(
            identifier: indexPath as NSCopying,
            previewProvider: nil
        ) { [weak self] _ in
            let editAction = UIAction(title: L10n.Common.edit) {
                [weak self] _ in
                self?.presentCategoryEditor(editing: category)
            }

            let deleteAction = UIAction(
                title: L10n.Common.delete,
                attributes: .destructive
            ) { [weak self] _ in
                self?.presentDeleteConfirmation(for: category)
            }

            return UIMenu(title: "", children: [editAction, deleteAction])
        }
    }
}

// MARK: - Previews

#Preview("Categories") {
    let store = TrackerDataStore.preview
    store.seedMockDataIfNeeded()
    let categoryViewModel = CategoryViewModel(
        trackerStore: store,
        selectedCategory: "Обучение"
    )

    return UINavigationController(
        rootViewController: CategoryViewController(
            viewModel: categoryViewModel,
        )
    )
}

#Preview("Empty Categories") {
    let store = TrackerDataStore.preview
    try? store.deleteAllCategories()
    let categoryViewModel = CategoryViewModel(trackerStore: store)

    return UINavigationController(
        rootViewController: CategoryViewController(viewModel: categoryViewModel)
    )
}
