import SwiftUI

// MARK: - String Extension for Validation

extension String {
    /// Checks if the string is empty or contains only whitespace and newline characters.
    /// - Returns: `true` if the string is blank, otherwise `false`.
    func isBlank() -> Bool {
        return self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - CustomConfigSheetView

/// A sheet view for managing custom and default clickwrap configurations. It allows users to
/// select, add, edit, and delete configurations.
struct CustomConfigSheetView: View {
    // MARK: - Properties
    
    @Binding var isPresented: Bool
    @ObservedObject var viewModel: CustomConfigViewModel
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Header for the sheet
                    SheetHeader(
                        title: Strings.customConfigurationTitle,
                        description: Strings.customConfigurationDescription,
                        onDismiss: { isPresented = false }
                    )
                    
                    // Display an error message if there is one
                    if let error = viewModel.errorState {
                        ErrorMessage(message: error)
                            .padding(.horizontal)
                    }
                    
                    // List of configurations
                    configList
                }
                
                // Floating action button to add a new configuration
                floatingActionButton()
            }
            .onAppear(perform: viewModel.updateSelectedConfigId)
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.showAddDialog) {
                AddEditConfigView(
                    isPresented: $viewModel.showAddDialog,
                    onDismiss: { viewModel.dismissAddConfigDialog() },
                    onSave: { name, clickwrapId, domain, baseURL, cluster in
                        viewModel.saveNewConfig(
                            name: name, clickwrapId: clickwrapId,
                            domain: domain, baseURL: baseURL, cluster: cluster
                        )
                    },
                    configToEdit: nil
                )
            }
            .sheet(isPresented: $viewModel.showEditDialog) {
                AddEditConfigView(
                    isPresented: $viewModel.showEditDialog,
                    onDismiss: { viewModel.dismissEditConfigDialog() },
                    onSave: { name, clickwrapId, domain, baseURL, cluster in
                        if let original = viewModel.configToEdit {
                            viewModel.onEditConfig(
                                originalConfig: original,
                                name: name, clickwrapId: clickwrapId,
                                domain: domain, baseURL: baseURL, cluster: cluster
                            )
                        }
                    },
                    configToEdit: viewModel.configToEdit
                )
            }
        }
    }
    
    // MARK: - Private Views
    
    /// The list of default and custom configurations.
    private var configList: some View {
        List {
            defaultConfigsSection
            customConfigsSection
        }
        .listStyle(.plain)
        .onAppear(perform: viewModel.refreshCustomConfigs)
    }
    
    /// The section for default configurations.
    private var defaultConfigsSection: some View {
        Section(header:
            Text(Strings.defaultConfigurationsSection)
                .font(.title2)
                .bold()
        ) {
            DefaultConfigOptionsView(
                selectedConfigId: viewModel.selectedConfigId,
                onConfigSelected: { config in
                    viewModel.onConfigSelected?(config)
                    isPresented = false
                }
            )
        }
    }
    
    /// The section for custom configurations.
    private var customConfigsSection: some View {
        Section(header:
            Text(Strings.customConfigurationsSection)
                .font(.title2)
                .bold()
        ) {
            if viewModel.customConfigs.isEmpty {
                EmptyConfigPlaceholder()
            } else {
                ForEach(viewModel.customConfigs, id: \.id) { config in
                    customConfigRow(config)
                }
            }
        }
    }
    
    /// A row for a custom configuration, with swipe actions for editing and deleting.
    private func customConfigRow(_ config: SavedClickwrapConfig) -> some View {
        CustomConfigItemCard(
            title: config.name,
            subtitle: "Clickwrap ID: \(config.clickwrapId)",
            isSelected: viewModel.selectedConfigId == config.clickwrapId,
            onClick: { handleConfigSelection(config) }
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                viewModel.onRemoveConfig(config: config)
            } label: {
                Label(Strings.deleteButton, systemImage: Strings.trash)
            }
            
            Button {
                viewModel.showEditConfigDialog(config: config)
            } label: {
                Label(Strings.editButton, systemImage: Strings.pencil)
            }
            .tint(.blue)
        }
    }
    
    /// The floating action button for adding a new configuration.
    private func floatingActionButton() -> some View {
        Button(action: { viewModel.onAddClickwrapConfigClicked() }) {
            Image(systemName: "plus")
                .font(.title.weight(.semibold))
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .clipShape(Circle())
                .shadow(radius: 4, x: 0, y: 4)
        }
        .padding()
    }
    
    // MARK: - Helper Methods
    
    /// Handles the selection of a configuration.
    private func handleConfigSelection(_ config: SavedClickwrapConfig) {
        viewModel.onConfigSelected?(config)
        isPresented = false
    }
}

// MARK: - DefaultConfigOptionsView

/// A view that displays the default configuration options.
private struct DefaultConfigOptionsView: View {
    // MARK: - Properties
    
    var selectedConfigId: String
    var onConfigSelected: (SavedClickwrapConfig) -> Void
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            configCard(
                title: Strings.singleCheckboxTitle,
                subtitle: Strings.singleCheckboxSubtitle,
                id: AppConstants.singleCheckboxId
            )
            
