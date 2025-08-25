<p >
  <img src="https://api.spotdraft.com/static/images/logo-blue.svg" width="300" alt="SpotDraft Logo">
</p>
<h1>SpotDraft Clickwrap iOS Utility</h1>

<p>
  A complete, headless Swift library for integrating SpotDraft's legally-binding Clickwrap agreements into any iOS application with ease.
</p>

<p >
  <a href="https://swift.org/package-manager/"><img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen.svg" alt="SwiftPM Compatible"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Swift-5.7%2B-orange.svg" alt="Swift 5.7+"></a>
  <a href="https://developer.apple.com/ios"><img src="https://img.shields.io/badge/platform-iOS%2015%2B-blue.svg" alt="Platform iOS 15+"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License: MIT"></a>
  <a href="https://semver.org"><img src="https://img.shields.io/badge/Version-1.0.0-success.svg" alt="Version 1.0.0"></a>
</p>

Drastically simplify the integration of legally-compliant user consent flows. This utility acts as a robust, secure, and reusable bridge to the SpotDraft backend, handling all API communication, data mapping, and state management so you can focus on building your app.

---

## Key Features

| Feature                      | Benefit                                                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Dynamic Content Delivery** | Fetches clickwrap configurations directly from your SpotDraft dashboard, so legal content is always up-to-date.     |
| **Modern Concurrency**       | Built with Swift Concurrency (`async/await`, `Actors`) for a thread-safe, responsive, and modern codebase.          |
| **UI Agnostic ("Headless")** | Provides all data and logic but **no UI components**, giving you 100% control over your app's look and feel.          |
| **Event-Driven Architecture**| Uses a clean `ClickwrapListener` protocol to deliver asynchronous events (success, error, state changes).           |
| **Typed Error Handling**     | A comprehensive `ClickwrapError` enum provides robust, predictable, and easy-to-debug error handling.               |
| **Zero Dependencies**        | Built with only native Apple frameworks, ensuring a lightweight footprint with no dependency conflicts.               |

---

## What You Can Build

This utility is **headless**, giving you full control over the UI. The API provides a `displayType` to help you render the exact experience required by your legal team, configured directly from the SpotDraft dashboard.

<table>
  <tr>
    <td align="center" valign="top">
      <h4>Multiple Checkboxes</h4>
      <p>Ideal for onboarding where users must accept distinct policies like Terms of Service and a Privacy Policy.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_multicheck_view.png?raw=true" alt="Multiple Checkboxes UI Preview" width="280" />
    </td>
    <td align="center" valign="top">
      <h4>Single Checkbox</h4>
      <p>Perfect for summarizing multiple agreements into a single, concise acceptance statement to reduce friction.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_single_view.png?raw=true" alt="Single Checkbox UI Preview" width="280" />
    </td>
    <td align="center" valign="top">
      <h4>Inline Layout</h4>
      <p>Used when acceptance is implied by an action, like "By clicking Sign Up, you agree...". Lowest friction method.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_inline_view.png?raw=true" alt="Inline Layout UI Preview" width="280" />
    </td>
  </tr>
</table>

---


## See It in Action
<table>
  <tr>
    <td align="center" valign="top">
      <a href="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/video_sample_app_working_flow.mp4">
        <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/video_sample_app_working_flow.gif?raw=true" alt="SpotDraft Clickwrap iOS Utility Demo" width="250">
      </a>
    </td>
    <td valign="top">
      <h4>Demo App Flow Breakdown</h4>
      This video showcases the complete workflow within our demo app, built entirely using the SpotDraft utility:
      <ol style="margin-top: 12px; padding-left: 20px;">
        <li>
          <p><strong>Landing Page:</strong> The demo starts on a main screen presenting three integration options: Multiple Checkboxes, Single Checkbox, and Inline View.</p>
        </li>
        <li>
          <p><strong>Dynamic UI Rendering:</strong> Tapping an option fetches the specific configuration from the SpotDraft backend and renders the corresponding UI, demonstrating the utility's "headless" nature.</p>
        </li>
        <li>
          <p><strong>User Interaction:</strong> The user interacts with the checkboxes, and the main "Continue" button enables or disables in real-time based on whether all required terms are accepted.</p>
        </li>
        <li>
          <p><strong>Successful Submission:</strong> After accepting, the user submits their consent. The utility communicates with the API and, upon success, the app navigates to a final "Welcome" screen.</p>
        </li>
      </ol>
    </td>
  </tr>
</table>

---

## Quick Links & Resources

