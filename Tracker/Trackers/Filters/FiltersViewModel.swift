//
//  FiltersViewModel.swift
//  Tracker
//
//  Created by Eduard Ptushko on 09.12.2026.
//

import Foundation

final class FiltersViewModel {

    var onFilterSelected: Binding<Filter>?
    private(set) var selectedFilter: Filter

    init(selectedFilter: Filter = .allTrackers) {
        self.selectedFilter = selectedFilter
    }

    var allFiltersCount: Int {
        Filter.allCases.count
    }

    func selectFilter(at index: Int) {
        guard Filter.allCases.indices.contains(index) else {
            return
        }
        let filter = Filter.allCases[index]
        selectedFilter = filter
        onFilterSelected?(filter)
    }

    func isFilterSelected(at index: Int) -> Bool {
        guard Filter.allCases.indices.contains(index) else {
            return false
        }
        let filter = Filter.allCases[index]
        guard filter.isActive else {
            return false
        }
        return selectedFilter == filter
    }

    func titleForCell(at index: Int) -> String {
        guard Filter.allCases.indices.contains(index) else {
            return ""
        }

        return Filter.allCases[index].title
    }

}
