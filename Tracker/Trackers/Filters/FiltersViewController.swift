//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 09.12.2026.
//

import UIKit

final class FiltersViewController: UIViewController {

    private enum Layout {
        static let tableTopInset: CGFloat = 24
        static let tableBottomInset: CGFloat = 90
        static let tableHorizontalInset: CGFloat = 16
    }

    // MARK: - UI Elements

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .trackerWhite
        tableView.isScrollEnabled = false
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(
            top: Layout.tableTopInset,
            left: 0,
            bottom: Layout.tableBottomInset,
            right: 0
        )

        return tableView
    }()

    private let viewModel: FiltersViewModel

    // MARK: - Init

    init(viewModel: FiltersViewModel = FiltersViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        title = "Фильтры"
        view.backgroundColor = .trackerWhite
        view.addSubview(tableView)
        tableView.edgesToSuperview(
            insets: UIEdgeInsets(
                top: 0,
                left: Layout.tableHorizontalInset,
                bottom: 0,
                right: Layout.tableHorizontalInset
            )
        )
        tableView.register(
            SelectionTableViewCell.self,
            forCellReuseIdentifier: SelectionTableViewCell.identifier
        )
        tableView.dataSource = self
        tableView.delegate = self
    }
}

// MARK: - UITableViewDataSource

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        viewModel.allFiltersCount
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
        let isLast = viewModel.allFiltersCount - 1 == indexPath.row
        let filter = viewModel.titleForCell(at: indexPath.row)
        let isSelected = viewModel.isFilterSelected(at: indexPath.row)

        cell.configure(with: filter, isChecked: isSelected)
        cell.showSeparator(!isLast)
        cell.configureCorners(isFirst: isFirst, isLast: isLast)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension FiltersViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        viewModel.selectFilter(at: indexPath.row)
        tableView.reloadData()
    }

}

// MARK: - Previews

#Preview("Filters") {
    let store = TrackerDataStore.preview
    store.seedMockDataIfNeeded()
    let filtersViewModel = FiltersViewModel()
    filtersViewModel.selectFilter(at: 2)

    return UINavigationController(
        rootViewController: FiltersViewController(
            viewModel: filtersViewModel
        )
    )
}
