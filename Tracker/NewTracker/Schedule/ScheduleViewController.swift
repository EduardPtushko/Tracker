//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 03.11.2026.
//

import UIKit

protocol ScheduleViewControllerDelegate: AnyObject {
    func didSelectSchedule(schedule: Set<WeekDay>)
}

final class ScheduleViewController: UIViewController {

    private enum Layout {
        static let tableTopInset: CGFloat = 24
        static let tableHorizontalInset: CGFloat = 16
        static let tableBottomSpacing: CGFloat = 16
        static let tableCornerRadius: CGFloat = 16
        static let tableRowHeight: CGFloat = 75

        static let buttonHorizontalInset: CGFloat = 20
        static let buttonBottomInset: CGFloat = 16
        static let buttonHeight: CGFloat = 60
    }

    // MARK: - Properties

    private let daysOfWeek: [WeekDay] = [
        .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday,
    ]
    private var scheduledDays: Set<WeekDay> = []
    weak var delegate: ScheduleViewControllerDelegate?

    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .trackerWhite
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = true
        tableView.showsVerticalScrollIndicator = false
        tableView.layer.cornerRadius = Layout.tableCornerRadius
        tableView.clipsToBounds = true

        return tableView
    }()

    private let readyButton = TrackerButton(title: L10n.Common.done)

    // MARK: - Init

    init(
        scheduledDays: Set<WeekDay>,
        delegate: ScheduleViewControllerDelegate? = nil
    ) {
        self.scheduledDays = scheduledDays
        self.delegate = delegate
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
    }

    // MARK: - Private Methods

    private func setupView() {
        view.backgroundColor = .systemBackground
        title = L10n.Schedule.title
        view.addSubviews([tableView, readyButton])

        tableView.dataSource = self
        tableView.register(
            ScheduleTableViewCell.self,
            forCellReuseIdentifier: ScheduleTableViewCell.reuseIdentifier
        )
        tableView.rowHeight = Layout.tableRowHeight

        readyButton.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                delegate?.didSelectSchedule(schedule: self.scheduledDays)
                navigationController?.popViewController(animated: true)
            },
            for: .touchUpInside
        )
    }

    private func setupConstraints() {
        let expectedTableHeight =
            Layout.tableRowHeight * CGFloat(daysOfWeek.count)
        let tableHeightConstraint = tableView.heightAnchor.constraint(
            equalToConstant: expectedTableHeight
        )
        tableHeightConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: Layout.tableTopInset
            ),
            tableView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.tableHorizontalInset
            ),
            tableView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.tableHorizontalInset
            ),
            tableView.bottomAnchor.constraint(
                lessThanOrEqualTo: readyButton.topAnchor,
                constant: -Layout.tableBottomSpacing
            ),
            tableHeightConstraint,

            readyButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.buttonHorizontalInset
            ),
            readyButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.buttonHorizontalInset
            ),
            readyButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.buttonBottomInset
            ),
            readyButton.heightAnchor.constraint(
                equalToConstant: Layout.buttonHeight
            ),
        ])
    }
}

// MARK: - UITableViewDataSource

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        daysOfWeek.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ScheduleTableViewCell.reuseIdentifier,
            for: indexPath
        )

        guard let scheduleCell = cell as? ScheduleTableViewCell else {
            return UITableViewCell()
        }
        scheduleCell.delegate = self

        let day = daysOfWeek[indexPath.row]
        let isOn = scheduledDays.contains(day)
        let isLastRow = indexPath.row == daysOfWeek.count - 1

        scheduleCell.configure(with: day, isOn: isOn)
        scheduleCell.showSeparator(!isLastRow)

        return scheduleCell
    }
}

// MARK: - ScheduleTableViewCellDelegate

extension ScheduleViewController: ScheduleTableViewCellDelegate {
    func didToggleSwitch(for day: WeekDay, isOn: Bool) {
        if isOn {
            scheduledDays.insert(day)
        } else {
            scheduledDays.remove(day)
        }
    }
}

// MARK: - Preview

#Preview {
    UINavigationController(
        rootViewController: ScheduleViewController(scheduledDays: [.friday])
    )
}
