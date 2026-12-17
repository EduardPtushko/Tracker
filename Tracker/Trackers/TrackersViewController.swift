//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 22.10.2026.
//

import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Constants

    private enum Layout {
        static let horizontalInset: CGFloat = 16
        static let interitemSpacing: CGFloat = 16
        static let topCollectionInset: CGFloat = 24
        static let bottomCollectionInset: CGFloat = 80
        static let headerHeight: CGFloat = 48
        static let columnsCount: CGFloat = 2
        static let cellAspectRatio: CGFloat = 4.0 / 4.5
        static let datePickerWidth: CGFloat = 100
        static let filtersButtonWidth: CGFloat = 114
        static let filtersButtonHeight: CGFloat = 50
        static let filtersButtonBottomOffset: CGFloat = 16
    }

    // MARK: - UI Elements

    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.preferredDatePickerStyle = .compact
        picker.datePickerMode = .date
        picker.addAction(
            UIAction { [weak self, weak picker] action in
                guard let picker else {
                    return
                }
                self?.viewModel.updateDate(picker.date)
            },
            for: .valueChanged
        )
        return picker
    }()

    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = L10n.Trackers.search
        return controller
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let collectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .trackerWhite
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(
            top: Layout.topCollectionInset,
            left: 0,
            bottom: Layout.bottomCollectionInset,
            right: 0
        )
        collectionView.register(
            TrackersCollectionViewCell.self,
            forCellWithReuseIdentifier: TrackersCollectionViewCell.identifier
        )
        collectionView.register(
            CategoryHeader.self,
            forSupplementaryViewOfKind: UICollectionView
                .elementKindSectionHeader,
            withReuseIdentifier: CategoryHeader.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()

    private lazy var filtersButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(L10n.Filters.title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .regular)
        button.backgroundColor = .trackerBlue
        button.layer.cornerRadius = 16
        button.addAction(
            UIAction { [weak self] _ in
                self?.presentTrackersFiltersScreen()
            },
            for: .touchUpInside
        )
        return button
    }()

    private lazy var emptyStateView: EmptyStateView = {
        let view = EmptyStateView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Private Properties

    private var viewModel: TrackersViewModel
    private let analyticService: AnalyticsServiceProtocol
    // MARK: - Init

    init(
        viewModel: TrackersViewModel,
        analyticService: AnalyticsServiceProtocol = AnalyticsService.shared
    ) {
        self.viewModel = viewModel
        self.analyticService = analyticService
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycles

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupView()
        setupConstraints()
        setupBinding()
        viewModel.viewDidLoad()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analyticService.report(event: .open, screen: .main)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analyticService.report(event: .close, screen: .main)
    }

    // MARK: - Private Methods

    private func setupView() {
        view.backgroundColor = .trackerWhite
        view.addSubviews([collectionView, emptyStateView, filtersButton])
    }

    private func setupNavigationBar() {
        title = L10n.Trackers.title
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: SystemImage.plus),
            primaryAction: UIAction { [weak self] _ in
                self?.presentTrackerTypeSelection()
            }
        )

        addButton.tintColor = .trackerBlack
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            customView: datePicker
        )
    }

    private func setupConstraints() {
        collectionView.edgesToSuperview()
        NSLayoutConstraint.activate([
            datePicker.widthAnchor.constraint(
                equalToConstant: Layout.datePickerWidth
            ),

            emptyStateView.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            ),
            emptyStateView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            emptyStateView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.horizontalInset
            ),

            filtersButton.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            filtersButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.filtersButtonBottomOffset
            ),
            filtersButton.widthAnchor.constraint(
                equalToConstant: Layout.filtersButtonWidth
            ),
            filtersButton.heightAnchor.constraint(
                equalToConstant: Layout.filtersButtonHeight
            ),
        ])
    }

    private func updateUI() {
        let isEmpty = !viewModel.hasAnyTrackersForSelectedDate
        collectionView.isScrollEnabled = !isEmpty
        emptyStateView.isHidden = !isEmpty
        filtersButton.isHidden = !viewModel
            .hasTrackersForSelectedDateIgnoringFilters
        filtersButton.setTitleColor(
            viewModel.isFilterActive ? .trackerRed : .white,
            for: .normal
        )

        if isEmpty {
            if viewModel.isSearchActive || viewModel.isFilterActive {
                emptyStateView.configure(
                    image: UIImage(resource: .nothingFoundPlaceholder),
                    text:
                        L10n.Trackers.emptySearch
                )
            } else {
                emptyStateView.configure(
                    image: UIImage(resource: .emptyListPlaceholder),
                    text:
                        L10n.Trackers.emptyState
                )
            }
        }
    }

    private func setupBinding() {
        viewModel.onTrackersUpdated = { [weak self] _ in
            self?.collectionView.reloadData()
            self?.updateUI()
        }

        viewModel.onDateUpdated = { [weak self] date in
            self?.datePicker.setDate(date, animated: true)
        }

        viewModel.onError = { [weak self] message in
            self?.showErrorAlert(message: message)
        }
    }

    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: L10n.Common.error,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.Common.ok, style: .default))
        present(alert, animated: true)
    }

    private func presentTrackerTypeSelection() {
        analyticService.report(event: .click, screen: .main, item: .addTrack)
        let chooseTrackerViewController = TrackerTypeSelectionViewController(
            dataStore: viewModel.makeTrackerCreationDataStore()
        )
        let newTrackerViewController = UINavigationController(
            rootViewController: chooseTrackerViewController
        )
        present(newTrackerViewController, animated: true)
    }

    private func presentDeleteConfirmation(for trackerId: UUID) {
        analyticService.report(event: .click, screen: .main, item: .delete)
        let alert = UIAlertController(
            title: nil,
            message: L10n.Trackers.deleteConfirmation,
            preferredStyle: .actionSheet
        )

        alert.addAction(
            UIAlertAction(
                title: L10n.Common.delete,
                style: .destructive,
                handler: { [weak self] _ in
                    self?.viewModel.deleteTracker(with: trackerId)
                }
            )
        )
        alert.addAction(
            UIAlertAction(title: L10n.Common.cancel, style: .cancel)
        )
        present(alert, animated: true)
    }

    private func presentTrackersFiltersScreen() {
        analyticService.report(event: .click, screen: .main, item: .filter)
        let filterViewModel = FiltersViewModel(
            selectedFilter: viewModel.selectedFilter
        )
        filterViewModel.onFilterSelected = { [weak self] filter in
            self?.viewModel.updateFilter(filter)
            self?.dismiss(animated: true)
        }
        let controller = FiltersViewController(viewModel: filterViewModel)

        let navFiltersController = UINavigationController(
            rootViewController: controller
        )
        present(navFiltersController, animated: true)
    }

}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel.numberOfSections()
    }

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        viewModel.numberOfItems(in: section)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard
            let cell =
                collectionView.dequeueReusableCell(
                    withReuseIdentifier: TrackersCollectionViewCell.identifier,
                    for: indexPath
                ) as? TrackersCollectionViewCell,
            let cellViewModel = viewModel.cellViewModel(
                section: indexPath.section,
                item: indexPath.row
            )
        else {
            return UICollectionViewCell()
        }

        cell.delegate = self
        cell.configure(with: cellViewModel)
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            guard
                let header = collectionView.dequeueReusableSupplementaryView(
                    ofKind: kind,
                    withReuseIdentifier: CategoryHeader.reuseIdentifier,
                    for: indexPath
                ) as? CategoryHeader
            else {
                return UICollectionReusableView()
            }

            let categoryTitle = viewModel.categoryTitle(at: indexPath.section)

            header.configure(with: categoryTitle)

            return header
        }
        return UICollectionReusableView()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {

        let totalHorizontalPadding =
            Layout.horizontalInset * 2 + Layout.interitemSpacing
            * (Layout.columnsCount - 1)
        let availableWidth =
            collectionView.frame.width - CGFloat(totalHorizontalPadding)
        let cellWidth = availableWidth / Layout.columnsCount
        return CGSize(
            width: cellWidth,
            height: cellWidth * Layout.cellAspectRatio
        )
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        Layout.interitemSpacing
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(
            top: 0,
            left: Layout.horizontalInset,
            bottom: 0,
            right: Layout.horizontalInset
        )
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.frame.width, height: Layout.headerHeight)
    }
}

