<p align="start">
  <img src="https://api.spotdraft.com/static/images/logo-blue.svg" width="300" alt="SpotDraft Logo">
</p>
<h1 align="start">SpotDraft Clickwrap iOS Utility</h1>

<p align="start">
  A complete, headless Swift library for integrating SpotDraft's legally-binding Clickwrap agreements into any iOS application with ease.
</p>

<p align="start">
  <a href="https://swift.org/package-manager/"><img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen.svg" alt="SwiftPM Compatible"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Swift-5.7%2B-orange.svg" alt="Swift 5.7+"></a>
  <a href="https://developer.apple.com/ios"><img src="https://img.shields.io/badge/platform-iOS%2015%2B-blue.svg" alt="Platform iOS 15+"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License: MIT"></a>
  <a href="https://semver.org"><img src="https://img.shields.io/badge/Version-1.0.0-success.svg" alt="Version 1.0.0"></a>
</p>

The SpotDraft Clickwrap iOS Utility drastically simplifies the integration of legally-compliant user consent flows. It acts as a robust, secure, and reusable bridge to the SpotDraft backend, handling all API communication, data mapping, and state management so you can focus on building your app's core features.

---

### See It in Action

<table>
  <tr>
    <!-- Left side: Demo GIF with video link -->
    <td width="280" align="center" valign="middle">
      <a href="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/video_sample_app_working_flow.mp4">
        <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/video_sample_app_working_flow.gif?raw=true" 
             alt="SpotDraft Clickwrap iOS Utility Demo" 
             width="260" />
      </a>
      <br/>
    </td>
    <!-- Right side: Demo explanation -->
    <td valign="top">
      <h3>Anatomy of the Demo</h3>
      <p>
        This demo showcases how the utility handles the <strong>entire consent lifecycle</strong> from start to finish.
      </p>
      <ol>
        <li><strong>Configuration & Loading:</strong><br/>
        The user selects a display type. The app calls <code>loadClickwrap()</code>, and the utility fetches the precise configuration and legal text from the SpotDraft API.
        </li>
        <br/>
        <li><strong>Headless UI Rendering:</strong><br/>
        Based on the <code>displayType</code> provided by the utility, the host app renders the correct native UI. This demonstrates that you have full control over the look and feel.
        </li>
        <br/>
        <li><strong>Real-time State Management:</strong><br/>
        As the user interacts with checkboxes, the utility's logic tracks consent status and uses the <code>onAllRequiredAcceptedChange</code> listener to tell the app when to enable the "Continue" button.
        </li>
        <br/>
        <li><strong>Seamless Submission:</strong><br/>
        On submission, the app calls <code>submitAcceptance()</code>. The utility validates consent, sends the data to the API, and reports success via the <code>onSubmitSuccessful</code> listener, triggering navigation.
        </li>
      </ol>
    </td>
  </tr>
</table>


---

### What You Can Build

This utility is **headless**, giving you full control over the UI. The API provides a `displayType` to help you render the exact experience required by your legal team, configured directly from the SpotDraft dashboard.

<table>
  <tr>
    <td align="center" valign="top">
      <h4>Multiple Checkboxes</h4>
      <p>For accepting the distinct policies like Terms of Service and a Privacy Policy agreements.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_single_view.png?raw=true" alt="Multiple Checkboxes UI Preview" width="280" />
    </td>
    <td align="center" valign="top">
      <h4>Single Checkbox</h4>
      <p>Perfect for summarizing agreements into a single acceptance statement to reduce friction.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_multi_view.png?raw=true" alt="Single Checkbox UI Preview" width="280" />
    </td>
    <td align="center" valign="top">
      <h4>Inline Layout</h4>
      <p>Used when acceptance is implied by an action, like "By clicking Sign Up, you agree...".</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_inline_view.png?raw=true" alt="Inline Layout UI Preview" width="280" />
    </td>
  </tr>
</table>

---

### Key Features

