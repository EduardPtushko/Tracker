//
//  TabBarController.swift
//  Tracker
//
//  Created by Eduard Ptushko on 23.10.2026.
//

import UIKit

final class TabBarController: UITabBarController {

    private let dataStore: any TrackerDataStoreProtocol

    init(dataStore: any TrackerDataStoreProtocol = TrackerDataStore()) {
        self.dataStore = dataStore
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBarAppearance()
        setUpTabs()
    }

    private func setupTabBarAppearance() {
        tabBar.tintColor = .trackerBlue
        tabBar.unselectedItemTintColor = .gray

        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = .systemBackground

        tabBar.standardAppearance = appearance
    }

    private func setUpTabs() {
        let trackersViewController = TrackersViewController(
            viewModel: TrackersViewModel(dataStore: dataStore)
        )
        let navTrackers = UINavigationController(
            rootViewController: trackersViewController
        )
        navTrackers.tabBarItem = UITabBarItem(
            title: L10n.Trackers.title,
            image: UIImage(resource: .tabTrackers),
            selectedImage: nil
        )

        let statisticsViewController = StatisticsViewController(
            viewModel: StatisticsViewModel(dataStore: dataStore)
        )
        let navStatistics = UINavigationController(
            rootViewController: statisticsViewController
        )
        navStatistics.tabBarItem = UITabBarItem(
            title: L10n.Statistics.title,
            image: UIImage(resource: .tabStatistics),
            selectedImage: nil
        )

        self.viewControllers = [
            navTrackers,
            navStatistics,
        ]
    }
}

#Preview {
    TabBarController()
}
