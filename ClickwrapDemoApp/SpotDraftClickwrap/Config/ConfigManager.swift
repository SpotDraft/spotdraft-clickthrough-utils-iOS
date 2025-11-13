import Foundation

/// `ConfigManager` is a singleton class responsible for managing and persisting
/// `SavedClickwrapConfig` objects. It provides methods to add, retrieve, update,
/// and remove custom Clickwrap configurations, as well as to save the currently
/// selected Clickwrap configuration details.
///
/// Configurations are stored using `UserDefaults`, encoded as JSON data.
class ConfigManager {
    /// The shared singleton instance of `ConfigManager`.
    static let shared = ConfigManager()
    
    /// The key used to store and retrieve the array of custom Clickwrap configurations in `UserDefaults`.
    private let customConfigsKey = "customConfigs"

    /// Private initializer to ensure that `ConfigManager` can only be instantiated as a singleton.
    private init() {}

    /// Retrieves all custom Clickwrap configurations saved in `UserDefaults`.
    ///
    /// - Returns: An array of `SavedClickwrapConfig` objects. Returns an empty array if no
    ///   configurations are found or if decoding fails.
    func getCustomConfigs() -> [SavedClickwrapConfig] {
        guard let data = UserDefaults.standard.data(forKey: customConfigsKey) else { return [] }
        let configs = try? JSONDecoder().decode([SavedClickwrapConfig].self, from: data)
        return configs ?? []
    }

    /// Adds a new custom Clickwrap configuration to the stored list.
    ///
    /// - Parameter config: The `SavedClickwrapConfig` object to be added.
    func addCustomConfig(_ config: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        configs.append(config)
        saveCustomConfigs(configs)
    }

    /// Removes a specific custom Clickwrap configuration from the stored list.
    /// The configuration is identified by its `id`.
    ///
    /// - Parameter config: The `SavedClickwrapConfig` object to be removed.
    func removeCustomConfig(_ config: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        if let index = configs.firstIndex(where: { $0.id == config.id }) {
            configs.remove(at: index)
            saveCustomConfigs(configs)
        }
    }

    /// Updates an existing custom Clickwrap configuration.
    /// The `originalConfig` is used to find the configuration to be updated,
    /// and `updatedConfig` provides the new values.
    ///
    /// - Parameters:
    ///   - originalConfig: The `SavedClickwrapConfig` object representing the original configuration.
    ///   - updatedConfig: The `SavedClickwrapConfig` object with the new values.
    func updateCustomConfig(originalConfig: SavedClickwrapConfig, updatedConfig: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        if let index = configs.firstIndex(where: { $0.id == originalConfig.id }) {
            configs[index] = updatedConfig
            saveCustomConfigs(configs)
        }
    }

    /// Saves the details of the currently selected Clickwrap configuration.
    /// These details are stored directly in `UserDefaults` under specific keys.
    ///
    /// - Parameters:
    ///   - clickwrapId: The ID of the selected Clickwrap.
    ///   - domain: The domain associated with the selected Clickwrap (optional).
    ///   - baseURL: The base URL for the selected Clickwrap.
    func saveSelectedClickwrapConfig(clickwrapId: String, domain: String?, baseURL: String) {
        UserDefaults.standard.set(clickwrapId, forKey: "clickwrapId")
        UserDefaults.standard.set(domain, forKey: "domain")
        UserDefaults.standard.set(baseURL, forKey: "baseURL")
    }

    /// A private helper method to encode and save an array of `SavedClickwrapConfig` objects to `UserDefaults`.
    ///
    /// - Parameter configs: The array of `SavedClickwrapConfig` objects to be saved.
    private func saveCustomConfigs(_ configs: [SavedClickwrapConfig]) {
        if let data = try? JSONEncoder().encode(configs) {
            UserDefaults.standard.set(data, forKey: customConfigsKey)
        }
    }
}