| Resource                                   | Description                                                                    |
| ------------------------------------------ | ------------------------------------------------------------------------------ |
| [Usage Guide](#-usage-guide) | A step-by-step guide to integrate the utility from start to finish.            |
| [Get Your ID](https://www.spotdraft.com/products/clickthrough) | Learn where to find your required `clickwrapId` in the SpotDraft Dashboard.  |
| [Architectural Flow](https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_flow_diagram.png) | A visual diagram explaining the data flow between your app and the utility. |
| [SpotDraft API Docs](https://api.spotdraft.com/api/docs/#section/Clickthrough-APIs-and-SDK) | The official documentation for the SpotDraft REST API.                     |
| [Demo App](https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/tree/refactor/ClickwrapDemoApp) | A fully functional SwiftUI demo app to use as a reference.                   |

---

## System Requirements
*   **iOS Version:** 15.0+
*   **Xcode Version:** 14.0+
*   **Swift Version:** 5.7+

## Installation
This utility is distributed via the **Swift Package Manager**.
1.  In Xcode, navigate to **File > Add Packages...**
2.  Paste the repository URL: `https://github.com/spotdraft/spotdraft-clickwrap-ios.git`
3.  Select the `SpotDraftUtils` library and add it to your app's target.

---

## Configuration & Setup
Before use, the utility must be configured with a unique **Clickwrap ID**.

### Obtaining Your Clickwrap ID
1.  **Log In** to the [SpotDraft website](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** in the side menu.
3.  Select or create a "Clickthrough Package."
4.  Inside, create and **Publish** at least one legal agreement.
5.  Go to the **Clickthrough Settings** tab.

> **Action:** Copy the **Clickthrough ID** (UUID string). On this same page, you can also configure the **Display View** (`Single Checkbox`, etc.), which the utility will respect.

### Configuring the Utility
Create a `ClickwrapConfig` object and pass it to the `SpotDraftManager` during initialization.

```swift
import SpotDraftUtils

// Initialize the manager once per feature flow.
func configureManager() async throws {
    let config = ClickwrapConfig(
        clickwrapId: "123e4567-e89b-12d3-a456-426614174000", // ⚠️ Found in your SpotDraft Dashboard
        baseURL: URL(string: "https://api.spotdraft.com/")!, // ⚠️ Use your organization's base URL
        enableLogging: true                                 // Recommended for debugging
    )
    
    // `self` must conform to the `ClickwrapListener` protocol.
    try await SpotDraftManager.shared.initialize(config: config, listener: self)
}
```

---

## Usage Guide

### Step 1: Initialize and Fetch Content
Call the `initialize` and `loadClickwrap` methods. The utility handles all networking and delivers the result via the listener protocol.

```swift
// In your ViewModel, triggered by onAppear or viewDidLoad
@MainActor
func setupAndFetch() async {
    do {
        try await configureManager()
        try await SpotDraftManager.shared.loadClickwrap()
    } catch {
        // The `onError` listener will also be called with this error.
        print("Setup or fetch failed: \(error)")
    }
}
```

### Step 2: Listen for Events with `ClickwrapListener`
Conform your logic handler (e.g., ViewModel) to `ClickwrapListener` to receive events from the utility and update your UI.

```swift
// As an extension on your ViewModel
extension MyViewModel: ClickwrapListener {
    // Called when clickwrap data is successfully fetched.
    func onReady(clickwrap: Clickwrap) {
        self.clickwrapData = clickwrap // Update a @Published property to render your UI
    }

    // Called when the user's consent is successfully recorded.
    func onSubmitSuccessful(submissionPublicId: String?) {
        // Navigate to the next screen in your app.
    }

    // Called for ANY error during the process.
    func onError(_ error: Error) {
        self.errorMessage = error.localizedDescription // Display an error banner
    }

    // Called when acceptance state changes for required policies.
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        self.canSubmit = allAccepted // Enable or disable your submit button
    }
}
```

### Step 3: Handle User Input with `ClickwrapEventHandler`
Conform your ViewModel to `ClickwrapEventHandler` to process UI interactions and notify the utility.

```swift
// As another extension on your ViewModel
extension MyViewModel: ClickwrapEventHandler {
    // Called when a user taps a checkbox in your UI.
    func didTogglePolicy(policyId: Int) {
        // 1. Immediately update local state for a responsive UI.
        // (Your logic here to toggle the `isAccepted` flag on your local model)
        
        // 2. Asynchronously notify the manager to sync its internal state.
        Task {
            if let policy = findPolicy(byId: policyId) {
                await SpotDraftManager.shared.acceptPolicies([policy])
            }
        }
    }
}
```

### Step 4: Submit User Consent
When the user is ready to proceed, call `submitAcceptance` with their unique identifier.

```swift
// In a ViewModel method triggered by a button tap
func submitConsent() async {
    let userIdentifier = "user-uuid-from-your-system-12345" // ⚠️ Must be a stable, unique ID
    
    do {
        try await SpotDraftManager.shared.submitAcceptance(userIdentifier: userIdentifier)
    } catch {
        // Errors are already delivered to the `onError` listener.
        print("Submission failed. The listener will handle the UI.")
    }
}
```
---

## API Reference

### `ClickwrapListener`: Reacting to Utility Events
Your app conforms to this protocol to receive asynchronous events **FROM** the utility.

| Method                           | Description                                                                                                   |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `onReady(clickwrap:)`            | Called after `loadClickwrap()` succeeds. Provides the `Clickwrap` object needed to render your UI.            |
| `onSubmitSuccessful(submissionId:)`| Called after `submitAcceptance()` succeeds. Signals that consent is recorded and you can proceed.         |
| `onError(error:)`                | Central callback for **any** failure (`initialize`, `load`, `submit`). Use this for all error UI.          |
| `onAllRequiredAcceptedChange(accepted:)` | Called automatically when the user's actions meet (or fail to meet) all consent requirements. Use to toggle submit button state. |

### `ClickwrapEventHandler`: Handling User Actions
Your app calls these methods to inform the utility of user interactions **IN** your UI.

| Method                           | Purpose                                                                                                      |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `didTogglePolicy(policyId:)`     | Call this when a user taps a checkbox for a single policy.                                                   |
| `didToggleAllRequiredPolicies()` | Call this when a user taps a single, summarized checkbox (for `.singleCheckbox` layouts).                    |
| `didViewAgreement(agreementId:, url:)` | Call this when a user taps a link to view a full legal document. Essential for compliance tracking.    |

---

## Architectural Flow
The utility uses a clean, unidirectional data flow for a predictable and testable integration.

<p align="center">
  <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_flow_diagram.png?raw=true" alt="SpotDraft iOS Utility Workflow Diagram">
</p>

1.  **Load:** Your app initializes the manager and calls `loadClickwrap()`. The utility fetches and parses data, returning a `Clickwrap` object via the `onReady` listener.
2.  **Interact:** Your UI sends user actions to your ViewModel, which calls methods on the `SpotDraftManager` (like `acceptPolicies`) to sync state.
3.  **Submit:** Your ViewModel calls `submitAcceptance()`. The utility validates consent and sends the final record to the API, reporting back via `onSubmitSuccessful` or `onError`.

---

## Customization
The **headless** nature of this library is its core strength.
-   **Full UI/UX Control:** Build your interface with SwiftUI or UIKit. Control all colors, fonts, layouts, and animations to match your app's brand perfectly.
-   **Data-Driven Rendering:** Your UI reads from the `Clickwrap` data model to render the correct view (`displayType`, `policies`, etc.).
-   **Rich Text and Links:** The `policy.attributedString` property provides pre-formatted text with tappable hyperlinks. A SwiftUI `Text` view renders this automatically. Use the `.tint()` modifier to style the link color.

---

## Best Practices
-   **Initialize Once Per Flow:** Call `initialize()` once when your feature screen appears.
-   **Use a Single Listener:** A single ViewModel acting as the `ClickwrapListener` centralizes state management.
-   **Use a Stable `userIdentifier`:** The ID sent to `submitAcceptance` must be a persistent, unique identifier from your system (e.g., a database UUID), not a volatile one like an email address.
-   **Provide Graceful Error Handling:** Always implement `onError` to show clear, user-friendly error messages.
-   **Secure Your Credentials:** Never hardcode secrets. Use Xcode Configurations (`.xcconfig`) or other secure methods.

---

## Troubleshooting & FAQ

| Question / Error                                | Solution                                                                                                                                                                                                                                                          |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**          | Check console logs (`enableLogging: true`). Common causes:<br>1. Incorrect `clickwrapId` or `baseURL` in your `ClickwrapConfig`.<br>2. A network issue (the `onError` callback should fire).<br>3. The domain is not whitelisted in SpotDraft settings. |
| **`ClickwrapError.policiesNotAccepted`**          | Thrown by `submitAcceptance` if not all `isRequired` policies are accepted. Use `onAllRequiredAcceptedChange` to dynamically enable/disable your submit button.                                                                         |
| **`ClickwrapError.apiError` (404 Not Found)**     | Almost always means the `clickwrapId` is incorrect or doesn't exist in the target environment (e.g., staging vs. production). Double-check the ID in your dashboard.                                                                                |
| **Links in text are not tappable.**             | Ensure you are rendering `policy.attributedString` in a SwiftUI `Text` view or a `UITextView`. Standard `String` properties won't render hyperlinks. Use the `.tint()` modifier in SwiftUI to style the link color.                                               |

---

## Changelog
This project follows **Semantic Versioning (SemVer)**. For a detailed history of all releases, see the `CHANGELOG.md` file.

-   **Version 1.0.0** *(2025-08-25)*
    -   Initial release of the SpotDraft Clickwrap iOS Utility.

## Contact & Support
-   **Bug Reports & Feature Requests:** Please open an issue on the [GitHub repository](https://github.com/spotdraft/spotdraft-clickwrap-ios/issues).
-   **General Support:** For questions about your SpotDraft account, contact support at [support@spotdraft.com](mailto:support@spotdraft.com).