// MARK: - UICollectionViewDelegate

extension TrackersViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first,
            let cellViewModel = viewModel.cellViewModel(
                section: indexPath.section,
                item: indexPath.row
            )
        else { return nil }

        let pinTitle =
            cellViewModel.isPinned
            ? L10n.Trackers.unpinTitle : L10n.Trackers.pinTitle
        let pinAction = UIAction(title: pinTitle) { [weak self] _ in
            self?.viewModel.togglePin(for: cellViewModel.id)
        }

        let editAction = UIAction(title: L10n.Common.edit) { [weak self] _ in
            guard let self,
                let edit = self.viewModel.trackerForEditing(
                    id: cellViewModel.id
                )
            else { return }

            analyticService.report(event: .click, screen: .main, item: .edit)

            let navController = UINavigationController(
                rootViewController: ConfigureTrackerViewController(
                    dataStore: self.viewModel.makeTrackerCreationDataStore(),
                    mode: .edit(
                        tracker: edit.tracker,
                        category: edit.category,
                        countOfDays: edit.completedDaysCount
                    )
                )
            )
            self.present(navController, animated: true)
        }

        let deleteAction = UIAction(
            title: L10n.Common.delete,
            attributes: .destructive
        ) { [weak self] _ in
            self?.presentDeleteConfirmation(for: cellViewModel.id)
        }

        return UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: nil
        ) { _ in
            UIMenu(children: [pinAction, editAction, deleteAction])
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfiguration configuration: UIContextMenuConfiguration,
        highlightPreviewForItemAt indexPath: IndexPath
    ) -> UITargetedPreview? {
        guard
            let cell = collectionView.cellForItem(at: indexPath)
                as? TrackersCollectionViewCell
        else {
            return nil
        }

        let parameters = UIPreviewParameters()
        parameters.visiblePath = UIBezierPath(
            roundedRect: cell.cardView.bounds,
            cornerRadius: cell.cardView.layer.cornerRadius
        )

        return UITargetedPreview(view: cell.cardView, parameters: parameters)
    }
}

