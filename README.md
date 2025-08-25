<p align="start">
  <img src="https://api.spotdraft.com/static/images/logo-blue.svg" width="250" alt="SpotDraft Logo">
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


The **SpotDraft Clickwrap iOS Utility** eliminates the complexity of building legally-compliant user consent flows. It acts as a robust, secure, and reusable bridge between your iOS application and the SpotDraft backend, handling all API communication, data mapping, and state management so you can focus on your app's core features.


## ✨ Key Features

| Feature                      | Benefit                                                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Dynamic Content Delivery** | Fetches all clickwrap configurations directly from your SpotDraft dashboard, ensuring content is always up-to-date. |
| **Modern Concurrency**       | Built with Swift Concurrency (`async/await` and `Actors`) for a thread-safe, responsive, and modern codebase.       |
| **UI Agnostic ("Headless")** | Provides all data and logic but contains **no UI components**, giving you complete control over the look and feel.    |
| **Event-Driven Architecture**| Uses a clean `ClickwrapListener` protocol to deliver asynchronous events (success, error, state changes) to your app. |
| **Typed Error Handling**     | A comprehensive `ClickwrapError` enum allows for robust, predictable, and easy-to-debug error handling.         |
| **Zero Dependencies**        | Built using only native Apple frameworks, ensuring it is lightweight and won't introduce dependency conflicts.      |


## 🎨 What You Can Build

This utility is **headless**, giving you 100% control over the UI. The API provides a `displayType` to help you render the exact experience required by your legal team, configured directly from the SpotDraft dashboard.

<table>
  <tr>
    <td align="center">
      <h4>Multiple Checkboxes</h4>
      <p>Ideal for onboarding where users must accept distinct policies like Terms of Service and a Privacy Policy.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_multicheck_view.png" alt="Multiple Checkboxes UI Preview" width="300" />
    </td>
    <td align="center">
      <h4>Single Checkbox</h4>
      <p>Perfect for summarizing multiple agreements into a single, concise acceptance statement to reduce friction.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_single_view.png" alt="Single Checkbox UI Preview" width="300" />
    </td>
    <td align="center">
      <h4>Inline Layout</h4>
      <p>Used when acceptance is implied by an action, like "By clicking Sign Up, you agree...". Lowest friction method.</p>
      <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_inline_view.png" alt="Inline Layout UI Preview" width="300" />
    </td>
  </tr>
</table>


## 📚 Quick Links & Resources

