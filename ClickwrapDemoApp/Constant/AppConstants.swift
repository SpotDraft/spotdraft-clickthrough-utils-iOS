import Foundation

// MARK: - AppConstants

/// This file defines constants and utility functions that are used throughout the application.
/// It includes identifiers for different clickwrap configurations, default URLs, and a utility
/// for determining the base URL based on the selected cluster.

struct AppConstants {
    
    // MARK: - Clickwrap Configuration IDs
    
    /// The unique identifier for the single checkbox clickwrap configuration.
    static let singleCheckboxId = "5acad17c-e684-4cc7-915e-55102647e2a1"
    
    /// The unique identifier for the multiple checkbox clickwrap configuration.
    static let multiCheckboxId = "103c1461-6713-4daa-90f1-38f2eeded4c5"
    
    /// The unique identifier for the inline clickwrap configuration.
    static let inlineId = "6f0e0377-1cf1-417a-bad6-d5c07d2b47ef"
    
    // MARK: - Default URLs
    
    /// The default domain used for the application.
    static let defaultDomain = "https://demo.spotdraft.com/"
    
    /// The default base URL for the API.
    static let defaultBaseUrl = "https://api.spotdraft.com"
    
    // MARK: - Cluster Enum
    
    /// An enumeration of the available API clusters.
    /// This ensures type safety and prevents errors from using incorrect string literals.
    enum Cluster: String {
        case us = "US"
        case eu = "EU"
        case au = "AU"
        case ca = "CA"
        case `in` = "IN"
        
        /// The base URL for the selected cluster.
        var baseUrl: String {
            switch self {
            case .us: return "https://api.spotdraft.com"
            case .eu: return "https://api.eu.spotdraft.com"
            case .au: return "https://api.au.spotdraft.com"
            case .ca: return "https://api.ca.spotdraft.com"
            case .in: return "https://api.in.spotdraft.com"
            }
        }
    }
    
    // MARK: - URL Utility

    /// Returns the base URL for the specified cluster.
    /// - Parameter selectedCluster: The string representation of the selected cluster.
    /// - Returns: The base URL for the cluster, or the default URL if the cluster is not found.
    static func getBaseUrlForCluster(selectedCluster: String) -> String {
        return Cluster(rawValue: selectedCluster)?.baseUrl ?? defaultBaseUrl
    }
}
