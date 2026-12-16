//
//  StatisticsViewCell.swift
//  Tracker
//
//  Created by Eduard Ptushko on 08.12.2026.
//

import SwiftUI
import UIKit

final class StatisticsTableViewCell: UITableViewCell {

    private enum Layout {
        static let horizontalInset: CGFloat = 12
        static let topInset: CGFloat = 12
        static let bottomInset: CGFloat = 12
        static let cardHorizontalMargin: CGFloat = 0
        static let cardBottomSpacing: CGFloat = 12
        static let cardHeight: CGFloat = 90
        static let cornerRadius: CGFloat = 16
        static let borderWidth: CGFloat = 1
        static let countFontSize: CGFloat = 34
        static let titleFontSize: CGFloat = 12
    }

    static let identifier = String(describing: StatisticsTableViewCell.self)

    // MARK: - Gradient Border Layers

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.startPoint = CGPoint(x: 0.0, y: 0.5)
        layer.endPoint = CGPoint(x: 1.0, y: 0.5)
        return layer
    }()

    private let borderShapeLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.lineWidth = Layout.borderWidth
        layer.fillColor = UIColor.clear.cgColor
        layer.strokeColor = UIColor.black.cgColor
        return layer
    }()

    // MARK: - UI Elements

    private let cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .trackerWhite
        view.layer.cornerRadius = Layout.cornerRadius
        view.layer.masksToBounds = true
        return view
    }()

    private lazy var countLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(
            ofSize: Layout.countFontSize,
            weight: .bold
        )
        label.textColor = .trackerBlack
        label.numberOfLines = 0
        return label
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(
            ofSize: Layout.titleFontSize,
            weight: .medium
        )
        label.textColor = .trackerBlack
        label.numberOfLines = 0
        return label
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

    // MARK: - Lifecycles

    override func layoutSubviews() {
        super.layoutSubviews()
        cardView.layoutIfNeeded()
        updateGradientBorder()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        countLabel.text = nil
    }

    // MARK: - Private Methods

    private func setupView() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        gradientLayer.mask = borderShapeLayer
        cardView.layer.addSublayer(gradientLayer)

        contentView.addSubview(cardView)
        cardView.addSubviews([countLabel, titleLabel])

        updateGradientColors()

        registerForTraitChanges([UITraitUserInterfaceStyle.self]) {
            (self: Self, _) in
            self.updateGradientColors()
        }
    }

    private func updateGradientColors() {
        gradientLayer.colors = [
            UIColor.gradientRed.cgColor,
            UIColor.gradientGreen.cgColor,
            UIColor.gradientBlue.cgColor,
        ]
    }

    private func updateGradientBorder() {
        gradientLayer.frame = cardView.bounds
        let insetBounds = cardView.bounds.insetBy(
            dx: Layout.borderWidth / 2,
            dy: Layout.borderWidth / 2
        )

        borderShapeLayer.path =
            UIBezierPath(
                roundedRect: insetBounds,
                cornerRadius: Layout.cornerRadius
            ).cgPath
    }

    private func setupConstraints() {
        let heightConstraint = cardView.heightAnchor.constraint(
            equalToConstant: Layout.cardHeight
        )
        heightConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.cardHorizontalMargin
            ),
            cardView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.cardHorizontalMargin
            ),
            cardView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -Layout.cardBottomSpacing
            ),
            heightConstraint,

            countLabel.topAnchor.constraint(
                equalTo: cardView.topAnchor,
                constant: Layout.topInset
            ),
            countLabel.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            countLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor,
                constant: -Layout.horizontalInset
            ),

            titleLabel.leadingAnchor.constraint(
                equalTo: cardView.leadingAnchor,
                constant: Layout.horizontalInset
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: cardView.trailingAnchor,
                constant: -Layout.horizontalInset
            ),
            titleLabel.bottomAnchor.constraint(
                equalTo: cardView.bottomAnchor,
                constant: -Layout.bottomInset
            ),
        ])
    }

    // MARK: - Public Methods

    func configure(with countText: String, titleText: String) {
        countLabel.text = countText
        titleLabel.text = titleText
    }
}

// MARK: - Previews

#Preview {
    final class PreviewContainerViewController: UIViewController,
        UITableViewDataSource
    {
        private let viewModel = StatisticsViewModel(dataStore: TrackerDataStore.preview)

        private lazy var tableView: UITableView = {
            let table = UITableView(frame: .zero, style: .plain)
            table.translatesAutoresizingMaskIntoConstraints = false
            table.register(
                StatisticsTableViewCell.self,
                forCellReuseIdentifier: StatisticsTableViewCell.identifier
            )
            table.dataSource = self
            table.separatorStyle = .none
            table.backgroundColor = .trackerWhite
            return table
        }()

        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .trackerWhite
            view.addSubview(tableView)

            NSLayoutConstraint.activate([
                tableView.topAnchor.constraint(
                    equalTo: view.safeAreaLayoutGuide.topAnchor,
                    constant: 24
                ),
                tableView.leadingAnchor.constraint(
                    equalTo: view.leadingAnchor,
                    constant: 16
                ),
                tableView.trailingAnchor.constraint(
                    equalTo: view.trailingAnchor,
                    constant: -16
                ),
                tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])
        }

        func tableView(
            _ tableView: UITableView,
            numberOfRowsInSection section: Int
        ) -> Int {
            viewModel.indicatorsCount
        }

        func tableView(
            _ tableView: UITableView,
            cellForRowAt indexPath: IndexPath
        ) -> UITableViewCell {
            guard
                let cell = tableView.dequeueReusableCell(
                    withIdentifier: StatisticsTableViewCell.identifier,
                    for: indexPath
                ) as? StatisticsTableViewCell
            else {
                return UITableViewCell()
            }

            let item = viewModel.makeForCell(index: indexPath.row)
            cell.configure(with: item.0, titleText: item.1)
            return cell
        }
    }

    return PreviewContainerViewController()
}

#Preview("Single Cell") {
    ViewPreview {
        let cell = StatisticsTableViewCell()
        cell.configure(with: "6", titleText: "Лучший период")
        return cell
    }
    .frame(height: 102)
    .padding(.horizontal, 16)
}