| Feature                      | Benefit                                                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Dynamic Content Delivery** | Fetches clickwrap configurations directly from your SpotDraft dashboard, so legal content is always up-to-date.     |
| **Modern Concurrency**       | Built with Swift Concurrency (`async/await`, `Actors`) for a thread-safe, responsive, and modern codebase.          |
| **UI Agnostic ("Headless")** | Provides all data and logic but **no UI components**, giving you 100% control over your app's look and feel.          |
| **Event-Driven Architecture**| Uses a clean `ClickwrapListener` protocol to deliver asynchronous events (success, error, state changes).           |
| **Typed Error Handling**     | A comprehensive `ClickwrapError` enum provides robust, predictable, and easy-to-debug error handling.               |
| **Zero Dependencies**        | Built with only native Apple frameworks, ensuring a lightweight footprint with no dependency conflicts.               |

---

## Getting Started

### System Requirements
*   **iOS Version:** 15.0+
*   **Xcode Version:** 14.0+
*   **Swift Version:** 5.7+

### Integration Guide

`SpotDraftClickUtils` is a local Swift utility containing reusable files for handling click events and other app logic. This guide explains how to manually add it to your Xcode project. You can find the utility here: [SpotDraftClickUtils](https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/tree/main/ClickwrapDemoApp/SportDraftClickUtils)

1. Open your project in Xcode.
2. Drag and drop the `SpotDraftClickUtils` folder into the **Project Navigator** in Xcode.
3. In the dialog that appears:
   * Select **"Copy items if needed"** to ensure a local copy is added to your project.
   * Choose **"Create folder references"** to maintain the folder structure.
   * Under **"Add to targets"**, make sure your app’s target is selected.
4. Click **Finish**.
At this point, the `SpotDraftClickUtils` folder should appear as a blue folder in your project.
---


### Configuration & Setup
Before use, the utility must be configured with a unique **Clickwrap ID**.

