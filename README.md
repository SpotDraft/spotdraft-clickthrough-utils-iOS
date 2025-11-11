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

## Table of Contents

- [✨ Key Features](#-key-features)
- [📺 See It in Action & What You Can Build](#-see-it-in-action--what-you-can-build)
- [⚙️ System Requirements](#️-system-requirements)
- [⬇️ Installation](#️-installation)
- [🚀 Getting Started](#-getting-started)
  - [1. Obtain Your Clickwrap ID](#1-obtain-your-clickwrap-id)
  - [2. Initialization](#2-initialization)
  - [3. Loading Data](#3-loading-data)
  - [4. Rendering the UI](#4-rendering-the-ui)
  - [5. Handling User Interactions](#5-handling-user-interactions)
  - [6. Submitting Consent](#6-submitting-consent)
  - [7. Handling Re-acceptance](#7-handling-re-acceptance)
- [📚 API Reference](#-api-reference)
- [🏗️ Architecture Overview](#️-architecture-overview)
- [👍 Best Practices](#-best-practices)
- [🤔 Troubleshooting & FAQ](#-troubleshooting--faq)
- [📱 Exploring the Demo App](#-exploring-the-demo-app)
- [🛣️ Roadmap](#️-roadmap)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)
- [📞 Contact & Support](#-contact--support)

## ✨ Key Features

| Feature                      | Benefit                                                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Dynamic Content Delivery** | Fetches clickwrap configurations directly from your SpotDraft dashboard, so legal content is always up-to-date.     |
| **Modern Concurrency**       | Built with Swift Concurrency (`async/await`, `Actors`) for a thread-safe, responsive, and modern codebase.          |
| **UI Agnostic ("Headless")** | Provides all data and logic but **no UI components**, giving you 100% control over your app's look and feel.          |
| **Event-Driven Architecture**| Uses a clean `ClickwrapListener` protocol to deliver asynchronous events (success, error, state changes).           |
| **Typed Error Handling**     | A comprehensive `ClickwrapError` enum provides robust, predictable, and easy-to-debug error handling.               |
| **Zero Dependencies**        | Built with only native Apple frameworks, ensuring a lightweight footprint with no dependency conflicts.               |

## 📺 See It in Action & What You Can Build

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

## ⚙️ System Requirements
*   **iOS Version:** 15.0+
*   **Xcode Version:** 14.0+
*   **Swift Version:** 5.7+

## ⬇️ Installation

### Swift Package Manager (Recommended)

1.  In Xcode, go to **File > Add Packages...**
2.  Enter the repository URL: `https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl.git`
3.  Select the `main` branch or the latest version.
4.  Add the `SpotDraftClickwrap` library to your app's target.

### Manual Installation

1.  Download the `SpotDraftClickwrap` directory from this repository.
2.  Drag and drop the `SpotDraftClickwrap` folder into the **Project Navigator** in Xcode.
3.  In the dialog that appears:
    *   Select **"Copy items if needed"**.
    *   Choose **"Create groups"**.
    *   Ensure your app's target is selected under **"Add to targets"**.
4.  Click **Finish**.

## 🚀 Getting Started

This guide will walk you through the process of integrating the SpotDraft Clickwrap utility into your iOS application.

### 1. Obtain Your Clickwrap ID

1.  Log in to the [SpotDraft Dashboard](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** > **Clickthrough Settings**.
3.  Copy the **Clickthrough ID**.

### 2. Initialization

The `SpotDraftManager` is a singleton that manages the entire clickwrap lifecycle. It must be configured and initialized once. A good place for this is in your `App`'s `init()` method or in a dedicated service.

```swift
import SwiftUI
import SpotDraftClickwrap

@main
struct YourApp: App {
    init() {
        do {
            let config = ClickwrapConfig(
                clickwrapId: "YOUR_CLICKWRAP_ID",
                baseURL: URL(string: "https://api.spotdraft.com")!,
                domain: "YOUR_APP_DOMAIN" // e.g., "your-app.com"
            )
            try SpotDraftManager.shared.initialize(config: config)
        } catch {
            print("Failed to initialize SpotDraftManager: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            YourInitialView()
        }
    }
}
```

### 3. Loading Data

Before displaying policies, you must load the configuration from the server. This is an asynchronous operation.

#### 3.1. Set the Listener

Your `ViewModel` should conform to the `ClickwrapListener` protocol to receive events from the utility.

```swift
class MyViewModel: ObservableObject, ClickwrapListener {
    @Published var clickwrap: Clickwrap?
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        SpotDraftManager.shared.setListener(self)
    }
    // ... listener methods
}
```

#### 3.2. Load the Clickwrap Data

Call `SpotDraftManager.shared.loadClickwrap()` to fetch the data.

```swift
// In MyViewModel
func loadClickwrap() async {
    isLoading = true
    errorMessage = nil
    do {
        try await SpotDraftManager.shared.loadClickwrap()
    } catch {
        // The onError listener method will be called
    }
}
```

#### 3.3. Handle the `onReady` Callback

When the data is loaded, the `onReady` method of your listener will be called.

```swift
// In MyViewModel
func onReady(clickwrap: Clickwrap) {
    self.clickwrap = clickwrap
    self.isLoading = false
}
```

### 4. Rendering the UI

Use the `displayType` property of the `Clickwrap` object to render the appropriate UI.

```swift
// In your View
@ViewBuilder
private func renderClickwrapContent(_ clickwrap: Clickwrap) -> some View {
    switch clickwrap.displayType {
    case .singleCheckbox, .multipleCheckboxes:
        // Render checkboxes for each policy
    case .inline:
        // Render inline text
    case .unknown:
        Text("Unsupported clickwrap format.")
    }
}
```

### 5. Handling User Interactions

Inform the `SpotDraftManager` of user interactions.

*   **Toggling a Policy:** Call `SpotDraftManager.shared.togglePolicyAcceptance(policyId:)`.
*   **Viewing an Agreement:** Call `SpotDraftManager.shared.markAgreementAsViewed(agreementId:url:)`.

```swift
// In MyViewModel
func togglePolicy(_ policyId: Int) async {
    await SpotDraftManager.shared.togglePolicyAcceptance(policyId: policyId)
}

func viewAgreement(for url: URL) async {
    // Find the agreementId associated with the URL
    if let agreementId = clickwrap?.agreements.first(where: { $0.publicUrl == url.absoluteString })?.id {
        await SpotDraftManager.shared.markAgreementAsViewed(agreementId: agreementId, url: url)
    }
}
```

### 6. Submitting Consent

When the user is ready to submit, call `SpotDraftManager.shared.submitAcceptance(userIdentifier:)`.

#### 6.1. The `onAllAcceptedChange` Callback

Use this callback to enable/disable your submit button.

```swift
// In MyViewModel
@Published var canSubmit = false

func onAllAcceptedChange(allAccepted: Bool) {
    self.canSubmit = allAccepted
}
```

#### 6.2. Submitting and Handling the Response

```swift
// In MyViewModel
func submitConsent(userIdentifier: String) async {
    do {
        try await SpotDraftManager.shared.submitAcceptance(userIdentifier: userIdentifier)
    } catch {
        // The onError listener method will be called
    }
}

func onSubmitSuccessful(submissionPublicId: String?) {
    // Handle successful submission
}
```

### 7. Handling Re-acceptance

For returning users, you can check if they need to re-accept updated policies.

```swift
// In MyViewModel
func checkForReAcceptance(userIdentifier: String) async {
    do {
        try await SpotDraftManager.shared.checkForPolicyReAcceptance(userIdentifier: userIdentifier)
    } catch {
        // The onError listener method will be called
    }
}

func onPolicyReAcceptanceStatus(result: ReAcceptanceResult) {
    switch result {
    case .required(let clickwrap, _):
        // Display the new clickwrap for re-acceptance
        self.clickwrap = clickwrap
    case .notRequired:
        // User is up-to-date
    case .error(let error):
        // Handle error
    }
}
```

## 📚 API Reference

A brief overview of the core components.

*   **`SpotDraftManager`**: The main singleton for interacting with the utility.
*   **`ClickwrapConfig`**: Configuration struct for initialization.
*   **`ClickwrapListener`**: Protocol for receiving events from the utility.
*   **Models (`Clickwrap`, `Policy`, `Agreement`)**: Data models representing the clickwrap configuration.
*   **`ClickwrapError`**: Enum for all possible errors.

## 🏗️ Architecture Overview

The utility follows a clean, unidirectional data flow.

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

## 👍 Best Practices

*   **Initialize Once:** Call `initialize()` once per application lifecycle.
*   **Centralize State:** Use a dedicated `ViewModel` to manage state and listen for events.
*   **Stable User ID:** Use a persistent and unique user identifier.
*   **Graceful Errors:** Implement all `onError` cases to provide clear user feedback.
*   **Secure Configuration:** Use a secure method for managing your `clickwrapId` and other configurations.
*   **Responsive UI:** Always show loading indicators during async operations.

## 🤔 Troubleshooting & FAQ

| Question / Issue                                    | Suggested Solution                                                                                                                                                                                                                                                         |
| --------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**              | - Enable logging (`enableLogging: true`) and review console output.<br>- Verify `clickwrapId` and `baseURL` are correct.<br>- Check network connectivity.<br>- Confirm the domain is whitelisted in SpotDraft settings. |
| **`ClickwrapError.policiesNotAccepted` on submit**  | - Ensure all **required** policies are accepted before calling `submitAcceptance()`.<br>- Use `onAllAcceptedChange` to enable/disable the submit button dynamically. |
| **`ClickwrapError.apiError` (e.g., 404 Not Found)** | - Usually caused by an incorrect `clickwrapId`.<br>- Double-check the ID in your SpotDraft dashboard. |
| **Links in policy text are not tappable.**          | - Ensure you are rendering the `attributedString` from the `Policy` model in a SwiftUI `Text` view. |

## 📱 Exploring the Demo App

This repository includes a fully functional demo app to provide a complete, working example of the utility's integration. It's the best way to see the concepts from the guide in action.

### Demo App Flow Overview

The demo app is designed to showcase a typical user journey and the flexibility of the SpotDraft Clickwrap utility. The flow is as follows:

*   **Register Screen:** This is the initial screen where a new user can sign up. It demonstrates how to present clickwrap agreements during the registration process.
*   **Login Screen:** After registration, the user is directed to the login screen. For existing users, this is their entry point.
*   **Home Screen:** Upon successful login, the user lands on the home screen. This screen represents the main interface of your application. It includes a button to open the "Config Dialog."
*   **Config Dialog:** This dialog allows the user to dynamically change the `clickwrapId` and other configurations. This is a powerful feature for testing different clickwrap setups (e.g., single checkbox, multiple checkboxes, inline) without needing to recompile the app. It showcases the headless nature of the utility and how your app can adapt to different legal requirements on the fly.

### See It in Action: The Consent Lifecycle

The following demo illustrates the entire consent lifecycle, from loading the policies to submitting the user's consent.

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
        The user selects a display type from the Config Dialog. The app calls <code>loadClickwrap()</code>, and the utility fetches the precise configuration and legal text from the SpotDraft API.
        </li>
        <br/>
        <li><strong>Headless UI Rendering:</strong><br/>
        Based on the <code>displayType</code> provided by the utility, the app renders the correct native UI (e.g., single checkbox, multiple checkboxes). This demonstrates that you have full control over the look and feel.
        </li>
        <br/>
        <li><strong>Real-time State Management:</strong><br/>
        As the user interacts with the checkboxes, the utility's logic tracks the consent status and uses the <code>onAllRequiredAcceptedChange</code> listener to enable or disable the "Continue" button in real-time.
        </li>
        <br/>
        <li><strong>Seamless Submission:</strong><br/>
        On submission, the app calls <code>submitAcceptance()</code>. The utility validates the consent, sends the data to the API, and reports success via the <code>onSubmitSuccessful</code> listener, triggering navigation to the Welcome Screen.
        </li>
      </ol>
    </td>
  </tr>
</table>

### How to Run the Demo App

1.  Clone this repository.
2.  Open the `ClickwrapDemoApp/ClickwrapDemoApp.xcodeproj` file in Xcode.
3.  Select the `ClickwrapDemoApp` scheme.
4.  Build and run on a simulator or physical device.

## 🛣️ Roadmap

*   Improved response formatting for easier debugging.
*   Comprehensive error handling with detailed categorization.
*   More granular error handling for clearer feedback and recovery paths.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a pull request.

## 📄 License

This project is licensed under the MIT License.

## 📞 Contact & Support

*   **General Support:** [support@spotdraft.com](mailto:support@spotdraft.com)