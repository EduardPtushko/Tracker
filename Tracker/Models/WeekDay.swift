//
//  WeekDay.swift
//  Tracker
//
//  Created by Eduard Ptushko on 05.11.2026.
//

import Foundation

enum WeekDay: Int, CaseIterable, Codable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7

    var getLongName: String {
        switch self {
        case .monday: L10n.Weekday.monday
        case .tuesday: L10n.Weekday.tuesday
        case .wednesday: L10n.Weekday.wednesday
        case .thursday: L10n.Weekday.thursday
        case .friday: L10n.Weekday.friday
        case .saturday: L10n.Weekday.saturday
        case .sunday: L10n.Weekday.sunday
        }
    }

    var shortName: String {
        switch self {
        case .monday: L10n.Weekday.Short.monday
        case .tuesday: L10n.Weekday.Short.tuesday
        case .wednesday: L10n.Weekday.Short.wednesday
        case .thursday: L10n.Weekday.Short.thursday
        case .friday: L10n.Weekday.Short.friday
        case .saturday: L10n.Weekday.Short.saturday
        case .sunday: L10n.Weekday.Short.sunday
        }
    }
}