            configCard(
                title: Strings.multipleCheckboxTitle,
                subtitle: Strings.multipleCheckboxSubtitle,
                id: AppConstants.multiCheckboxId
            )
            
            configCard(
                title: Strings.inlineLayoutTitle,
                subtitle: Strings.inlineLayoutSubtitle,
                id: AppConstants.inlineId
            )
        }
    }
    
    // MARK: - Private Views
    
    /// A card for a default configuration option.
    private func configCard(title: String, subtitle: String, id: String) -> some View {
        CustomConfigItemCard(
            title: title,
            subtitle: subtitle,
            isSelected: selectedConfigId == id,
            onClick: {
                let config = SavedClickwrapConfig(
                    name: title,
                    clickwrapId: id,
                    domain: AppConstants.defaultDomain,
                    baseURL: AppConstants.defaultBaseUrl,
                    cluster: Strings.usCluster
                )
                onConfigSelected(config)
            }
        )
    }
}

// MARK: - AddEditConfigView

/// A view for adding or editing a clickwrap configuration. It includes fields for the
/// configuration name, clickwrap ID, domain, and cluster.
private struct AddEditConfigView: View {
    // MARK: - Properties
    
    @Binding var isPresented: Bool
    var onDismiss: () -> Void
    var onSave: (String, String, String, String, String) -> Void
    var configToEdit: SavedClickwrapConfig?
    
    @State private var name: String
    @State private var clickwrapId: String
    @State private var domain: String
    @State private var cluster: String
    
    @State private var nameError: String?
    @State private var clickwrapIdError: String?
    @State private var domainError: String?
    
    private let clusters = [
        Strings.inCluster,
        Strings.inDevCluster,
        Strings.usCluster,
        Strings.euCluster,
        Strings.meCluster
    ]
    
    // MARK: - Initialization
    
    init(
        isPresented: Binding<Bool>,
        onDismiss: @escaping () -> Void,
        onSave: @escaping (String, String, String, String, String) -> Void,
        configToEdit: SavedClickwrapConfig?
    ) {
        _isPresented = isPresented
        self.onDismiss = onDismiss
        self.onSave = onSave
        self.configToEdit = configToEdit
        
        _name = State(initialValue: configToEdit?.name ?? "")
        _clickwrapId = State(initialValue: configToEdit?.clickwrapId ?? "")
        _domain = State(initialValue: configToEdit?.domain ?? "")
        _cluster = State(initialValue: configToEdit?.cluster ?? Strings.usCluster)
    }
    
    // MARK: - Computed Properties
    
    private var currentBaseURL: String {
        AppConstants.getBaseUrlForCluster(selectedCluster: cluster)
    }
    
    private var isEditing: Bool {
        configToEdit != nil
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 8) {
            // View title
            Text(isEditing ? Strings.editClickwrapConfigurationTitle : Strings.addClickwrapConfigurationTitle)
                .font(.headline)
                .padding(.vertical, 10)
            
            // Form fields
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    // Name field
                    EditTextField(placeholder: Strings.configurationNamePlaceholder, text: $name)
                        .onChange(of: name) { nameError = nil }
                    if let error = nameError { ErrorMessage(message: error) }
                    
                    // Clickwrap ID field
                    EditTextField(placeholder: Strings.clickwrapIdPlaceholder, text: $clickwrapId)
                        .onChange(of: clickwrapId) { clickwrapIdError = nil }
                    if let error = clickwrapIdError { ErrorMessage(message: error) }
                    
                    // Domain field
                    EditTextField(placeholder: Strings.domainPlaceholder, text: $domain)
                        .onChange(of: domain) { oldValue, newValue in
                            domain = newValue.lowercased()
                            domainError = nil
                        }

                    if let error = domainError { ErrorMessage(message: error) }
                    
                    // Cluster dropdown
                    ClusterDropdown(clusters: clusters, selectedCluster: $cluster)
                }
                .padding(.horizontal)
            }
            
            // Action buttons
            HStack {
                Button(Strings.cancelButton, action: onDismiss)
                    .buttonStyle(SecondaryButtonStyle())
                
                Button(Strings.saveButton) { validateAndSave() }
                    .buttonStyle(PrimaryButtonStyle())
            }
            .padding()
        }
        .cornerRadius(12)
        .padding()
    }
    
    // MARK: - Helper Methods
    
    /// Validates the form fields and calls the onSave closure if the data is valid.
    private func validateAndSave() {
        nameError = name.isBlank() ? Strings.configNameEmptyError : nil
        clickwrapIdError = clickwrapId.isBlank() ? Strings.clickwrapIdEmptyError : nil
        domainError = domain.isBlank() ? Strings.domainEmptyError : nil
        
        let isValid = nameError == nil && clickwrapIdError == nil && domainError == nil
        
        if isValid {
            onSave(name, clickwrapId, domain, currentBaseURL, cluster)
        }
    }
}
