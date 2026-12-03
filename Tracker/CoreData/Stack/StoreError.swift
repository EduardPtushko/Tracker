//
//  StoreError.swift
//  Tracker
//
//  Created by Eduard Ptushko on 17.11.2026.
//

import Foundation

enum StoreError: Error {
    case entityNotFound
    case invalidData
    case duplicateRecord
    case duplicateCategory
    case duplicateTracker

    var errorDescription: String? {
        switch self {
        case .entityNotFound:
            return "Запись не найдена"
        case .invalidData:
            return "Некорректные данные"
        case .duplicateRecord:
            return "Такая запись уже существует"
        case .duplicateCategory:
            return "Категория с таким названием уже существует"
        case .duplicateTracker:
            return "Трекер с таким названием уже существует"
        }
    }
}
