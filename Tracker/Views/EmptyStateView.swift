//
//  EmptyStateView.swift
//  Tracker
//
//  Created by Eduard Ptushko on 30.10.2026.
//

import UIKit

final class EmptyStateView: UIView {

    // MARK: - UI Elements

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = Constants.stackSpacing
        stackView.alignment = .center
        return stackView
    }()

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFontMetrics(forTextStyle: .caption1).scaledFont(
            for: .systemFont(ofSize: Constants.fontSize, weight: .medium)
        )
        label.adjustsFontForContentSizeCategory = true
        label.textAlignment = .center
        label.textColor = .trackerBlack
        label.numberOfLines = 0
        return label
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Public Methods

    func configure(image: UIImage, text: String) {
        imageView.image = image
        descriptionLabel.text = text
    }

    // MARK: - Private Methods

    private func setupView() {
        addSubview(stackView)
        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.leadingAnchor.constraint(
                greaterThanOrEqualTo: leadingAnchor,
                constant: Constants.horizontalPadding
            ),
            stackView.trailingAnchor.constraint(
                lessThanOrEqualTo: trailingAnchor,
                constant: -Constants.horizontalPadding
            ),

            imageView.widthAnchor.constraint(
                equalToConstant: Constants.imageSize
            ),
            imageView.heightAnchor.constraint(
                equalToConstant: Constants.imageSize
            ),

            descriptionLabel.widthAnchor.constraint(
                lessThanOrEqualToConstant: Constants.maxTextWidth
            ),
        ])
    }
}

// MARK: - Constants

extension EmptyStateView {
    fileprivate enum Constants {
        static let stackSpacing: CGFloat = 8
        static let imageSize: CGFloat = 80
        static let maxTextWidth: CGFloat = 200
        static let horizontalPadding: CGFloat = 16
        static let fontSize: CGFloat = 12
    }
}

// MARK: - Previews

#Preview("One line") {
    let emptyStateView = EmptyStateView()
    emptyStateView.configure(
        image: UIImage(resource: .emptyListPlaceholder),
        text: "Что будем отслеживать?"
    )

    return emptyStateView
}

#Preview("Two lines") {
    let emptyStateView = EmptyStateView()
    emptyStateView.configure(
        image: UIImage(resource: .emptyListPlaceholder),
        text: "Привычки и события можно объединить по смыслу"
    )

    return emptyStateView
}
