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

### Installation
This utility is distributed via the **Swift Package Manager**.
1.  In Xcode, navigate to **File > Add Packages...**
2.  Paste the repository URL: `https://github.com/spotdraft/spotdraft-clickwrap-ios.git`
3.  Select the `SpotDraftUtils` library and add it to your app's target.

### Configuration & Setup
Before use, the utility must be configured with a unique **Clickwrap ID**.

#### Obtaining Your Clickwrap ID
1.  **Log In** to the [SpotDraft website](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** in the side menu.
3.  Select or create a "Clickthrough Package."
4.  Inside, create and **Publish** at least one legal agreement.
5.  Go to the **Clickthrough Settings** tab.

> **Action:** Copy the **Clickthrough ID** (UUID string). On this same page, you can also configure the **Display View** (`Single Checkbox`, etc.), which the utility will respect.

---

## Integration Guide
Follow these steps for a complete point-by-point integration.

### Step 1: Configure the Manager
Create a `ClickwrapConfig` object with your credentials. This is the first and most critical step.

```swift

 let config = ClickwrapConfig(
        clickwrapId: "YOUR_CLICKWRAP_ID",
        baseURL: "https://api.spotdraft.com/",
        packageId: "YOUR_PACKAGE_ID",
        domain: "YOUR_DOMAIN",
        enableLogging: true // Recommended for debugging
    )
    
    // 2. Initialize the manager. The object calling this (`self`) must conform to `ClickwrapListener`.
    try await SpotDraftManager.initialize(config: config, listener: self)
```

### Step 2: Initialize and Fetch Data
With the configuration ready, call `initialize` and then `loadClickwrap` to fetch the legal agreements from the backend.

```swift
func setupAndFetch() async {
    do {
        // First, ensure the manager is configured and initialized.
        try await configureManager()
        
        // Now, trigger the asynchronous data fetch.
        // The result will be delivered to the `onReady` or `onError` listener.
        try await SpotDraftManager.loadClickwrap()
        
    } catch {
        // Errors from either configuration or fetching will be caught here.
        // The `onError` listener will also be called with the same error.
        print("Setup or fetch failed: \(error)")
    }
}
```

### Step 3: Implement the `ClickwrapListener` (Callbacks)
Your ViewModel must conform to `ClickwrapListener` to receive events back **from** the utility. This is how you update your UI based on the utility's state.

```swift
// As an extension on your ViewModel
extension MyViewModel: ClickwrapListener {

    /// Called when the clickwrap data is successfully fetched and ready.
    /// This is the primary success callback for loading data.
    ///
    /// ✅ Action: Hide loading indicators and use the `clickwrap` object
    ///          to render your legal policies UI.
    func onReady(clickwrap: Clickwrap) {
        self.clickwrapData = clickwrap // Update a @Published property
        self.isLoading = false
    }

    /// Called when the user's consent has been successfully recorded by the API.
    ///
    /// ✅ Action: Hide loading indicators and navigate the user to the
    ///          next screen in your app (e.g., the main dashboard).
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.registrationSuccess = true
    }

    /// The central callback for ANY error that occurs (init, load, or submit).
    ///
    /// ❌ Action: Hide loading indicators and display a user-friendly
    ///          error message based on the received `error` object.
    func onError(_ error: Error) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription
    }

    /// Called automatically whenever the acceptance state of all *required* policies changes.
    ///
    // ✅ Action: Use the `allAccepted` boolean to enable or disable your
    ///          main submission button (e.g., "Create Account," "Continue").
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        self.allRequiredAccepted = allAccepted
    }
    
    /// (Optional) Called for fine-grained tracking of individual policy acceptance changes.
    /// Most use cases can leave this empty.
    ///
    /// 📊 Action: Use for granular analytics tracking or fine-grained UI updates if needed.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        // Example: print("Policy \(policyId) acceptance is now \(isAccepted)")
    }
}
```

### Step 4: Implement the `ClickwrapEventHandler` (Handlers)
Your ViewModel should also conform to `ClickwrapEventHandler` to process user interactions **from** your UI and inform the utility.

```swift
// As another extension on your ViewModel
extension MyViewModel: ClickwrapEventHandler {
    // Call this when a user taps a single policy checkbox in your UI.
    func didTogglePolicy(policyId: Int) {
        // Update local state first for a responsive UI.
        Task {
            if let policy = findPolicy(byId: policyId) { // Your logic to find the policy
                await SpotDraftManager.shared.acceptPolicies([policy])
            }
        }
    }

    // Call this when a user taps a single, summarized "Accept All" checkbox.
    func didToggleAllRequiredPolicies() {
        Task {
            // Your logic to get all required policies.
            await SpotDraftManager.shared.acceptPolicies(allRequiredPolicies)
        }
    }

    // Call this when a user taps a hyperlink within the legal text.
    // This is important for compliance tracking.
    func didViewAgreement(agreementId: Int, url: URL) {
        Task {
            await SpotDraftManager.shared.viewAgreement(agreementId: agreementId)
        }
    }
}
```

### Step 5: Submit User Consent
When the user is ready to proceed, call `submitAcceptance` with their unique identifier.

```swift
func submitConsent() async {
    let userIdentifier = "user@gmail.com" // Must be a stable, unique ID
    
    do {
        try await SpotDraftManager.submitAcceptance(userIdentifier: userIdentifier)
    } catch {
        // Errors are already delivered to the `onError` listener.
        print("Submission failed. The listener will handle the UI.")
    }
}
```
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

---

## API Reference
A detailed breakdown of the primary protocols for interacting with the utility.

### `ClickwrapListener`: Reacting to Utility Events
Your app conforms to this protocol to receive asynchronous events **from** the utility.

| Method                           | Description                                                                                                   |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `onReady(clickwrap:)`            | Called after `loadClickwrap()` succeeds. Provides the `Clickwrap` object needed to render your UI.            |
| `onSubmitSuccessful(submissionId:)`| Called after `submitAcceptance()` succeeds. Signals that consent is recorded and you can proceed.         |
| `onError(error:)`                | Central callback for **any** failure. Use this for all error UI.                                          |
| `onAllRequiredAcceptedChange(accepted:)` | Called when the user's actions meet (or fail to meet) all consent requirements. Use to toggle submit button state. |

### `ClickwrapEventHandler`: Handling User Actions
Your app calls these methods to inform the utility of user interactions **in** your UI.

| Method                           | Purpose                                                                                                      |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `didTogglePolicy(policyId:)`     | Call this when a user taps a checkbox for a single policy.                                                   |
| `didToggleAllRequiredPolicies()` | Call this when a user taps a single, summarized checkbox.                                                    |
| `didViewAgreement(agreementId:, url:)` | Call this when a user taps a link to view a full legal document.                                         |

---

## Architectural Flow
The utility uses a clean, unidirectional data flow for a predictable and testable integration.

<p align="center">
  <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_utility_flow.png?raw=true" alt="SpotDraft iOS Utility Workflow Diagram">
</p>

1.  **Load:** Your app initializes the manager and calls `loadClickwrap()`. The utility fetches and parses data, returning a `Clickwrap` object via the `onReady` listener.
2.  **Interact:** Your UI sends user actions to your ViewModel, which calls methods on the `SpotDraftManager` to sync state.
3.  **Submit:** Your ViewModel calls `submitAcceptance()`. The utility validates consent and sends the final record to the API, reporting back via `onSubmitSuccessful` or `onError`.

---

## Additional Information

### Customization
The **headless** nature of this library is its core strength.
-   **Full UI/UX Control:** Build your interface with SwiftUI or UIKit. Control all colors, fonts, layouts, and animations to match your app's brand perfectly.
-   **Data-Driven Rendering:** Your UI reads from the `Clickwrap` data model to render the correct view (`displayType`, `policies`, etc.).
-   **Rich Text and Links:** The `policy.attributedString` property provides pre-formatted text with tappable hyperlinks. A SwiftUI `Text` view renders this automatically.

### Best Practices
-   **Initialize Once Per Flow:** Call `initialize()` once when your feature screen appears.
-   **Use a Single Listener:** A single ViewModel acting as the `ClickwrapListener` centralizes state management.
-   **Use a Stable User Identifier:** The ID sent to `submitAcceptance` must be a persistent, unique identifier from your system (e.g., a database UUID).
-   **Provide Graceful Error Handling:** Always implement `onError` to show clear, user-friendly error messages.
-   **Secure Your Credentials:** Never hardcode secrets. Use Xcode Configurations (`.xcconfig`) or other secure methods.

---

## Troubleshooting & FAQ

| Question / Error                                | Solution                                                                                                                                                                                                                                                          |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**          | Check console logs (`enableLogging: true`). Common causes:<br>1. Incorrect `clickwrapId` or `baseURL`.<br>2. A network issue (the `onError` callback should fire).<br>3. The domain is not whitelisted in SpotDraft settings. |
| **`ClickwrapError.policiesNotAccepted`**          | Thrown by `submitAcceptance` if not all `isRequired` policies are accepted. Use `onAllRequiredAcceptedChange` to dynamically enable/disable your submit button.                                                                         |
| **`ClickwrapError.apiError` (404 Not Found)**     | Almost always means the `clickwrapId` is incorrect or doesn't exist in the target environment. Double-check the ID in your dashboard.                                                                                |
| **Links in text are not tappable.**             | Ensure you are rendering `policy.attributedString` in a SwiftUI `Text` view or `UITextView`.                                                                                                                                      |

---

## Changelog
This project follows **Semantic Versioning (SemVer)**. For a detailed history of all releases, see the `CHANGELOG.md` file.

-   **Version 1.0.0** *(2025-08-25)*
    -   Initial release of the SpotDraft Clickwrap iOS Utility.

## Contact & Support
-   **Bug Reports & Feature Requests:** Please open an issue on the [GitHub repository](https://github.com/spotdraft/spotdraft-clickwrap-ios/issues).
-   **General Support:** For questions about your SpotDraft account, contact support at [support@spotdraft.com](mailto:support@spotdraft.com).