#### Obtaining Your Clickwrap ID
1.  **Log In** to the [SpotDraft website](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** in the side menu.
3.  Select or create a "Clickthrough Package."
4.  Inside, create and **Publish** at least one legal agreement.
5.  Go to the **Clickthrough Settings** tab.

> **Action:** Copy the **Clickthrough ID** (UUID string). On this same page, you can also configure the **Display View** (`Single Checkbox`, etc.), which the utility will respect.

## SpotDraft Clickwrap Utility Integration

### A Step-by-Step SwiftUI Guide

This guide walks you through integrating SpotDraft’s Clickwrap Utility into your SwiftUI app using a clean, testable `ViewModel`. Each function is isolated with well-commented logic and lifecycle documentation for easier onboarding, testing, and extension.

---

### Step 1: Configure and Load Clickwrap

This method must be called once before displaying any legal policies. It initializes the SpotDraft Utility and fetches the configured clickwrap from the server.

```swift
/// Initializes SpotDraft Utility and loads the clickwrap data.
/// Call this when your flow starts (e.g., `onAppear` in the UI).
func configureAndLoadClickwrap() async {
    isLoadingContent = true
    displayErrorMessage = nil

    do {
        // Define Utility configuration based on your environment and project setup.
        let config = ClickwrapConfig(
            clickwrapId: "YOUR_UNIQUE_CLICKWRAP_ID_HERE",
            packageId: Bundle.main.bundleIdentifier ?? "com.yourcompany.yourapp",
            baseURL: URL(string: "https://api.spotdraft.com/")!,
            domain: "https://your-company.spotdraft.com",
            enableLogging: true // Enable only in development mode
        )

        // Initialize the SpotDraft manager and assign this ViewModel as the event listener.
        try SpotDraftManager.shared.initialize(config: config, listener: self)

        // Load the clickwrap data; results will arrive via `onReady` or `onError`.
        try await SpotDraftManager.shared.loadClickwrap()

    } catch {
        displayErrorMessage = error.localizedDescription
        isLoadingContent = false
        print("❌ Failed to load clickwrap: \(error.localizedDescription)")
    }
}
```

---

### Step 2: Render Policies Dynamically Based on Display Type

This view builder dynamically renders the appropriate UI based on how the clickwrap is configured (e.g., single checkbox, inline content, etc.).

```swift
@ViewBuilder
private func renderClickwrapContent(_ clickwrap: Clickwrap) -> some View {
    switch clickwrap.displayType {
    case .singleCheckbox, .multipleCheckboxes:
        VStack(alignment: .leading, spacing: 12) {
            ForEach(clickwrap.policies) { policy in
                PolicyRow(
                    isChecked: policy.isAccepted,
                    text: policy.attributedString,
                    showCheckbox: true,
                    onTap: {
                        Task {
                            await viewModel.togglePolicyAcceptance(policyId: policy.id)
                        }
                    }
                )
            }
        }

    case .inline:
        if let firstPolicy = clickwrap.policies.first {
            PolicyRow(
                isChecked: true,
                text: firstPolicy.attributedString,
                showCheckbox: false,
                onTap: {}
            )
        }

    case .unknown:
        Text("Unsupported clickwrap format.")
            .foregroundColor(.red)
    }
}
```

### Developer Note: Clickwrap Utility Models & UI Customization

The `Clickwrap`, `Policy`, and `Agreement` models are provided by the SpotDraft Utility as part of its utility layer. These models contain all the metadata required to:

* Render legal policy content accurately
* Track user interactions (e.g., acceptance, agreement views)
* Ensure compliance through structured, consistent data

You are free to build your own custom UI components using this data.

For example, you may use rich attributed text for displaying policy descriptions, custom toggles or checkboxes for acceptance tracking, and any layout you prefer — as long as you integrate with the Utility-provided methods like:

* `togglePolicyAcceptance(policyId:)`
* `markAgreementAsViewed(for:)`
* `submitUserConsent(userIdentifier:)`

The Utility handles state changes internally and communicates updates back to your ViewModel through the `ClickwrapListener` callbacks.

---

### Step 3: Toggle Policy Acceptance on User Interaction

This method informs the Utility when a user accepts or rejects an individual policy.

```swift
/// Call this when a checkbox is toggled by the user.
/// The Utility will notify via `onAcceptanceChange` and `onAllAcceptedChange`.
func togglePolicyAcceptance(policyId: Int) async {
    await SpotDraftManager.shared.togglePolicyAcceptance(policyId: policyId)
}
```

---

### Step 4: Track Agreement View Events

When users view a linked agreement, you must inform the Utility for compliance tracking.

```swift
/// Notifies the Utility when a user has viewed a linked agreement.
/// This should be called alongside your UI logic that opens the link.
func trackAgreementViewed(for url: URL) async {
    if let agreementId = agreementUrlToIdMap[url] {
        await SpotDraftManager.shared.markAgreementAsViewed(agreementId: agreementId, url: url)
    }
}
```

---

### Step 5: Submit User Consent

Once the user has accepted all required policies and provided a user ID or email, this method submits the consent.

```swift
/// Finalizes user acceptance and sends data to SpotDraft.
/// Call this only after all policies are accepted.
func submitUserConsent(userIdentifier: String) async {
    isLoadingContent = true
    displayErrorMessage = nil

    do {
        try await SpotDraftManager.shared.submitAcceptance(userIdentifier: userIdentifier)
        // Success handled in `onSubmitSuccessful`
    } catch {
        print("❌ Consent submission failed: \(error.localizedDescription)")
        // Error will also be routed through `onError`
    }
}
```

---

### Step 6: Handle Utility Events via ClickwrapListener

Conform to `ClickwrapListener` to respond to lifecycle events from the Utility.

```swift
extension MyClickwrapFlowViewModel: ClickwrapListener {

    /// Called when the clickwrap and policy data is successfully loaded.
    func onReady(clickwrap: Clickwrap) {
        self.clickwrapData = clickwrap
        self.isLoadingContent = false

        // Map URLs to agreement IDs to track views later.
        self.agreementUrlToIdMap = Dictionary(
            uniqueKeysWithValues: clickwrap.agreements.compactMap { agreement in
                guard let urlStr = agreement.publicUrl, let url = URL(string: urlStr) else { return nil }
                return (url, agreement.id)
            }
        )

        // Update whether all policies are already accepted.
        self.allPoliciesAccepted = clickwrap.policies.allSatisfy(\.isAccepted)
        print("✅ Clickwrap loaded and ready.")
    }

    /// Called when a single policy’s acceptance status changes.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        if var clickwrap = clickwrapData,
           let index = clickwrap.policies.firstIndex(where: { $0.id == policyId }) {
            clickwrap.policies[index].isAccepted = isAccepted
            self.clickwrapData = clickwrap
        }
    }

    /// Called when all required policies have been accepted or not.
    func onAllAcceptedChange(allAccepted: Bool) {
        self.allPoliciesAccepted = allAccepted
    }

    /// Called when the user consent is successfully submitted to SpotDraft.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoadingContent = false
        self.isSubmissionSuccessful = true
        print("✅ Consent submitted. Submission ID: \(submissionPublicId ?? "N/A")")
    }

    /// Called when any error occurs in the Utility (initialization, fetch, or submission).
    func onError(_ error: Error) {
        self.isLoadingContent = false
        self.displayErrorMessage = error.localizedDescription
        print("❌ Utility Error: \(error.localizedDescription)")
    }

    /// Optional: Called when the user views a linked agreement (PDF, terms page, etc.).
    func onAgreementViewed(agreementId: Int, url: URL) {
        print("Agreement viewed: ID \(agreementId), URL: \(url.absoluteString)")
    }
}
```
---


## Logging

The utility includes a built-in logger to help debug and track its behaviour.

* Logging is **off by default**.
* Enable logging by setting `enableLogging: true` in your `ClickwrapConfig` during initialization.
* Logs appear in the Xcode console with timestamps and log levels (`DEBUG`, `INFO`, `ERROR`).
* Use logs to monitor loading, user actions, and errors during integration.

---

### `ClickwrapListener`: Handling Utility Lifecycle and User Consent Events

Your app conforms to the `ClickwrapListener` protocol to receive asynchronous event callbacks **from** the SpotDraft Utility utility. These callbacks inform your app about the current state of the clickwrap flow, allowing you to update your UI and handle user interactions appropriately.

| **Method**                                            | **Description**                                                                                                                                                                               |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `onReady(clickwrap: Clickwrap)`                       | Called after a successful `loadClickwrap()` call. Provides the fully loaded `Clickwrap` object, which contains all policies and agreements. Use this to render the UI dynamically.            |
| `onSubmitSuccessful(submissionPublicId: String?)`     | Called when the user's consent has been successfully submitted via `submitAcceptance()`. The optional `submissionPublicId` can be used for logging or tracking.                               |
| `onError(_ error: Error)`                             | Centralized callback for **any** error occurring during initialization, loading, acceptance toggling, or submission. Use this to display error messages and handle failure states in your UI. |
| `onAllAcceptedChange(allAccepted: Bool)`              | Triggered when the acceptance status of **all required policies** changes. Use this to enable or disable the final consent submission UI elements, such as a submit button.                   |
| `onAcceptanceChange(policyId: Int, isAccepted: Bool)` | Called when a specific policy's acceptance state changes. Use this to update individual policy UI components accordingly.                                                                     |
| `onAgreementViewed(agreementId: Int, url: URL)`       | Optional callback invoked when a user views a linked agreement (e.g., PDF, terms page). Useful for compliance tracking or analytics.                                                          |

---

### Exploring the Demo App
This repository includes a fully functional demo app to provide a complete, working example of the utility's integration. It's the best way to see the concepts from the guide in action.

#### Demo App Screen Flow
The app demonstrates the entire user journey, from selecting a layout to successful submission.

<table>
  <tr>
    <td align="center"><strong>1. Landing Screen</strong></td>
    <td align="center"><strong>2. Policy Screen</strong></td>
    <td align="center"><strong>3. Welcome Screen</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_landing_screen.png?raw=true" alt="Demo App Landing Screen" width="220"/></td>
    <td align="center"><img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_multi_view.png?raw=true" alt="Demo App Policy Screen" width="220"/></td>
    <td align="center"><img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_welcome_screen.png?raw=true" alt="Demo App Welcome Screen" width="220"/></td>
  </tr>
  <tr>
    <td>The user selects which display type to test. Each button has a unique <code>clickwrapId</code> associated with it.</td>
    <td>The utility fetches the configuration, and the app renders the appropriate UI. The user accepts the terms.</td>
    <td>After successful submission, the app navigates to a final confirmation screen, completing the flow.</td>
  </tr>
</table>

#### How to Run It
1.  Clone this repository.
2.  Open the `ClickwrapDemoApp/ClickwrapDemoApp.xcodeproj` file in Xcode.
3.  Select the `ClickwrapDemoApp` scheme.
4.  Build and run on a simulator or physical device.

## Architectural Flow

The utility follows a clean, unidirectional data flow, ensuring predictable behavior and easy testability.

### Flow Overview

1. **Load:** Your app initializes the SpotDraft manager and calls `loadClickwrap()`. The utility fetches, parses, and returns a `Clickwrap` model asynchronously via the `onReady` listener.
2. **Interact:** User actions are sent from the UI to the ViewModel, which updates state via calls to `SpotDraftManager`. The Utility reports back changes through listener callbacks.
3. **Submit:** The ViewModel calls `submitAcceptance()`. The utility validates user consent and submits it to the API, reporting success or errors via listeners.

---

### Sequence Diagram

```mermaid
---
config:
  look: neo
  theme: redux-dark-color
---
sequenceDiagram
    participant User
    box Host App
    participant HostAppUI as Host App UI (View)
    participant HostAppLogic as Host App Logic (ViewModel)
    end
    box SpotDraftUtility
    participant Manager
    participant Service
    participant Repository
    end
    participant API
    Note over User, API: Phase 1: Host App Starts and Loads Policies
    User->>HostAppUI: Navigates to a screen requiring legal consent
    HostAppUI->>HostAppLogic: Triggers setup (e.g., onAppear / init)
    HostAppLogic->>Manager: await initialize(config, listener: self)
    Manager-->>HostAppLogic: Initialization complete (no errors)
    HostAppLogic->>Manager: await loadClickwrap()
    Manager->>Service: loadClickwrap()
    Service->>Repository: fetchClickwrapData()
    Repository->>API: GET /clickwrap/{id}
    API-->>Repository: Returns raw Clickwrap JSON
    Repository-->>Service: Returns mapped Clickwrap model
    Service-->>Manager: Returns Clickwrap model
    Manager->>HostAppLogic: Calls listener.onReady(clickwrap)
    HostAppLogic->>HostAppUI: Renders policies from received data
    
    Note over User, API: Phase 2: User Interacts with UI
    User->>HostAppUI: Taps a policy checkbox
    HostAppUI->>HostAppLogic: Calls spotDraftManager.togglePolicyAcceptance(policyId: ...)
    HostAppLogic->>Manager: await togglePolicyAcceptance(policyId: ...)
    Manager->>Service: toggleAcceptance(policyId: ...)
    Service-->>Manager: Returns updated policies
    Manager->>HostAppLogic: Calls listener.onAcceptanceChange(policyId, isAccepted)
    Manager->>HostAppLogic: Calls listener.onAllAcceptedChange(allAccepted)
    HostAppLogic->>HostAppUI: Updates UI (checkbox state, submit button enabled/disabled)
    
    Note over User, API: Phase 3: User Submits Consent
    User->>HostAppUI: Taps 'Create Account' button
    HostAppUI->>HostAppLogic: Calls registerUser()
    HostAppLogic->>Manager: await submitAcceptance(userIdentifier: email)
    
    alt Submission Succeeded
        Manager->>Service: submitAcceptance(userIdentifier: ...)
        Service->>Repository: submitAcceptance(userIdentifier: ..., clickwrapPublicId: ..., policies: ..., agreements: ...)
        Repository->>API: POST /execute with consent data
        API-->>Repository: Returns Success JSON (submissionPublicId)
        Repository-->>Service: Returns submissionPublicId
        Service-->>Manager: Returns submissionPublicId
        Manager->>HostAppLogic: Calls listener.onSubmitSuccessful(submissionPublicId)
        HostAppLogic->>HostAppUI: Navigates to next screen (WelcomeView)
    else Submission Failed
        Manager->>Service: submitAcceptance(userIdentifier: ...)
        Service->>Repository: submitAcceptance(...)
        Repository->>API: POST /execute with consent data
        API-->>Repository: Returns Error
        Repository-->>Service: Throws ClickwrapError
        Service-->>Manager: Throws ClickwrapError
        Manager->>HostAppLogic: Calls listener.onError(error)
        HostAppLogic->>HostAppUI: Displays error message to the User
    end
```

---
## Additional Information

### Customization

The **headless** design of the SpotDraft Clickwrap Utility is one of its greatest advantages, offering you complete freedom over UI and UX implementation.

* **Full UI/UX Control:**
  Implement your interface using SwiftUI or UIKit with no constraints. Customize colors, typography, layouts, animations, and interaction patterns to seamlessly align with your app’s branding and design language.

* **Data-Driven UI Rendering:**
  Use the `Clickwrap` data model as the single source of truth. Your UI components should dynamically react to properties like `displayType`, `policies`, and `agreements` to render the exact flow configured in SpotDraft without hardcoding views.

* **Rich Text Support with Interactive Links:**
  Each policy’s `attributedString` includes formatted text with tappable links. In SwiftUI, the native `Text` view supports this out-of-the-box; in UIKit, leverage `UITextView` or custom link-handling mechanisms for a smooth user experience.

* **Extensible Components:**
  Feel free to extend or replace default UI components with your own. For example, build custom checkboxes, toggles, policy accordions, or modal dialogs while syncing with the Utility’s API to maintain compliance and state correctness.

### Best Practices

* **Initialize Once Per Consent Flow:**
  Call `initialize()` a single time during the lifecycle of your consent screen (e.g., in `onAppear` or view initialization). Re-initializing can cause unexpected behavior or redundant network calls.

* **Centralize State Management:**
  Implement the `ClickwrapListener` in one ViewModel to centralize event handling. This approach simplifies debugging, testing, and UI updates.

* **Use a Stable and Unique User Identifier:**
  Always supply a persistent identifier (such as a user ID or email) in `submitAcceptance()`. This ensures audit trails and compliance logs are accurate and traceable.

* **Graceful Error Handling:**
  Implement `onError` to capture and display user-friendly messages. Consider retry mechanisms, offline fallbacks, and clear guidance if consent submission fails.

* **Secure Credentials and Configuration:**
  Never embed secrets (like API keys or sensitive URLs) directly in code. Use `.xcconfig` files, environment variables, or secure vaults to manage configuration per environment (development, staging, production).

* **Keep UI Responsive During Async Calls:**
  Display loading indicators while waiting for `loadClickwrap()` or `submitAcceptance()`. Disable inputs appropriately to prevent duplicate actions.

* **Accessibility and Localization:**
  Ensure your custom UI components respect accessibility standards (VoiceOver, Dynamic Type). Use localization-ready strings to support multiple languages if your user base is diverse.

---

## Troubleshooting & FAQ

| Question / Issue                                    | Suggested Solution                                                                                                                                                                                                                                                         |
| --------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**              | - Enable Utility logging (`enableLogging: true`) and review console output.<br>- Verify `clickwrapId` and `baseURL` are correct.<br>- Check network connectivity.<br>- Confirm the domain is whitelisted in SpotDraft settings.<br>- Validate API credentials and permissions. |
| **`ClickwrapError.policiesNotAccepted` on submit**  | - Ensure all **required** policies are accepted before calling `submitAcceptance()`.<br>- Use `onAllRequiredAcceptedChange` to enable/disable the submit button dynamically.<br>- Provide clear UI prompts for missing acceptances.                                        |
| **`ClickwrapError.apiError` (e.g., 404 Not Found)** | - Usually caused by an incorrect `clickwrapId`.<br>- Double-check the ID in your SpotDraft dashboard and environment.<br>- Ensure the app is pointing to the correct API base URL.                                                                                         |
| **Links in policy text are not tappable.**          | - Confirm you are rendering `policy.attributedString` within a SwiftUI `Text` view or a UIKit `UITextView`.<br>- If using custom views, implement gesture handling to detect and open links.<br>- Test on real devices as simulator behavior may differ.                   |
| **Unexpected UI Behavior or Missing Policies**      | - Clear app cache or reinstall to avoid stale data.<br>- Check SpotDraft dashboard for recent policy changes.<br>- Make sure you reload clickwrap data after any backend updates.                                                                                          |
| **Consent Submission Fails with No Error Message**  | - Verify that your `onError` implementation surfaces errors properly.<br>- Inspect network calls to ensure payload is complete and correct.<br>- Review server logs if accessible.                                                                                         |
---

> **Note:**
> The current implementation of the SpotDraft utility is functional but there are planned enhancements for the next update:
>
> * Improved response formatting to make API data easier to consume and debug
> * Comprehensive error handling with detailed categorisation of errors (network, validation, server-side)
> * More robust and granular error handling to provide clearer feedback and recovery paths
>   These updates aim to increase reliability, maintainability, and developer experience.

---

## Changelog
This project follows **Semantic Versioning (SemVer)**. For a detailed history of all releases, see the `CHANGELOG.md` file.

-   **Version 1.0.0** *(2025-09-02)*
    -   Initial release of the SpotDraft Clickwrap iOS Utility.

## Contact & Support
-   **General Support:** For questions about your SpotDraft account, contact support at [support@spotdraft.com](mailto:support@spotdraft.com).
