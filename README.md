# SpotDraft Clickwrap iOS Utility

![SpotDraft Logo](https://api.spotdraft.com/static/images/logo-blue.svg)

[![Swift Version](https://img.shields.io/badge/Swift-5.7%2B-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2015%2B-blue.svg)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)](https://opensource.org/licenses/MIT)
[![Version](https://img.shields.io/badge/Version-1.0.0-success.svg)](https://semver.org)

The **SpotDraft Clickwrap iOS Utility** is a native Swift library that provides a complete, headless backend integration for SpotDraft's Clickwrap product. It manages all API communication, data mapping, and stateful logic required to fetch and submit legal agreements, allowing you to build legally-binding user consent flows in a fraction of the time.

## Overview

This utility was built to solve a common and critical challenge for developers: implementing legally-binding user consent flows without spending weeks on boilerplate networking code and complex state management. It acts as a robust, secure, and reusable bridge between your iOS application and the SpotDraft backend.

*   **Problem it solves:** It eliminates the need for developers to write repetitive, complex, and error-prone networking and data-handling code for legal consent flows. It provides a secure, reliable, and reusable solution, drastically reducing integration time.
*   **Who it’s for:** iOS developers building applications that require users to accept legal terms, such as Terms of Service, Privacy Policies, or other consent forms, during onboarding, checkout, or feature use.

---

## 📚 Quick Links & Resources

| Resource                               | Description                                                                                                                               |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| 🚀 **[Full Integration Walkthrough](#-usage-guide-a-full-walkthrough)** | **Start here.** A step-by-step guide showing how to integrate the utility from start to finish with complete code examples. |
| 🔑 **[Obtaining Your Clickwrap ID](#-obtaining-your-clickwrap-id)**                        | A guide on where to find your required `clickwrapId` in the SpotDraft Dashboard. You'll need this to get started.                     |
| 📖 **[API Reference](#-api-reference--core-concepts)**                                             | A detailed breakdown of all public classes, methods, and protocols available in the utility.                                          |
| 🗺️ **[Architectural Flow Diagram](#-architectural--data-flow)**                            | A visual diagram that explains how your app, the utility, and the SpotDraft API interact with each other.                         |
| 🚑 **[Troubleshooting & FAQ](#-troubleshooting--faq)**                        | Find solutions to common errors and answers to frequently asked questions about the integration process.                          |
| 🌐 **[SpotDraft API Docs](https://docs.spotdraft.com/api)**                             | The official, in-depth documentation for the SpotDraft REST API endpoints used by this utility.                                     |
|  DEMO **[Demo Application](./DemoApp/)**                                        | This repository includes a **fully functional demo app** (built in SwiftUI) that you can run and use as a reference.     |

---

## Table of Contents

1.  [Features](#-features)
2.  [System Requirements](#-system-requirements)
3.  [Installation](#-installation)
4.  [Configuration & Setup](#-configuration--setup)
5.  [Usage Guide: A Full Walkthrough](#-usage-guide-a-full-walkthrough)
    *   [Step 1: Setup and Configuration](#️-step-1-setup-and-configuration)
    *   [Step 2: Fetching Clickwrap Content](#-step-2-fetching-clickwrap-content)
    *   [Step 3: Handling User Input](#-step-3-handling-user-input-with-clickwrapeventhandler)
    *   [Step 4: Listening for Events](#-step-4-listening-for-events-with-clickwraplistener)
    *   [Step 5: Submitting User Consent](#-step-5-submitting-user-consent)
6.  [API Reference & Core Concepts](#-api-reference--core-concepts)
    *   [`ClickwrapListener`: Reacting to Utility Events](#clickwraplistener-reacting-to-utility-events)
    *   [`ClickwrapEventHandler`: Handling User Actions](#clickwrapeventhandler-handling-user-actions)
7.  [Architectural & Data Flow](#-architectural--data-flow)
8.  [Customization](#-customization)
9.  [Best Practices](#-best-practices)
10. [Troubleshooting & FAQ](#-troubleshooting--faq)
11. [Changelog](#-changelog)
12. [Contact & Support](#-contact--support)

---

## ✨ Features

This utility is designed to be lightweight yet powerful, providing a focused set of features to streamline development.

| Feature                      | Benefit                                                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Dynamic Content Delivery** | Fetches all clickwrap configurations directly from your SpotDraft dashboard, ensuring content is always up-to-date. |
| **Modern Concurrency**       | Built with Swift Concurrency (`async/await` and `Actors`) for a thread-safe, responsive, and modern codebase.       |
| **UI Agnostic ("Headless")** | Provides all necessary data and logic but contains **no UI components**, giving you 100% control over the look and feel. |
| **Event-Driven Architecture**| Uses a clean `ClickwrapListener` protocol to deliver asynchronous events (success, error, state changes) to your app. |
| **Typed Error Handling**     | A comprehensive `ClickwrapError` enum allows for robust, predictable, and easy-to-debug error handling.         |
| **Zero Dependencies**        | Built using only native Apple frameworks, ensuring it is lightweight and will not introduce dependency conflicts. |

---

## 📋 System Requirements

*   **iOS Version:** 15.0+
*   **Xcode Version:** 14.0+
*   **Swift Version:** 5.7+

---

## 📦 Installation

This utility is distributed via the **Swift Package Manager**. To add it to your Xcode project:

1.  In Xcode, open your project and navigate to **File > Add Packages...**
2.  In the search bar, paste the repository URL: `https://github.com/spotdraft/spotdraft-clickwrap-ios.git`
3.  Select the package, choose your dependency rule (e.g., "Up to Next Major Version"), and click **Add Package**.
4.  Select the `SpotDraftUtils` library and add it to your app's main target.

---

## ⚙️ Configuration & Setup

Before you can use the utility, you must configure it with a unique **Clickwrap ID** obtained from your SpotDraft dashboard. This ID tells the utility which specific set of agreements to fetch.

### 🔑 Obtaining Your Clickwrap ID

1.  **Log In to SpotDraft:** Navigate to the [SpotDraft website](https://www.spotdraft.com) and log in.
2.  **Navigate to Clickthroughs:** In the side navigation menu, click on **Clickthrough**.
3.  **Select or Create a Package:** Either click an existing "Clickthrough Package" or create a new one. A package is a container for a group of related agreements (e.g., "New User Onboarding").
4.  **Publish Agreements:** Inside the package, create and publish at least one legal agreement (e.g., Terms of Service).
5.  **Find Your ID:** Navigate to the **Clickthrough Settings** tab. Here you will find the **Clickthrough ID**, a unique UUID string.
    
    <!-- An actual screenshot would be ideal here -->
    *   **Action:** Click the copy icon to copy the ID to your clipboard.
    *   **On this same page,** configure the **Display View** (`Single Checkbox`, `Multiple Checkboxes`, or `Inline`). The utility will respect this setting.

### 🛠️ Configuring the Utility in Your App

Once you have your Clickwrap ID, provide it to the utility via the `ClickwrapConfig` struct when you initialize the `SpotDraftManager`.

**Example:**
```swift
// 1. Create the configuration object.
let config = ClickwrapConfig(
    // ⚠️ PASTE YOUR COPIED CLICKTHROUGH ID HERE
    clickwrapId: "123e4567-e89b-12d3-a456-426614174000",
    
    // ⚠️ USE YOUR ORGANIZATION'S BASE URL
    baseURL: URL(string: "https://api.spotdraft.com/")!, 

    // Optional but recommended settings
    packageId: "com.yourcompany.yourapp",
    domain: "https://www.yourcompany.com",
    enableLogging: true // Set to `false` for production builds
)

// 2. Initialize the manager with the config.
do {
    try await SpotDraftManager.shared.initialize(config: config, listener: self)
    // ... proceed to load data
} catch {
    print("Failed to initialize: \(error)")
}
```

---

## 🚀 Usage Guide: A Full Walkthrough

This section provides practical examples for integrating the utility into a standard MVVM architecture.

### ▶️ Step 1: Setup and Configuration

Initialize the utility once when your view or feature loads. This is typically done in a ViewModel's method called from `onAppear` or `viewDidLoad`.

```swift
// In your ViewModel (e.g., RegistrationViewModel.swift)
import SpotDraftUtils
import SwiftUI

@MainActor
final class RegistrationViewModel: ObservableObject {
    private let spotDraftManager = SpotDraftManager.shared

    /// Call this method when your view first appears.
    func setupAndFetch() async {
        do {
            // 1. Create the configuration object.
            let config = ClickwrapConfig(
                clickwrapId: "YOUR_UNIQUE_CLICKWRAP_ID",
                baseURL: URL(string: "https://api.spotdraft.com/")!,
                enableLogging: true
            )

            // 2. Initialize the manager and assign a listener.
            try await spotDraftManager.initialize(config: config, listener: self)
            
        } catch {
            print("❌ Initialization Failed: \(error.localizedDescription)")
            // Update UI to show an error state.
        }
    }
}
```

### 📥 Step 2: Fetching Clickwrap Content

After a successful initialization, trigger the data fetch. The result will be delivered asynchronously to your `ClickwrapListener` methods.

```swift
// Continuing from the `setupAndFetch` method above...
func setupAndFetch() async {
    do {
        let config = ClickwrapConfig(/*...*/)
        try await spotDraftManager.initialize(config: config, listener: self)

        // 3. Trigger the asynchronous data fetch.
        // The result will arrive in the `onReady` or `onError` listener methods.
        try await spotDraftManager.loadClickwrap()
        
    } catch {
        print("❌ Setup or Fetch Failed: \(error.localizedDescription)")
    }
}
```

### 👆 Step 3: Handling User Input with `ClickwrapEventHandler`

Your ViewModel should conform to `ClickwrapEventHandler` to process user interactions from your UI. Your SwiftUI view will call these methods.

```swift
// In your ViewModel...
extension RegistrationViewModel: ClickwrapEventHandler {
    
    /// Called from your UI when a user taps a policy checkbox.
    func didTogglePolicy(policyId: Int) {
        guard var currentClickwrap = self.clickwrap,
              let index = currentClickwrap.policies.firstIndex(where: { $0.id == policyId }) else { return }
        
        // 1. Update the local state for a responsive UI.
        currentClickwrap.policies[index].isAccepted.toggle()
        self.clickwrap = currentClickwrap
        
        // 2. Asynchronously notify the manager to sync the state.
        Task {
            await spotDraftManager.acceptPolicies([currentClickwrap.policies[index]])
        }
    }
    
    // ... other handler methods like didViewAgreement ...
}
```

### 🔔 Step 4: Listening for Events with `ClickwrapListener`

Your ViewModel should conform to `ClickwrapListener` to receive events back **from** the utility and update your UI state.

```swift
// In your ViewModel...
extension RegistrationViewModel: ClickwrapListener {
    
    /// Called when data is successfully fetched and ready.
    func onReady(clickwrap: Clickwrap) {
        print("Listener: ✅ Data is ready. Updating UI.")
        self.isLoading = false
        self.clickwrap = clickwrap // Update a @Published property to redraw your view.
    }

    /// Called when the user's acceptance is successfully recorded.
    func onSubmitSuccessful(submissionPublicId: String?) {
        print("Listener: ✅ Consent submitted! ID: \(submissionPublicId ?? "N/A")")
        self.isLoading = false
        self.registrationSuccess = true // Trigger navigation to the next screen.
    }

    /// Called for ANY error that occurs.
    func onError(_ error: Error) {
        print("Listener: ❌ An error occurred: \(error.localizedDescription)")
        self.isLoading = false
        self.errorMessage = error.localizedDescription // Update UI to show an error banner.
    }

    /// Called whenever the acceptance state of all *required* policies changes.
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        print("Listener: All required policies accepted state is now: \(allAccepted)")
        self.allRequiredAccepted = allAccepted // Use this to enable/disable your submit button.
    }
    
    // Optional callback for granular tracking
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {}
}
```

### ✅ Step 5: Submitting User Consent

When the user is ready to finalize their agreement, call `submitAcceptance` with a unique identifier for the user.

```swift
// In your ViewModel...
func submitRegistration() async {
    // 1. Get a stable, unique identifier for the current user.
    let userIdentifier = "user-id-from-your-system-12345" // ⚠️ Replace with a real user ID.
    
    do {
        // 2. The utility validates that all required policies have been accepted.
        try await spotDraftManager.submitAcceptance(userIdentifier: userIdentifier)
    } catch {
        // 3. The error will be delivered to your `onError` listener method.
        print("Submit acceptance failed. The onError listener will handle the UI.")
    }
}
```

---

## 📖 API Reference & Core Concepts

### `ClickwrapListener`: Reacting to Utility Events

Your application conforms to this protocol to receive asynchronous events **FROM** the SpotDraft utility.

| Method                                      | When It's Called                                                                                              | Typical Action in Your App                                                                                                      |
| :------------------------------------------ | :------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------ |
| `onReady(clickwrap: Clickwrap)`             | After `loadClickwrap()` succeeds. This is the **primary success callback** for fetching data.                   | Hide loading indicators. Use the received `clickwrap` object to render your policies UI (e.g., update a `@Published` property). |
| `onSubmitSuccessful(submissionPublicId: String?)` | After `submitAcceptance()` succeeds and the user's consent is recorded by the API.                          | Hide loading indicators. Navigate the user to the next screen in your application flow (e.g., the main dashboard).             |
| `onError(_ error: Error)`                   | When **any** operation (`initialize`, `loadClickwrap`, `submitAcceptance`) fails for any reason.                | Hide loading indicators. Display a user-friendly error message based on the received `error` object.                          |
| `onAllRequiredAcceptedChange(allAccepted: Bool)`  | Automatically, whenever a user's action (via `acceptPolicies`) causes the overall consent status to change. | Enable or disable your main submission button (e.g., "Create Account," "Continue").                                             |
| `onAcceptanceChange(policyId: Int, isAccepted: Bool)` | Automatically, after `acceptPolicies` is called for any single policy.                                      | (Optional) Use for granular analytics tracking or fine-grained UI updates.                                                      |

### `ClickwrapEventHandler`: Handling User Actions

Your application's logic handler (e.g., a ViewModel) conforms to this protocol to process user interactions that happen **IN** your UI.

| Method                              | When Your UI Should Call It                                                                                     | Purpose & `SpotDraftManager` Method Called                                                                                             |
| :---------------------------------- | :-------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------- |
| `didTogglePolicy(policyId: Int)`    | When the user taps a single checkbox corresponding to an individual policy.                                     | To inform the utility that a policy's acceptance state has changed. This then calls `await manager.acceptPolicies([...])`.          |
| `didToggleAllRequiredPolicies()`    | When the user taps a single, summarized checkbox that controls all required policies (for `.singleCheckbox` layouts). | To inform the utility that all required policies should be accepted or unaccepted at once. This calls `await manager.acceptPolicies([...])`. |
| `didViewAgreement(agreementId: Int, url: URL)` | When the user taps a hyperlink within the legal text (`attributedString`). This is often handled in an `.onOpenURL` modifier. | To inform the utility that the user has been given the opportunity to view a legal document, which is important for compliance. This calls `await manager.viewAgreement(...)`. |

---

## 🗺️ Architectural & Data Flow

The utility is designed with a clean, unidirectional data flow that separates concerns between your application, the utility's public API, and its internal implementation.


<!-- This is a placeholder diagram. Replace with an actual URL. -->

### Workflow Explained

1.  **Phase 1: Initialization & Data Loading:** Your app initializes the `SpotDraftManager` and requests the clickwrap content. The utility handles the network call and data parsing, delivering a clean `Clickwrap` object to your app via the `onReady` listener.

2.  **Phase 2: User Interaction:** When a user interacts with your UI (e.g., taps a checkbox), your view notifies your ViewModel (`ClickwrapEventHandler`). The ViewModel updates its state for instant UI feedback and then asynchronously informs the `SpotDraftManager` to sync the utility's internal state.

3.  **Phase 3: Submission:** When the user performs the final action (e.g., taps "Create Account"), your ViewModel calls `submitAcceptance`. The utility validates all requirements are met before sending the consent record to the SpotDraft API. The result is delivered back via the `onSubmitSuccessful` or `onError` listener.

---

## 🎨 Customization

The SpotDraft Clickwrap iOS Utility is intentionally **headless**, meaning it contains **no UI components**. This is a core design feature that gives you 100% control over the user experience.

-   **Full UI/UX Control:** You build the user interface using SwiftUI, UIKit, or any other native framework. You control the colors, fonts, layout, and animations to ensure the flow perfectly matches your app's branding.
-   **Data-Driven Rendering:** The utility provides your application with a `Clickwrap` data model. Your UI simply reads properties from this model—like `displayType` and the array of `policies`—and renders the appropriate views.
-   **Rich Text and Links:** The `policy.attributedString` property delivers pre-formatted text with embedded, tappable hyperlinks. A SwiftUI `Text` view will render this automatically. Style the link color using the `.tint()` modifier.

---

## ✅ Best Practices

*   **Initialize Early, Initialize Once:** Call `SpotDraftManager.initialize()` once during your feature's setup phase (e.g., in `onAppear`).
*   **Use a Single Listener for a Flow:** For a given user flow (like registration), use a single class (e.g., your ViewModel) as the `ClickwrapListener` to centralize state management.
*   **Use a Stable `userIdentifier`:** The `userIdentifier` provided to `submitAcceptance` must be a persistent, unique identifier from your user management system (e.g., a database UUID). Avoid volatile identifiers like an email address.
*   **Provide Graceful Error Handling:** Always implement the `onError` listener method to display clear, user-friendly messages.
*   **Secure Your Credentials:** Never hardcode secret keys or API tokens directly in your source code. Use Xcode Configurations (`.xcconfig`), a `.plist` file excluded from version control, or the iOS Keychain.

---

## 🚑 Troubleshooting & FAQ

| Question / Error                                | Solution                                                                                                                                                                                                                                                          |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Why is my `onReady` callback never fired?**     | Check your console logs (with `enableLogging: true`). The most likely causes are:<br>1. An incorrect `clickwrapId` or `baseURL` in your `ClickwrapConfig`.<br>2. A network issue. The `onError` callback should fire in this case.<br>3. The domain is not whitelisted in SpotDraft settings. |
| **`ClickwrapError.policiesNotAccepted`**          | This error is thrown by `submitAcceptance` when the user has not accepted all policies where `isRequired` is `true`. Use the `onAllRequiredAcceptedChange` listener callback to enable/disable your submit button dynamically.                      |
| **`ClickwrapError.apiError` (404 Not Found)**     | This almost always means the `clickwrapId` you provided is incorrect or does not exist in the API environment you are pointing to (e.g., staging vs. production). Double-check the ID in your SpotDraft dashboard.     |
| **Links in the text are not tappable.**           | Ensure you are using the `policy.attributedString` property with a SwiftUI `Text` view. Standard `String` properties will not render hyperlinks. If the color is wrong, use the `.tint()` modifier on a parent view to style the links.        |
| **Can I use this utility with UIKit?**            | **Yes.** The utility is UI-agnostic. Your `UIViewController` can conform to the `ClickwrapListener` and `ClickwrapEventHandler` protocols just like a SwiftUI ViewModel. |

---

## 📜 Changelog

This utility follows **Semantic Versioning (SemVer)**. For a detailed history of all releases and changes, please refer to the `CHANGELOG.md` file in the root of this repository.

*   **Version 1.0.0** *(YYYY-MM-DD)*
    *   Initial release of the SpotDraft Clickwrap iOS Utility.
    *   Features: `initialize`, `loadClickwrap`, `submitAcceptance`.
    *   Support for `singleCheckbox`, `multipleCheckboxes`, and `inline` display types.

---

## 📞 Contact & Support

*   **Bug Reports & Feature Requests:** Please open an issue on the [GitHub repository](https://github.com/spotdraft/spotdraft-clickwrap-ios/issues).
*   **General Support:** For questions related to your SpotDraft account or API access, please contact the SpotDraft support team at [support@spotdraft.com](mailto:support@spotdraft.com) or visit our [support portal](https://www.spotdraft.com/support).