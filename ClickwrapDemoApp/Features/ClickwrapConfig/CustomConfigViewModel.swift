import Foundation
import Combine

// MARK: - CustomConfigViewModel

/// Manages the state and logic for custom clickwrap configurations. It handles adding,
/// editing, removing, and selecting configurations, as well as managing the presentation
/// of related dialogs and validation errors.
class CustomConfigViewModel: ObservableObject {
    // MARK: - Published Properties
    
    /// Controls the presentation of the add configuration dialog.
    @Published var showAddDialog = false
    
    /// Controls the presentation of the edit configuration dialog.
    @Published var showEditDialog = false
    
    /// The configuration being edited, or `nil` if adding a new one.
    @Published var configToEdit: SavedClickwrapConfig?
    
    /// The list of all custom clickwrap configurations.
    @Published var customConfigs: [SavedClickwrapConfig] = []
    
    /// An optional error message to be displayed to the user.
    @Published var errorState: String?
    
    /// The ID of the currently selected clickwrap configuration.
    @Published var selectedConfigId: String
    
    // MARK: - Closures
    
    /// A closure that is called when a configuration is selected.
    var onConfigSelected: ((SavedClickwrapConfig) -> Void)?
    
    // MARK: - Initialization
    
    /// Initializes the view model and loads the initial data.
    init() {
        // Set the initial selectedConfigId from UserDefaults, with a fallback.
        self.selectedConfigId = UserDefaults.standard.string(forKey: Strings.userDefaultsClickwrapId) ?? AppConstants.singleCheckboxId
        
        // Load the custom configurations from the config manager.
        refreshCustomConfigs()
    }
    
    // MARK: - Public Methods
    
    /// Updates the `selectedConfigId` from UserDefaults.
    func updateSelectedConfigId() {
        selectedConfigId = UserDefaults.standard.string(forKey: Strings.userDefaultsClickwrapId) ?? AppConstants.singleCheckboxId
    }
    
    /// Shows the add configuration dialog.
    func onAddClickwrapConfigClicked() {
        errorState = nil
        showAddDialog = true
    }
    
    /// Dismisses the add configuration dialog.
    func dismissAddConfigDialog() {
        showAddDialog = false
        errorState = nil
    }
    
    /// Shows the edit configuration dialog for a given configuration.
    /// - Parameter config: The configuration to be edited.
    func showEditConfigDialog(config: SavedClickwrapConfig) {
        errorState = nil
        configToEdit = config
        showEditDialog = true
    }
    
    /// Dismisses the edit configuration dialog.
    func dismissEditConfigDialog() {
        showEditDialog = false
        configToEdit = nil
        errorState = nil
    }
    
    /// Reloads the custom configurations from the `ConfigManager`.
    func refreshCustomConfigs() {
        customConfigs = ConfigManager.shared.getCustomConfigs()
    }
    
    /// Saves a new clickwrap configuration.
    func saveNewConfig(name: String, clickwrapId: String, domain: String, baseURL: String, cluster: String) {
        guard validate(name: name, clickwrapId: clickwrapId, domain: domain) else {
            return
        }
        
        let newConfig = SavedClickwrapConfig(
            name: name,
            clickwrapId: clickwrapId,
            domain: domain,
            baseURL: baseURL.sanitizedURL(),
            cluster: cluster
        )
        
        ConfigManager.shared.addCustomConfig(newConfig)
        refreshCustomConfigs()
        dismissAddConfigDialog()
        onConfigSelected?(newConfig)
    }
    
    /// Removes a custom clickwrap configuration.
    /// - Parameter config: The configuration to be removed.
    func onRemoveConfig(config: SavedClickwrapConfig) {
        let removedConfigId = config.clickwrapId
        
        ConfigManager.shared.removeCustomConfig(config)
        refreshCustomConfigs()
        
        if removedConfigId == selectedConfigId {
            let defaultConfig = SavedClickwrapConfig(
                name: Strings.singleCheckboxTitle,
                clickwrapId: AppConstants.singleCheckboxId,
                domain: AppConstants.defaultDomain,
                baseURL: AppConstants.defaultBaseUrl,
                cluster: Strings.usCluster
            )
            
            ConfigManager.shared.saveSelectedClickwrapConfig(
                clickwrapId: defaultConfig.clickwrapId,
                domain: defaultConfig.domain,
                baseURL: defaultConfig.baseURL
            )
            
            selectedConfigId = defaultConfig.clickwrapId
            onConfigSelected?(defaultConfig)
        }
    }
    
    /// Updates an existing clickwrap configuration.
    func onEditConfig(originalConfig: SavedClickwrapConfig, name: String, clickwrapId: String, domain: String, baseURL: String, cluster: String) {
        guard validate(name: name, clickwrapId: clickwrapId, domain: domain) else {
            return
        }
        
        var updatedConfig = originalConfig
        updatedConfig.name = name
        updatedConfig.clickwrapId = clickwrapId
        updatedConfig.domain = domain
        updatedConfig.baseURL = baseURL.sanitizedURL()
        updatedConfig.cluster = cluster
        
        ConfigManager.shared.updateCustomConfig(originalConfig: originalConfig, updatedConfig: updatedConfig)
        refreshCustomConfigs()
        dismissEditConfigDialog()
        onConfigSelected?(updatedConfig)
    }
    
    // MARK: - Private Helper Methods
    
    /// Validates the configuration fields and updates the `errorState` if validation fails.
    /// - Returns: `true` if the fields are valid, otherwise `false`.
    private func validate(name: String, clickwrapId: String, domain: String) -> Bool {
        if name.isBlank() {
            errorState = Strings.configNameEmptyError
            return false
        }
        if clickwrapId.isBlank() {
            errorState = Strings.clickwrapIdEmptyError
            return false
        }
        if domain.isBlank() {
            errorState = Strings.domainEmptyError
            return false
        }
        
        errorState = nil
        return true
    }
}

// MARK: - String Extension

private extension String {
    /// Removes a trailing slash from a URL string, if present.
    func sanitizedURL() -> String {
        return hasSuffix("/") ? String(dropLast()) : self
    }
}