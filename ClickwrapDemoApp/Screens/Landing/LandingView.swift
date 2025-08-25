import SwiftUI

/**
 The initial screen of the demo application, presenting the user with different clickwrap use cases.
 
 This view serves as the entry point and navigation hub. Its primary role is to demonstrate how
 different `clickwrapId`s can be passed to the registration flow. The view itself is stateless
 and focuses solely on presentation and navigation, adhering to SwiftUI best practices.
 */
struct LandingView: View {
        
    /// A private namespace for the demo `clickwrapId`s. In a real app, these would come from a config file or server.
    private enum ClickwrapDemoID {
        /// The unique identifier for a clickwrap configured for a single checkbox summary.
        static let singleCheckbox = "5acad17c-e684-4cc7-915e-55102647e2a1"
        /// The unique identifier for a clickwrap configured with multiple, distinct policies.
        static let multipleCheckboxes = "103c1461-6713-4daa-90f1-38f2eeded4c5"
        /// The unique identifier for a clickwrap designed to be embedded within text (inline).
        static let inline = "6f0e0377-1cf1-417a-bad6-d5c07d2b47ef"
    }
        
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                headerSection
                optionsSection
                Spacer()
            }
            .padding()
            // LOCALIZED: The main title for the landing screen's navigation bar.
            .navigationBarTitleDisplayMode(.inline)
        }
    }
        
    /// A computed property that defines the header of the view, containing the application logo and descriptive text.
    private var headerSection: some View {
        VStack(spacing: 10) {
            // Assumes "logo-blue" is a valid image name in the Asset Catalog.
            Image("logo-blue")
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 120)
            
            // LOCALIZED: The main title of the application displayed on the landing screen.
            Text("SpotDraft Clickwrap")
                .font(.largeTitle.bold())
                .foregroundColor(.primary)
            
            // LOCALIZED: A subtitle that instructs the user on how to interact with the demo.
            Text("Tap a use case to load its unique configuration from the server.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 24)
        }
        .padding(.top, 20)
    }
    
    /// A computed property that defines the section containing tappable navigation links for each demo use case.
    private var optionsSection: some View {
        VStack(spacing: 16) {
            
            // A navigation link that directs the user to the registration flow
            // configured with the 'single checkbox' clickwrap ID.
            NavigationLink {
                RegisterView(clickwrapId: ClickwrapDemoID.singleCheckbox)
            } label: {
                // LOCALIZED: Title and subtitle for the single checkbox demo option.
                optionCard(title: "Single Checkbox", subtitle: "For a summarized agreement.")
            }
            
            // A navigation link for the 'multiple checkboxes' use case.
            NavigationLink {
                RegisterView(clickwrapId: ClickwrapDemoID.multipleCheckboxes)
            } label: {
                // LOCALIZED: Title and subtitle for the multiple checkboxes demo option.
                optionCard(title: "Multiple Checkboxes", subtitle: "For multiple policies or consents.")
            }
            
            // A navigation link for the 'inline' use case.
            NavigationLink {
                RegisterView(clickwrapId: ClickwrapDemoID.inline)
            } label: {
                // LOCALIZED: Title and subtitle for the inline layout demo option.
                optionCard(title: "Inline Layout", subtitle: "For agreements embedded in text.")
            }
        }
        .padding(.horizontal)
    }
    
    /**
     A reusable view builder that creates a styled card for navigation links.
     
     This component ensures a consistent appearance for all options presented to the user,
     promoting a clean and uniform UI.
     
     - Parameters:
       - title: The main title for the card.
       - subtitle: The descriptive subtitle for the card.
     - Returns: A configured `View` representing the interactive card.
     */
    @ViewBuilder
    private func optionCard(title: String, subtitle: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.8))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(14)
    }
}
