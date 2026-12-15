//
//  ConfigureTrackerViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 03.11.2026.
//

import UIKit

enum ConfigureTrackerMode {
    case create(TrackerType)
    case edit(tracker: Tracker, category: String, countOfDays: Int)

    var trackerType: TrackerType {
        switch self {
        case .create(let type): type
        case .edit(let tracker, _, _):
            tracker.schedule != nil ? .habit : .irregular
        }
    }

    var navBarTitle: String {
        switch self {
        case .create(let type):
            type == .habit
                ? L10n.ConfigureTracker.newHabitTitle
                : L10n.ConfigureTracker.newEventTitle
        case .edit:
            trackerType == .habit
                ? L10n.ConfigureTracker.editHabitTitle
                : L10n.ConfigureTracker.editEventTitle
        }
    }

    var buttonTitle: String {
        switch self {
        case .create: L10n.Common.create
        case .edit: L10n.Common.save
        }
    }
}

final class ConfigureTrackerViewController: UIViewController {

    private struct FormState {
        var id: UUID?
        var name: String = ""
        var schedule: Set<WeekDay> = []
        var category: String?
        var emoji: String?
        var color: UIColor?
        var isPinned: Bool = false

        var trimmedName: String {
            name.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        init(mode: ConfigureTrackerMode) {
            if case .edit(let tracker, let category, _) = mode {
                self.id = tracker.id
                self.isPinned = tracker.isPinned
                self.name = tracker.name
                self.schedule = tracker.schedule ?? []
                self.category = category
                self.emoji = tracker.emoji
                self.color = tracker.color
            }
        }

        func isValid(for type: TrackerType) -> Bool {
            let hasName = !trimmedName.isEmpty
            let hasBasics = category != nil && emoji != nil && color != nil
            let hasValidSchedule = type == .irregular || !schedule.isEmpty
            return hasName && hasBasics && hasValidSchedule
        }

        func buildTracker(for type: TrackerType) -> Tracker? {
            guard isValid(for: type), let color, let emoji else { return nil }

            return Tracker(
                id: id ?? UUID(),
                name: trimmedName,
                color: color,
                emoji: emoji,
                schedule: type == .habit ? schedule : nil,
                isPinned: isPinned
            )
        }
    }

    private enum Layout {
        static let contentSpacing: CGFloat = 24
        static let contentVerticalInset: CGFloat = 24
        static let contentHorizontalInset: CGFloat = 16
        static let buttonsSpacing: CGFloat = 8
        static let buttonsHeight: CGFloat = 60
        static let buttonsHorizontalInset: CGFloat = 20
        static let bottomPadding: CGFloat = 16
        static let scrollBottomSpacing: CGFloat = 16
    }

    // MARK: - Private Properties

    private let dataStore: any TrackerDataStoreProtocol
    private let mode: ConfigureTrackerMode
    private var type: TrackerType {
        mode.trackerType
    }

    private var formState: FormState {
        didSet {
            createButton.isEnabled = formState.isValid(for: type)
        }
    }

    // MARK: - UI Elements

    private lazy var countDaysLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()

    private let trackersCollectionView = TrackerCustomizationCollectionView()
    private let nameInputView = TrackerNameInputView()
    private lazy var optionsCardView = TrackerOptionsCardView(type: type)

    private lazy var createButton = CreateTrackerButton(
        title: mode.buttonTitle,
        style: .primary
    )
    private let cancelButton = CreateTrackerButton(
        title: L10n.Common.cancel,
        style: .cancel
    )

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.backgroundColor = .systemBackground
        scrollView.keyboardDismissMode = .onDrag
        return scrollView
    }()

