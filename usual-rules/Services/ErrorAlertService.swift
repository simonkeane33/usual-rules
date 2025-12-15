//
//  ErrorAlertService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftUI

/// Centralized error handling service
struct ErrorAlertService {
    enum ErrorType {
        case saveFailure
        case missingSeededData
        case csvExportFailure
        case statsRecalculationFailure
        
        var title: String {
            switch self {
            case .saveFailure:
                return "Save Failed"
            case .missingSeededData:
                return "Missing Data"
            case .csvExportFailure:
                return "Export Failed"
            case .statsRecalculationFailure:
                return "Stats Update Failed"
            }
        }
        
        var message: String {
            switch self {
            case .saveFailure:
                return "Failed to save changes. Please try again."
            case .missingSeededData:
                return "Required game data is missing. Please restart the app."
            case .csvExportFailure:
                return "Failed to export CSV. Please try again."
            case .statsRecalculationFailure:
                return "Failed to update player statistics. The game data was saved, but stats may be outdated."
            }
        }
    }
    
    static func alert(for errorType: ErrorType) -> Alert {
        Alert(
            title: Text(errorType.title),
            message: Text(errorType.message),
            dismissButton: .default(Text("OK"))
        )
    }
}

