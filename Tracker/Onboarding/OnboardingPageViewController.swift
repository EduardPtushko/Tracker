//
//  OnboardingPageViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 24.11.2026.
//

import UIKit

final class OnboardingPageViewController: UIViewController {

    private enum Layout {
        static let labelTopOffsetFromCenter: CGFloat = 60
        static let labelHorizontalInset: CGFloat = 16
        static let labelFontSize: CGFloat = 32
    }
    
    // MARK: - Private Properties

    private let onboardingPage: OnboardingPage

    // MARK: - UI Elements

    private lazy var backgroundImage: UIImageView = {
        let imageView = UIImageView(
            image: UIImage(resource: onboardingPage.image)
        )
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    private lazy var pageLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = onboardingPage.title
        label.font = UIFont.systemFont(ofSize: Layout.labelFontSize, weight: .bold)
        label.textColor = UIColor(resource: .trackerBlack)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    
 

    // MARK: - Init

    init(onboardingPage: OnboardingPage) {
        self.onboardingPage = onboardingPage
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
    }

    // MARK: - Private Methods

    private func setupView() {
        view.addSubviews([backgroundImage, pageLabel])
    }

    private func setupConstraints() {
        backgroundImage.edgesToSuperview()

        NSLayoutConstraint.activate([
            pageLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.labelHorizontalInset
            ),
            pageLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.labelHorizontalInset
            ),
            pageLabel.centerYAnchor.constraint(
                equalTo: view.centerYAnchor,
                constant: Layout.labelTopOffsetFromCenter
            ),
        ])
    }
}

#Preview {
    OnboardingPageViewController(
        onboardingPage: OnboardingPage(
            image: .onboardingFirstPage,
            title: "Отслеживайте только то, что хотите"
        )
    )
}