    private lazy var contentStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            countDaysLabel,
            nameInputView, optionsCardView, trackersCollectionView,
        ])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = Layout.contentSpacing
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(
            top: Layout.contentVerticalInset,
            left: 0,
            bottom: Layout.contentVerticalInset,
            right: 0
        )
        return stack
    }()

    private lazy var buttonsStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [cancelButton, createButton])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = Layout.buttonsSpacing
        stack.distribution = .fillEqually
        return stack
    }()

    // MARK: - Init

    init(dataStore: any TrackerDataStoreProtocol, mode: ConfigureTrackerMode) {
        self.dataStore = dataStore
        self.mode = mode
        self.formState = FormState(mode: mode)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupBindings()
    }

    // MARK: - Private Methods

    private func setupView() {
        title = mode.navBarTitle
        view.backgroundColor = .trackerWhite
        view.addSubview(scrollView)
        view.addSubview(buttonsStack)
        scrollView.addSubview(contentStack)
        trackersCollectionView.trackerDelegate = self
        contentStack.setCustomSpacing(16, after: countDaysLabel)
        contentStack.setCustomSpacing(8, after: optionsCardView)

        if case .edit(let tracker, let category, let countOfDays) = mode {
            updateScheduleRowSubtitle()
            countDaysLabel.isHidden = false
            countDaysLabel.text = "\(countOfDays)"
            nameInputView.setText(tracker.name)
            optionsCardView.setCategorySubtitle(category)
            trackersCollectionView.select(
                emoji: tracker.emoji,
                color: tracker.color
            )
        }
        createButton.isEnabled = formState.isValid(for: type)
    }

    private func setupConstraints() {

        NSLayoutConstraint.activate([
            buttonsStack.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.bottomPadding
            ),
            buttonsStack.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.buttonsHorizontalInset
            ),
            buttonsStack.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.buttonsHorizontalInset
            ),
            buttonsStack.heightAnchor.constraint(
                equalToConstant: Layout.buttonsHeight
            ),

            scrollView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(
                equalTo: buttonsStack.topAnchor,
                constant: -Layout.scrollBottomSpacing
            ),

            contentStack.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor
            ),
            contentStack.leadingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.leadingAnchor
            ),
            contentStack.trailingAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.trailingAnchor
            ),
            contentStack.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor
            ),
            contentStack.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor
            ),

            nameInputView.leadingAnchor.constraint(
                equalTo: contentStack.leadingAnchor,
                constant: Layout.contentHorizontalInset
            ),
            nameInputView.trailingAnchor.constraint(
                equalTo: contentStack.trailingAnchor,
                constant: -Layout.contentHorizontalInset
            ),
            optionsCardView.leadingAnchor.constraint(
                equalTo: contentStack.leadingAnchor,
                constant: Layout.contentHorizontalInset
            ),
            optionsCardView.trailingAnchor.constraint(
                equalTo: contentStack.trailingAnchor,
                constant: -Layout.contentHorizontalInset
            ),
        ])
    }

    private func setupBindings() {
        nameInputView.onTextChanged = { [weak self] text in
            self?.formState.name = text
        }

        optionsCardView.onCategoryTap = { [weak self] in
            self?.didTapCategory()
        }

        optionsCardView.onScheduleTap = { [weak self] in
            self?.didTapSchedule()
        }

        createButton.addAction(
            UIAction { [weak self] _ in
                self?.didTapSubmitButton()
            },
            for: .touchUpInside
        )

        cancelButton.addAction(
            UIAction { [weak self] _ in
                self?.didTapCancelButton()
            },
            for: .touchUpInside
        )
    }

    private func updateScheduleRowSubtitle() {
        guard type == .habit else { return }

        let subtitle: String? =
            switch formState.schedule.count {
            case 0: nil
            case WeekDay.allCases.count: "Каждый день"
            default:
                formState.schedule
                    .sorted { $0.rawValue < $1.rawValue }
                    .map(\.shortName)
                    .joined(separator: ", ")
            }
        optionsCardView.setScheduleSubtitle(subtitle)
    }

    // MARK: - Actions

    private func didTapSchedule() {
        let scheduleViewController = ScheduleViewController(
            scheduledDays: formState.schedule
        )
        scheduleViewController.delegate = self
        navigationController?.pushViewController(
            scheduleViewController,
            animated: true
        )
    }

    private func didTapCategory() {
        let viewModel = CategoryViewModel(
            trackerStore: dataStore,
            selectedCategory: formState.category
        )
        let categoryViewController = CategoryViewController(
            viewModel: viewModel
        )
        categoryViewController.didTapCategory = { [weak self] category in
            self?.formState.category = category
            self?.optionsCardView.setCategorySubtitle(category)
        }
        navigationController?.pushViewController(
            categoryViewController,
            animated: true
        )
    }

    private func didTapSubmitButton() {

        guard let categoryTitle = formState.category,
            let tracker = formState.buildTracker(for: type)
        else { return }

        do {
            switch mode {
            case .create:
                try dataStore.addTracker(
                    tracker,
                    toCategoryWithTitle: categoryTitle
                )
                view.window?.rootViewController?.dismiss(
                    animated: true
                )
            case .edit:
                try dataStore.updateTracker(
                    tracker,
                    inCategoryWithTitle: categoryTitle
                )
                dismiss(animated: true)
            }

        } catch {
            assertionFailure("Failed to save tracker: \(error)")
        }
    }

    private func didTapCancelButton() {
        dismiss(animated: true)
    }
}

// MARK: - ScheduleViewControllerDelegate

extension ConfigureTrackerViewController: ScheduleViewControllerDelegate {
    func didSelectSchedule(schedule: Set<WeekDay>) {
        formState.schedule = schedule
        updateScheduleRowSubtitle()
    }
}

// MARK: - TrackerCustomizationCollectionViewDelegate

extension ConfigureTrackerViewController:
    TrackerCustomizationCollectionViewDelegate
{
    func selectView(
        _ view: TrackerCustomizationCollectionView,
        didSelectEmoji emoji: String
    ) {
        formState.emoji = emoji
    }

    func selectView(
        _ view: TrackerCustomizationCollectionView,
        didSelectColor color: UIColor
    ) {
        formState.color = color
    }
}

// MARK: - Preview

#Preview("Create Habit") {
    let store = TrackerDataStore(context: CoreDataStack.preview.viewContext)
    return UINavigationController(
        rootViewController:
            ConfigureTrackerViewController(
                dataStore: store,
                mode: .create(.habit)
            )
    )
}

#Preview("Create Irregular Event") {
    let store = TrackerDataStore(context: CoreDataStack.preview.viewContext)
    return UINavigationController(
        rootViewController:
            ConfigureTrackerViewController(
                dataStore: store,
                mode: .create(.irregular)
            )
    )
}

#Preview("Edit Mode") {
    let store = TrackerDataStore(context: CoreDataStack.preview.viewContext)
    return UINavigationController(
        rootViewController:
            ConfigureTrackerViewController(
                dataStore: store,
                mode: .edit(
                    tracker: MockTrackerData.pinnedTracker,
                    category: MockTrackerData.defaultCategory,
                    countOfDays: 2
                )
            )
    )
}
