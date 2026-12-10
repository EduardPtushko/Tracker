//
//  FiltersStorage.swift
//  Tracker
//
//  Created by Eduard Ptushko on 09.12.2026.
//

import Foundation

protocol FilterStorageProtocol: AnyObject {
    var savedFilter: Filter { get set }
}

final class FiltersStorage: FilterStorageProtocol {

    private enum Keys {
        static let selectedFilter = "selected_trackers_filter"
    }

    private let storage: UserDefaults

    init(storage: UserDefaults = UserDefaults.standard) {
        self.storage = storage
    }

    var savedFilter: Filter {
        get {
            guard
                let rawValue = storage.object(forKey: Keys.selectedFilter)
                    as? Int,
                let filter = Filter(rawValue: rawValue)
            else { return .allTrackers }

            return filter
        }
        set {
            storage.set(newValue.rawValue, forKey: Keys.selectedFilter)
        }
    }

}


#if DEBUG
final class MockFilterStorage: FilterStorageProtocol {
    var savedFilter: Filter

    init(initialFilter: Filter = .allTrackers) {
        self.savedFilter = initialFilter
    }
}
#endif
