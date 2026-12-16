//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 24.11.2026.
//

import UIKit

final class OnboardingViewController: UIPageViewController {

    private enum Layout {
        static let pageControlBottomSpacing: CGFloat = -24
        static let buttonsHorizontalInset: CGFloat = 20
        static let buttonBottomSpacing: CGFloat = 50
    }

    // MARK: - Callbacks

    var onFinish: (() -> Void)?

    // MARK: - Private Propertis

    private let onboardingPages = [
        OnboardingPage(
            image: .onboardingFirstPage,
            title: L10n.Onboarding.page1Title

        ),
        OnboardingPage(
            image: .onboardingSecondPage,
            title: L10n.Onboarding.page2Title
        ),
    ]

    private lazy var pages: [UIViewController] = {
        onboardingPages.map { OnboardingPageViewController(onboardingPage: $0) }
    }()

    // MARK: - UI Elements

    private lazy var pageButton = TrackerButton(
        title: L10n.Onboarding.buttonTitle
    )

    lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .trackerBlack
        pageControl.pageIndicatorTintColor = .trackerBlack.withAlphaComponent(
            0.3
        )
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        pageControl.isUserInteractionEnabled = false
        return pageControl
    }()

    // MARK: - Init

    init() {
        super.init(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal
        )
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
    }

    // MARK: - Private Methods

    private func setupView() {
        dataSource = self
        delegate = self

        if let first = pages.first {
            setViewControllers([first], direction: .forward, animated: false)
        }
        view.addSubviews([pageButton, pageControl])

        pageButton.addAction(
            UIAction { [weak self] _ in
                self?.onFinish?()
            },
            for: .touchUpInside
        )
    }

    private func setupConstraints() {

        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(
                equalTo: pageButton.topAnchor,
                constant: Layout.pageControlBottomSpacing
            ),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            pageButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: Layout.buttonsHorizontalInset
            ),
            pageButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -Layout.buttonsHorizontalInset
            ),
            pageButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.buttonBottomSpacing
            ),
        ])
    }
}

// MARK: - UIPageViewControllerDataSource

extension OnboardingViewController: UIPageViewControllerDataSource {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController)
        else {
            return nil
        }
        let previousIndex = viewControllerIndex - 1

        guard previousIndex >= 0 else { return nil }

        return pages[previousIndex]
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController)
        else {
            return nil
        }
        let nextIndex = viewControllerIndex + 1

        guard nextIndex < pages.count else { return nil }

        return pages[nextIndex]
    }
}

// MARK: - UIPageViewControllerDelegate

extension OnboardingViewController: UIPageViewControllerDelegate {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard
            completed,
            let currentVC = viewControllers?.first,
            let currentIndex = pages.firstIndex(of: currentVC)
        else {
            return
        }

        pageControl.currentPage = currentIndex
    }
}

#Preview("Onboarding") {
    OnboardingViewController()
}
