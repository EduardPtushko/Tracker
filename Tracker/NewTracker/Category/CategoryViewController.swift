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
        static let tableBottomInset: CGFloat = 90
        static let buttonHorizontalInset: CGFloat = 20
        static let buttonBottomSpacing: CGFloat = 16
        static let emptyStateHorizontalInset: CGFloat = 16
    }

    // MARK: - Callbacks

    var didTapCategory: ((String) -> Void)?

    // MARK: - Private Properties

    private var viewModel: CategoryViewModel
    private let emptyStateView = EmptyStateView()
    private let addCategoryButton = TrackerButton(title: "Добавить категорию")

    // MARK: - UI Elements

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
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
        updateUI()
    }

    // MARK: - Private Methods

    private func setupView() {
        view.backgroundColor = .trackerWhite
        title = "Категория"
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.configure(
            image: UIImage(resource: .emptyListPlaceholder),
            text: "Привычки и события можно объединить по смыслу"
        )

        view.addSubviews([tableView, emptyStateView, addCategoryButton])

        tableView.register(
            CategoryTableViewCell.self,
            forCellReuseIdentifier: CategoryTableViewCell.identifier
        )
        tableView.delegate = self
        tableView.dataSource = self
    }

    private func setupBinding() {
        addCategoryButton.addAction(
            UIAction { [weak self] _ in
                self?.presentNewCategoryScreen()
            },
            for: .touchUpInside
        )

        viewModel.onCategoryStateChanged = { [weak self] update in
            guard let self else { return }
            switch update {
            case .reload:
                self.tableView.reloadData()
            case .delete(let row):
                self.tableView.deleteRows(at: [IndexPath(row: row, section: 0)] , with: .automatic)
                
            case .insert(let row):
                self.tableView.insertRows(at: [IndexPath(row: row, section: 0)], with: .automatic)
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

    private func presentNewCategoryScreen() {
        let newCategoryViewController = CategoryEditorViewController()
        newCategoryViewController.didTapReadyButton = { [weak self] text in
            self?.viewModel.addCategory(for: text)
        }
        let navController = UINavigationController(
            rootViewController: newCategoryViewController
        )
        present(navController, animated: true)
    }

    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: "Ошибка",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }

    private func updateUI() {
        let isEmpty = viewModel.categories.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }

    private func setupConstraints() {
        tableView.edgesToSuperview()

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
    
    private func deleteItem(at indexPath: IndexPath) {
        tableView.deleteRows(at: [indexPath], with: .automatic)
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
                withIdentifier: CategoryTableViewCell.identifier,
                for: indexPath
            ) as? CategoryTableViewCell
        else {
            return UITableViewCell()
        }
        let category = viewModel.categories[indexPath.row]
        let isSelected = viewModel.isCategorySelected(at: indexPath.row)
        let isLastRow = indexPath.row == viewModel.categories.count - 1

        cell.configure(with: category, isChecked: isSelected)
        cell.showSeparator(!isLastRow)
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
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let category = viewModel.categories[indexPath.row]
        
        return UIContextMenuConfiguration(identifier: indexPath as NSCopying, previewProvider: nil) {[weak self] _ in
            let edictAction = UIAction(title: "Редактировать") { [weak self] _ in

                let categoryEditorController = CategoryEditorViewController(text: category)
                categoryEditorController.didTapReadyButton = { [weak self] newTitle in
                    self?.viewModel.updateCategory(oldTitle: category, newTitle: newTitle)
                }
                let navController = UINavigationController(rootViewController: categoryEditorController)
                self?.present(navController, animated: true)
            }
            
            let deleteAction = UIAction(title: "Удалить", attributes: .destructive) { [weak self] _ in
                self?.viewModel.deleteCategory(for: category)
            }
            
            return UIMenu(title: "", children: [edictAction, deleteAction])
        }
    }

}

// MARK: - Preview

#Preview("Categories") {
    let store = TrackerDataStore(context: CoreDataStack.preview.viewContext)
    store.seedMockDataIfNeeded()
    let categoryViewModel = CategoryViewModel(trackerStore: store, selectedCategory: "Обучение")

    return UINavigationController(
        rootViewController: CategoryViewController(
            viewModel: categoryViewModel,
            
        )
    )
}

#Preview("Empty Categories") {
    let store = TrackerDataStore(context: CoreDataStack.preview.viewContext)
    try? store.deleteAllCategories()
    let categoryViewModel = CategoryViewModel(trackerStore: store)

    return UINavigationController(
        rootViewController: CategoryViewController(viewModel: categoryViewModel)
    )
}