extension TrackersViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.updateSearchText(searchController.searchBar.text)
    }
}

// MARK: - TrackersCollectionViewCellDelegate

extension TrackersViewController: TrackersCollectionViewCellDelegate {
    func didTapCompleteButton(for trackerId: UUID) {
        analyticService.report(event: .click, screen: .main, item: .track)
        viewModel.toggleRecord(for: trackerId)
    }
}

// MARK: - Previews

#Preview("Categories - Default") {
    let store = TrackerDataStore.preview
    let trackerController = TrackersViewController(
        viewModel: TrackersViewModel(
            dataStore: store,
            filterStorage: MockFilterStorage(initialFilter: .allTrackers)
        )
    )
    let navController = UINavigationController(
        rootViewController: trackerController
    )
    navController.navigationBar.prefersLargeTitles = true
    return navController
}

#Preview("Categories - Completed Filter") {
    let store = TrackerDataStore.preview
    let viewModel = TrackersViewModel(
        dataStore: store,
        filterStorage: MockFilterStorage(initialFilter: .endedTrackers)
    )
    let trackerController = TrackersViewController(viewModel: viewModel)
    let navController = UINavigationController(
        rootViewController: trackerController
    )
    navController.navigationBar.prefersLargeTitles = true
    return navController
}

#Preview("Empty categories") {
    let trackerController = TrackersViewController(
        viewModel: TrackersViewModel(dataStore: TrackerDataStore.emptyPreview)
    )
    let navController = UINavigationController(
        rootViewController: trackerController
    )
    navController.navigationBar.prefersLargeTitles = true
    return navController
}