| Resource                               | Description                                                                                                                               |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| 🚀 **[Full Integration Walkthrough](#-usage-guide-a-full-walkthrough)** | **Start here.** A step-by-step guide with complete code examples showing how to integrate the utility from start to finish. |
| 🔑 **[Obtaining Your Clickwrap ID](#️-obtaining-your-clickwrap-id)**                        | A guide on where to find your required `clickwrapId` in the SpotDraft Dashboard. You'll need this to get started.                     |
| 📖 **[API Reference](#-api-reference--core-concepts)**                                             | A detailed breakdown of all public classes, methods, and protocols available in the utility.                                          |
| 🗺️ **[Architectural Flow Diagram](#-architectural--data-flow)**                            | A visual diagram that explains how your app, the utility, and the SpotDraft API interact with each other.                         |
| 🚑 **[Troubleshooting & FAQ](#-troubleshooting--faq)**                        | Find solutions to common errors and answers to frequently asked questions about the integration process.                          |
| 🌐 **[SpotDraft API Docs](https://docs.spotdraft.com/api)**                             | The official, in-depth documentation for the SpotDraft REST API endpoints used by this utility.                                     |
|  DEMO **[Demo Application](./DemoApp/)**                                        | This repository includes a **fully functional demo app** (built in SwiftUI) that you can run and use as a reference.     |


## 📋 System Requirements

*   **iOS Version:** 15.0+
*   **Xcode Version:** 14.0+
*   **Swift Version:** 5.7+


## 📦 Installation

This utility is distributed via the **Swift Package Manager**.

1.  In Xcode, open your project and navigate to **File > Add Packages...**
2.  In the search bar, paste the repository URL: `https://github.com/spotdraft/spotdraft-clickwrap-ios.git`
3.  Select the package, choose your dependency rule (e.g., "Up to Next Major Version"), and click **Add Package**.
4.  Select the `SpotDraftUtils` library and add it to your app's main target.


## ⚙️ Configuration & Setup

Before use, the utility must be configured with a unique **Clickwrap ID** from your SpotDraft dashboard.

### 🔑 Obtaining Your Clickwrap ID

1.  **Log In** to the [SpotDraft website](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** in the side menu.
3.  Select an existing "Clickthrough Package" or create a new one.
4.  Inside the package, create and **Publish** at least one legal agreement.
5.  Navigate to the **Clickthrough Settings** tab.

> **Action:** Here you will find the **Clickthrough ID**. Click the copy icon to copy the UUID string to your clipboard. On this same page, you can also configure the **Display View** (`Single Checkbox`, etc.).

### 🛠️ Configuring the Utility in Your App

Provide your credentials by creating a `ClickwrapConfig` object and passing it to the `SpotDraftManager` during initialization.

```swift
import SpotDraftUtils

// This setup is typically done in a ViewModel or a central service.
func setupSpotDraft() async {
    // 1. Create the configuration object.
    let config = ClickwrapConfig(
        // ⚠️ PASTE YOUR COPIED CLICKTHROUGH ID HERE
        clickwrapId: "123e4567-e89b-12d3-a456-426614174000",
        
        // ⚠️ USE YOUR ORGANIZATION'S BASE URL
        baseURL: URL(string: "https://api.spotdraft.com/")!, 

        // Recommended settings
        enableLogging: true // Set to `false` for production builds
    )

    // 2. Initialize the manager with the config and a listener.
    do {
        // `self` should conform to the `ClickwrapListener` protocol.
        try await SpotDraftManager.shared.initialize(config: config, listener: self)
    } catch {
        print("Failed to initialize SpotDraftManager: \(error)")
        // Handle initialization failure in your UI.
    }
}
```

## 🚀 Usage Guide: A Full Walkthrough

### ▶️ Step 1: Initialize and Fetch Content

In your view's `onAppear` or `viewDidLoad`, call a method in your ViewModel to configure the manager and fetch the legal agreements.

```swift
// In your ViewModel (e.g., RegistrationViewModel.swift)
@MainActor
func setupAndFetch() async {
    // ... call the setupSpotDraft() method from the previous step ...
    try await SpotDraftManager.shared.initialize(config: config, listener: self)
    
    // Once initialized, trigger the data fetch.
    // The result will arrive asynchronously in the onReady/onError listener methods.
    do {
        try await SpotDraftManager.shared.loadClickwrap()
    } catch {
        // This catch block will handle errors from the `loadClickwrap` call.
        // The `onError` listener will also be called with the same error.
        print("Failed to start loading clickwrap: \(error)")
    }
}
```

### 🔔 Step 2: Listen for Events with `ClickwrapListener`

Your ViewModel must conform to `ClickwrapListener` to react to events from the utility and update your UI state.

```swift
extension RegistrationViewModel: ClickwrapListener {
    // Called when data is successfully fetched.
    func onReady(clickwrap: Clickwrap) {
        self.clickwrap = clickwrap // Update a @Published property
        self.isLoading = false
    }

    // Called when consent is successfully submitted.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        // Navigate to the next screen.
    }

    // Called for ANY error that occurs.
    func onError(_ error: Error) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription // Show an error banner
    }

    // Called when the acceptance state of all *required* policies changes.
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        self.canSubmit = allAccepted // Enable/disable your submit button
    }
}
```

### 👆 Step 3: Handle User Input with `ClickwrapEventHandler`

Conform your ViewModel to `ClickwrapEventHandler` to process UI interactions and communicate them to the manager.

```swift
extension RegistrationViewModel: ClickwrapEventHandler {
    // Called from your UI when a user taps a checkbox.
    func didTogglePolicy(policyId: Int) {
        // 1. Immediately update your local state for a responsive UI.
        guard let index = clickwrap?.policies.firstIndex(where: { $0.id == policyId }) else { return }
        clickwrap?.policies[index].isAccepted.toggle()
        
        // 2. Asynchronously notify the manager to sync its state.
        Task {
            if let policy = clickwrap?.policies[index] {
                await SpotDraftManager.shared.acceptPolicies([policy])
            }
        }
    }
    // ... implement other handlers like didViewAgreement ...
}
```

### ✅ Step 4: Submit User Consent

When the user taps your final submission button, call `submitAcceptance`.

```swift
// In your ViewModel...
func submitRegistration() async {
    // ⚠️ Replace with a real, stable user ID from your system.
    let userIdentifier = "user-uuid-12345"
    
    do {
        // The utility automatically validates that all required policies have been accepted.
        try await SpotDraftManager.shared.submitAcceptance(userIdentifier: userIdentifier)
    } catch {
        // Errors are delivered to your `onError` listener, so extra handling here is optional.
        print("Submit acceptance failed. The onError listener will handle the UI.")
    }
}
```


## 📖 API Reference & Core Concepts

### `ClickwrapListener`: Reacting to Utility Events

Your application conforms to this protocol to receive asynchronous events **FROM** the SpotDraft utility.

| Method                                      | When It's Called                                                                                              | Typical Action in Your App                                                                                                      |
| :------------------------------------------ | :------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------ |
| `onReady(clickwrap: Clickwrap)`             | After `loadClickwrap()` succeeds. This is the **primary success callback** for fetching data.                   | Hide loading indicators. Use the received `clickwrap` object to render your policies UI.                                        |
| `onSubmitSuccessful(...)`                   | After `submitAcceptance()` succeeds and the user's consent is recorded by the API.                          | Hide loading indicators. Navigate the user to the next screen in your application flow.                                         |
| `onError(_ error: Error)`                   | When **any** operation (`initialize`, `loadClickwrap`, `submitAcceptance`) fails for any reason.                | Hide loading indicators. Display a user-friendly error message based on the received `error` object.                          |
| `onAllRequiredAcceptedChange(...)`          | Automatically, whenever a user's action (via `acceptPolicies`) causes the overall consent status to change. | Enable or disable your main submission button (e.g., "Create Account").                                                         |

### `ClickwrapEventHandler`: Handling User Actions

Your ViewModel conforms to this protocol to process user interactions that happen **IN** your UI.

| Method                              | When Your UI Should Call It                                                                                     | Purpose & `SpotDraftManager` Method Called                                                                                             |
| :---------------------------------- | :-------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------- |
| `didTogglePolicy(policyId: Int)`    | When the user taps a single checkbox corresponding to an individual policy.                                     | To inform the utility that a policy's acceptance state has changed. This calls `await manager.acceptPolicies([...])`.          |
| `didToggleAllRequiredPolicies()`    | When the user taps a single, summarized checkbox (for `.singleCheckbox` layouts).                               | To inform the utility that all required policies should be accepted/unaccepted at once. This calls `await manager.acceptPolicies([...])`. |
| `didViewAgreement(...)`             | When the user taps a hyperlink within the legal text (`attributedString`).                                     | To inform the utility that the user has viewed a legal document, which is important for compliance. This calls `await manager.viewAgreement(...)`. |

## 🗺️ Architectural & Data Flow

The utility uses a clean, unidirectional data flow, ensuring a predictable and testable integration.

<!-- A link to your architecture diagram. Ensure this image is in your repository. -->
<p align="center">
  <img src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/img_flow_diagram.png" alt="SpotDraft iOS Utility Workflow Diagram">
</p>

1.  **Phase 1: Initialization & Load:** Your app configures and initializes `SpotDraftManager`, then calls `loadClickwrap()`. The utility handles the network call and data parsing, delivering a `Clickwrap` object back via the `onReady` listener.

2.  **Phase 2: User Interaction:** Your UI sends actions to your ViewModel (`ClickwrapEventHandler`). The ViewModel updates its state for instant UI feedback and asynchronously informs the `SpotDraftManager` to sync the utility's internal state.

3.  **Phase 3: Submission:** Your ViewModel calls `submitAcceptance()`. The utility validates all requirements are met before sending the final consent record to the SpotDraft API. The result is delivered back via `onSubmitSuccessful` or `onError`.


## 💡 Customization

The **headless** nature of this library is its core strength.
-   **Full UI/UX Control:** Build your interface with SwiftUI or UIKit. Control all colors, fonts, layouts, and animations to match your app's brand perfectly.
-   **Data-Driven Rendering:** Your UI reads from the `Clickwrap` data model to render the correct view (`displayType`, `policies`, etc.).
-   **Rich Text and Links:** The `policy.attributedString` property provides pre-formatted text with tappable hyperlinks. A SwiftUI `Text` view renders this automatically. Use the `.tint()` modifier to style the link color.


## ✅ Best Practices

-   **Initialize Early, Initialize Once:** Call `initialize()` once per feature flow, typically in `onAppear`.
-   **Use a Single Listener:** For a given user flow (like registration), use a single class (e.g., your ViewModel) as the `ClickwrapListener` to centralize state management.
-   **Use a Stable `userIdentifier`:** The ID sent to `submitAcceptance` must be a persistent, unique identifier from your system (e.g., a database UUID), not a volatile one like an email address.
-   **Provide Graceful Error Handling:** Always implement `onError` to show clear, user-friendly error messages.
-   **Secure Your Credentials:** Never hardcode secret keys. Use Xcode Configurations (`.xcconfig`), a `.plist` file excluded from version control, or the iOS Keychain.


## 🚑 Troubleshooting & FAQ

| Question / Error                                | Solution                                                                                                                                                                                                                                                          |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**          | Check the console logs (with `enableLogging: true`). Common causes are:<br>1. An incorrect `clickwrapId` or `baseURL` in your `ClickwrapConfig`.<br>2. A network issue (the `onError` callback should fire).<br>3. The domain is not whitelisted in SpotDraft settings. |
| **`ClickwrapError.policiesNotAccepted`**          | This error is thrown by `submitAcceptance` if not all `isRequired` policies are accepted. Use the `onAllRequiredAcceptedChange` listener to dynamically enable/disable your submit button.                                                                         |
| **`ClickwrapError.apiError` (404 Not Found)**     | This almost always means the `clickwrapId` is incorrect or doesn't exist in the target environment (e.g., staging vs. production). Double-check the ID in your SpotDraft dashboard.                                                                                |
| **Links in text are not tappable.**             | Ensure you are rendering `policy.attributedString` in a SwiftUI `Text` view or a `UITextView`. Standard `String` properties will not render hyperlinks. Use the `.tint()` modifier in SwiftUI to style the link color.                                               |
| **Can I use this with UIKit?**                  | **Yes.** The library is UI-agnostic. Your `UIViewController` can conform to the `ClickwrapListener` and `ClickwrapEventHandler` protocols just like a SwiftUI ViewModel.                                                                                             |


## 📜 Changelog

This project follows **Semantic Versioning (SemVer)**. For a detailed history of all releases, see the `CHANGELOG.md` file.

-   **Version 1.0.0** *(YYYY-MM-DD)*
    -   Initial release of the SpotDraft Clickwrap iOS Utility.


## 📞 Contact & Support

-   **Bug Reports & Feature Requests:** Please open an issue on the [GitHub repository](https://github.com/spotdraft/spotdraft-clickwrap-ios/issues).
-   **General Support:** For questions about your SpotDraft account or API access, contact the SpotDraft support team at [support@spotdraft.com](mailto:support@spotdraft.com) or visit our [support portal](https://www.spotdraft.com/support).
