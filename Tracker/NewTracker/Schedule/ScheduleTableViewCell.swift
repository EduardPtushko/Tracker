//
//  ScheduleTableViewCell.swift
//  Tracker
//
//  Created by Eduard Ptushko on 09.11.2026.
//

import SwiftUI
import UIKit

protocol ScheduleTableViewCellDelegate: AnyObject {
    func didToggleSwitch(for day: WeekDay, isOn: Bool)
}

final class ScheduleTableViewCell: UITableViewCell {

    private enum Layout {
        static let horizontalInset: CGFloat = 16
        static let fontSize: CGFloat = 17
        static let labelToSwitchSpacing: CGFloat = 12
    }

    static let reuseIdentifier = String(describing: ScheduleTableViewCell.self)

    weak var delegate: ScheduleTableViewCellDelegate?
    private var currentDay: WeekDay?

    // MARK: - UI Elements

    private lazy var dayOfWeekLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(
            ofSize: Layout.fontSize,
            weight: .regular
        )
        label.textColor = .trackerBlack
        return label
    }()

    private lazy var trackerSwitch: UISwitch = {
        let trackerSwitch = UISwitch()
        trackerSwitch.translatesAutoresizingMaskIntoConstraints = false
        trackerSwitch.onTintColor = .trackerBlue
        trackerSwitch.addAction(
            UIAction { [weak self] action in
                guard
                    let self,
                    let currentDay = self.currentDay,
                    let sender = action.sender as? UISwitch
                else { return }

                self.delegate?.didToggleSwitch(
                    for: currentDay,
                    isOn: sender.isOn
                )
            },
            for: .valueChanged
        )
        return trackerSwitch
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
        currentDay = nil
        separatorView.isHidden = false
        trackerSwitch.isOn = false
    }

    // MARK: - Private Methods

    private func setupView() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .trackerBackgroundDay
        contentView.addSubviews([dayOfWeekLabel, trackerSwitch, separatorView])
    }

    private func setupConstraints() {
        let hairlineHeight = 1 / UIScreen.main.scale

        NSLayoutConstraint.activate([
            dayOfWeekLabel.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            dayOfWeekLabel.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
            ),
            dayOfWeekLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: trackerSwitch.leadingAnchor,
                constant: -Layout.labelToSwitchSpacing
            ),

            trackerSwitch.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.horizontalInset
            ),
            trackerSwitch.centerYAnchor.constraint(
                equalTo: contentView.centerYAnchor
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
                equalToConstant: hairlineHeight
            ),
        ])
    }

    // MARK: - Public Methods

    func showSeparator(_ isVisible: Bool) {
        separatorView.isHidden = !isVisible
    }

    func configure(with day: WeekDay, isOn: Bool = false) {
        dayOfWeekLabel.text = day.getLongName
        trackerSwitch.isOn = isOn
        currentDay = day
    }

}

// MARK: - Preview

#Preview {
    ViewControllerPreview {
        let controller = UIViewController()
        let cell = ScheduleTableViewCell(
            style: .default,
            reuseIdentifier: ScheduleTableViewCell.reuseIdentifier
        )
        cell.configure(with: .friday)

        controller.view.addSubview(cell)
        cell.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            cell.centerYAnchor.constraint(
                equalTo: controller.view.centerYAnchor
            ),
            cell.leadingAnchor.constraint(
                equalTo: controller.view.leadingAnchor
            ),
            cell.trailingAnchor.constraint(
                equalTo: controller.view.trailingAnchor
            ),
            cell.heightAnchor.constraint(equalToConstant: 75),
        ])

        controller.view.backgroundColor = .systemGroupedBackground

        return controller
    }
}
