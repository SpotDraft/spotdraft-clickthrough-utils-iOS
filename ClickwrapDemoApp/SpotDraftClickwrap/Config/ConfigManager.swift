import Foundation

class ConfigManager {
    static let shared = ConfigManager()
    private let customConfigsKey = "customConfigs"

    private init() {}

    func getCustomConfigs() -> [SavedClickwrapConfig] {
        guard let data = UserDefaults.standard.data(forKey: customConfigsKey) else { return [] }
        let configs = try? JSONDecoder().decode([SavedClickwrapConfig].self, from: data)
        return configs ?? []
    }

    func addCustomConfig(_ config: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        configs.append(config)
        saveCustomConfigs(configs)
    }

    func removeCustomConfig(_ config: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        if let index = configs.firstIndex(where: { $0.id == config.id }) {
            configs.remove(at: index)
            saveCustomConfigs(configs)
        }
    }

    func updateCustomConfig(originalConfig: SavedClickwrapConfig, updatedConfig: SavedClickwrapConfig) {
        var configs = getCustomConfigs()
        if let index = configs.firstIndex(where: { $0.id == originalConfig.id }) {
            configs[index] = updatedConfig
            saveCustomConfigs(configs)
        }
    }

    func saveSelectedClickwrapConfig(clickwrapId: String, domain: String?, baseURL: String) {
        UserDefaults.standard.set(clickwrapId, forKey: "clickwrapId")
        UserDefaults.standard.set(domain, forKey: "domain")
        UserDefaults.standard.set(baseURL, forKey: "baseURL")
    }

    private func saveCustomConfigs(_ configs: [SavedClickwrapConfig]) {
        if let data = try? JSONEncoder().encode(configs) {
            UserDefaults.standard.set(data, forKey: customConfigsKey)
        }
    }
}