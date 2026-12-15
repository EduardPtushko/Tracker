//
//  StatisticsViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 23.10.2026.
//

import UIKit

final class StatisticsViewController: UIViewController {

    private enum Layout {
        static let tableTopInset: CGFloat = 24
        static let tableBottomInset: CGFloat = 90
        static let tableHorizontalInset: CGFloat = 16
        static let emptyStateHorizontalInset: CGFloat = 16
    }

    // MARK: - Private Properties

    private let viewModel: StatisticsViewModel
    private let emptyStateView = EmptyStateView()

    // MARK: - UI Elements

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .trackerWhite
        tableView.separatorStyle = .none
        tableView.allowsSelection = false
        tableView.isScrollEnabled = false
        tableView.contentInset = UIEdgeInsets(
            top: 0,
            left: 0,
            bottom: Layout.tableBottomInset,
            right: 0
        )
        tableView.tableHeaderView = UIView(
            frame: CGRect(x: 0, y: 0, width: 0, height: Layout.tableTopInset)
        )
        return tableView
    }()

    // MARK: - Init

    init(viewModel: StatisticsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycles

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupBindings()
        updateUI()
    }

    // MARK: - Private Methods

    private func setupBindings() {
        viewModel.dataStoreChanged = { [weak self] _ in
            self?.updateUI()
        }
    }

    private func setupView() {
        view.backgroundColor = .trackerWhite
        title = L10n.Statistics.title
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .automatic

        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.configure(
            image: UIImage(resource: .noneOfStatistics),
            text: L10n.Statistics.emptyState
        )

        view.addSubviews([tableView, emptyStateView])

        tableView.register(
            StatisticsTableViewCell.self,
            forCellReuseIdentifier: StatisticsTableViewCell.identifier
        )

        tableView.dataSource = self
    }

    private func updateUI() {
        let hasData = viewModel.isStatisticsAvailable()
        tableView.isScrollEnabled = hasData
        emptyStateView.isHidden = hasData
        tableView.reloadData()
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

        ])
    }
}

// MARK: - UITableViewDataSource

extension StatisticsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        viewModel.isStatisticsAvailable() ? viewModel.indicatorsCount : 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        guard
            let cell = tableView.dequeueReusableCell(
                withIdentifier: StatisticsTableViewCell.identifier,
                for: indexPath
            ) as? StatisticsTableViewCell
        else {
            return UITableViewCell()
        }
        let item = viewModel.makeForCell(index: indexPath.row)
        cell.configure(with: item.value, titleText: item.title)
        return cell
    }

}

// MARK: - Preview

#Preview {
    let store = TrackerDataStore.preview
    let statisticsController = StatisticsViewController(
        viewModel: StatisticsViewModel(dataStore: store)
    )

    let navController = UINavigationController(
        rootViewController: statisticsController
    )
    navController.navigationBar.prefersLargeTitles = true
    return navController
}

#Preview("Empty Statistics") {
    let store = TrackerDataStore.emptyPreview
    let viewModel = StatisticsViewModel(dataStore: store)
    let navController = UINavigationController(
        rootViewController: StatisticsViewController(viewModel: viewModel)
    )
    navController.navigationBar.prefersLargeTitles = true
    return navController
}
