//
//  TrackerButton.swift
//  Tracker
//
//  Created by Eduard Ptushko on 05.11.2026.
//

import SwiftUI
import UIKit

final class TrackerButton: UIButton {

    private enum Layout {
        static let height: CGFloat = 60
        static let cornerRadius: CGFloat = 16
        static let fontSize: CGFloat = 16
        static let highlightedAlpha: CGFloat = 0.7
        static let animationDuration: TimeInterval = 0.1
    }

    // MARK: - Init

    init(title: String) {
        super.init(frame: .zero)
        setupView(title: title)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Overrides

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: Layout.height)
    }

    override var isEnabled: Bool {
        didSet {
            updateBackgroundColor()
        }
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: Layout.animationDuration) {
                self.alpha = self.isHighlighted ? Layout.highlightedAlpha : 1.0
            }
        }
    }

    // MARK: - Private Methods

    private func setupView(title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        setTitle(title, for: .normal)
        layer.cornerRadius = Layout.cornerRadius

        titleLabel?.font = .systemFont(ofSize: Layout.fontSize, weight: .medium)
        setTitleColor(.trackerWhite, for: .normal)
        setTitleColor(.trackerWhite, for: .disabled)

        updateBackgroundColor()
    }

    func updateBackgroundColor() {
        backgroundColor = isEnabled ? .trackerBlack : .trackerGray
    }

}

// MARK: - Preview

#Preview("Tracker Button States") {
    let containerStack = UIStackView()
    containerStack.axis = .vertical
    containerStack.spacing = 16
    containerStack.translatesAutoresizingMaskIntoConstraints = false

    let activeButton = TrackerButton(title: "Добавить категорию")

    let disabledButton = TrackerButton(title: "Готово")
    disabledButton.isEnabled = false

    containerStack.addArrangedSubview(activeButton)
    containerStack.addArrangedSubview(disabledButton)

    let viewController = UIViewController()
    viewController.view.backgroundColor = .systemBackground
    viewController.view.addSubview(containerStack)

    NSLayoutConstraint.activate([
        containerStack.centerXAnchor.constraint(
            equalTo: viewController.view.centerXAnchor
        ),
        containerStack.centerYAnchor.constraint(
            equalTo: viewController.view.centerYAnchor
        ),
        containerStack.leadingAnchor.constraint(
            equalTo: viewController.view.leadingAnchor,
            constant: 20
        ),
        containerStack.trailingAnchor.constraint(
            equalTo: viewController.view.trailingAnchor,
            constant: -20
        ),
    ])

    return viewController
}
