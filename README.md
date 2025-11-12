<p>
  <img src="https://api.spotdraft.com/static/images/logo-blue.svg" width="350" alt="SpotDraft Logo">
</p>

<h1>SpotDraft Clickwrap iOS SDK</h1>

<p>
  A lightweight, headless, and modern Swift library for integrating legally-binding SpotDraft Clickwrap agreements into any iOS application.
</p>

<p>
  <a href="https://swift.org/package-manager/"><img src="https://img.shields.io/badge/SwiftPM-compatible-brightgreen.svg" alt="SwiftPM Compatible"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Swift-5.7%2B-orange.svg" alt="Swift 5.7+"></a>
  <a href="https://developer.apple.com/ios"><img src="https://img.shields.io/badge/platform-iOS%2015%2B-blue.svg" alt="Platform iOS 15+"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License: MIT"></a>
  <a href="https://semver.org"><img src="https://img.shields.io/badge/Version-1.0.0-success.svg" alt="Version 1.0.0"></a>
</p>

---
## Overview

The **SpotDraft Clickwrap iOS SDK** offers a clean, secure, and scalable way to embed legally-compliant consent flows directly into your native iOS apps.  
Built as a **headless SDK**, it manages backend communication, data normalization, and state handling — allowing you to focus on delivering seamless user experiences while maintaining airtight legal compliance.

## What is SpotDraft Clickwrap?

A **clickwrap** agreement is a legally binding digital contract where users provide consent by tapping a button or selecting a checkbox (e.g., *“I agree to the Terms of Service”*).

SpotDraft empowers you to **create, publish, and track** these agreements from a centralized dashboard.  
This SDK acts as the bridge between your dashboard configuration and your app UI — enabling you to present legal terms and capture user consent effortlessly.

## Why This SDK?

Integrating legal agreements can be **time-consuming, error-prone, and repetitive**.  
This SDK abstracts the complexity by providing:

-  Event-driven consent flow
-  Automated backend communication
-  Built-in data and state management
-  Minimal UI constraints — fully customizable

Simply integrate, bind events, and you're ready to go — **no legal boilerplate or custom backend logic required**.

---

## Key Features

| Feature | Description |
|--------|-------------|
| Dynamic & Headless | Retrieves clickwrap configuration directly from your SpotDraft dashboard. The SDK handles logic and data, while you retain full control over UI implementation. |
| Modern & Asynchronous | Built using Swift's `async/await` for safe, performant, and non-blocking execution. |
| Event-Driven Architecture | Utilizes a `ClickwrapListener` protocol to stream real-time events such as state changes, success callbacks, and error updates for seamless UI integration. |
| Typed Error Handling | Offers a clearly-defined `ClickwrapError` enum for predictable, structured, and efficient error management. |
| Zero Dependencies | Uses only native Apple frameworks to ensure minimal footprint and zero third-party conflicts. |
| Re-Acceptance Logic | Automatically validates if returning users must re-accept updated terms, ensuring compliance with evolving legal requirements. |

---

## System Requirements

| Requirement | Minimum Version |
|------------|-----------------|
| iOS        | 15.0+           |
| Xcode      | 14.0+           |
| Swift      | 5.7+            |


### Compatibility Notes

This SDK is designed to work seamlessly with:

- Native iOS projects (UIKit and SwiftUI supported)
- Swift Package Manager integrations
- Modern iOS architectures (MVC, MVVM, VIPER, Clean Architecture)

It does **not** rely on third-party libraries, ensuring compatibility and stability across enterprise-level applications.

---

## Getting Started (Step-by-Step)

This guide will walk you through the process of integrating the SpotDraft Clickwrap utility into your iOS application.



### 1. SpotDraftClickwrap Util Download

1.  Download the [`SpotDraftClickwrap`](https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/releases/download/Utils/SpotDraftClickwrap.zip) directory from this repository.
2.  Drag the `SpotDraftClickwrap` folder into your Xcode project.
3.  Ensure **"Copy items if needed"** and **"Create groups"** are selected, and add the files to your app's target.


### 2. Obtain Your Clickwrap ID

1.  **Log In** to the [SpotDraft](https://www.spotdraft.com).
2.  Navigate to **Clickthrough** in the side menu.
3.  Select or create a "Clickthrough Package."
4.  Inside, create and **Publish** at least one legal agreement.
5.  Go to the **Clickthrough Settings** tab.

### 3. Initialization

`SpotDraftManager` is a singleton responsible for managing the complete clickwrap lifecycle.  It must be initialized once when your application starts — typically in your app's `init()` method.

```swift
do {
    let config = ClickwrapConfig(
        clickwrapId: "YOUR_CLICKWRAP_ID", // Replace with your actual ID
        baseURL: "https://api.spotdraft.com",
        domain: "your-app-domain.com"
    )
    try SpotDraftManager.initialize(application: .shared, config: config)
} catch {
    fatalError("Failed to initialize SpotDraftManager: \(error.localizedDescription)")
}
```

### 4. Loading Data (Fetch Agreements)
#### 4.1. Set the Listener
Your screen or ViewModel must conform to the `ClickwrapListener` protocol to receive events from the SDK.

```swift
// Register the clickwrap event listener
SpotDraftManager.setClickwrapListener(listener: self)

// Callback methods triggered by the SDK
func onReady(clickwrap: Clickwrap) { }

func onAcceptanceChange(policyId: Int, isAccepted: Bool) { }

func onAllAcceptedChange(allAccepted: Bool) { }

func onAgreementViewed(agreementId: Int) { }

func onSubmitSuccessful(submissionPublicId: String?) { }

func onError(error: ClickwrapError) { }

func onPolicyReAcceptanceStatus(result: ReAcceptanceResult) { }
```


#### 4.2. Load the Clickwrap Data
Call `SpotDraftManager.loadClickwrap()` to fetch the data.

```swift
    SpotDraftManager.loadClickwrap()
```

#### 4.3. Handle the `onReady` Callback
When the data is loaded, the `onReady` method of your listener will be called.

```swift
func onReady(clickwrap: Clickwrap) {
}
```

### 5. Rendering the UI

Use the `displayType` property of the `Clickwrap` object to render the appropriate UI. The SDK is headless, so you have full control over the UI.

```swift
// In your View
@ViewBuilder
private func renderClickwrapContent(for clickwrap: Clickwrap) -> some View {
    switch clickwrap.displayType {
    case .singleCheckbox, .multipleCheckboxes:
        // Render checkboxes for each policy
        ForEach(clickwrap.policies) { policy in
            PolicyRow(policy: policy) // Your custom view for a policy
        }
    case .inline:
        // Render inline text for implied consent
        if let policy = clickwrap.policies.first {
            Text(policy.content.htmlStripped()) // A helper to strip HTML for simple display
        }
    case .unknown:
        Text("Unsupported clickwrap format.")
    }
}
```

### 6. Handling User Interactions

Inform the `SpotDraftManager` of user interactions.

```swift
func togglePolicy(_ policyId: Int) {
    SpotDraftManager.togglePolicyAcceptance(policyId: policyId)
}

func viewAgreement(agreementId: Int) {
    SpotDraftManager.markAgreementAsViewed(agreementId: agreementId)
}
```

### 7. Submitting Consent

#### 7.1. The `onAllAcceptedChange` Callback
Use this callback to enable/disable your submit button.

```swift
func onAllAcceptedChange(allAccepted: Bool) {
    self.canSubmit = allAccepted
}
```

#### 7.2. Submitting and Handling the Response
When the user is ready to submit, call `SpotDraftManager.submitAcceptance(userIdentifier:)`.

> **What is a `userIdentifier`?**
> This should be a **stable and unique** string that identifies the user, such as their email address or a permanent user ID from your database (e.g., a UUID). This is crucial for associating the consent record with the correct user.

```swift
    SpotDraftManager.submitAcceptance(userIdentifier: userIdentifier)

// Listener method for successful submission
func onSubmitSuccessful(submissionPublicId: String?) {
    // Navigate to the next screen
}
```

### 7. Handling Re-acceptance

For returning users, check if they need to re-accept updated policies.

```swift
    SpotDraftManager.checkForPolicyReAcceptance(userIdentifier: userIdentifier)

// Listener method for re-acceptance status
func onPolicyReAcceptanceStatus(result: ReAcceptanceResult) {
    switch result {
    case .required(let clickwrap, _):
    case .notRequired:
        print("User has accepted the latest policies.")
    case .error(let error):
        self.errorMessage = error.localizedDescription
    }
}
```

---

## API Reference

### `SpotDraftManager`

The main singleton for interacting with the utility.

| Method                                               | Description                                                                                             |
| :--------------------------------------------------- | :------------------------------------------------------------------------------------------------------ |
| `initialize(application:config:)`                    | **(Required)** Configures and initializes the manager. Must be called once before any other method.     |
| `setClickwrapListener(listener:)`                    | Sets the object that will receive callbacks for clickwrap events.                                       |
| `loadClickwrap()`                                    | Asynchronously fetches the clickwrap configuration from the SpotDraft API.                              |
| `togglePolicyAcceptance(policyId:)`                  | Toggles the acceptance state of a specific policy.                                                      |
| `markAgreementAsViewed(agreementId:)`                | Marks a legal agreement as having been viewed by the user.                                              |
| `submitAcceptance(userIdentifier:)`                  | Submits the collected consent to the SpotDraft API.                                                     |
| `checkForPolicyReAcceptance(userIdentifier:)`        | Checks if a returning user needs to re-accept updated policies.                                         |
| `getClickwrap() -> Clickwrap?`                       | Synchronously returns the currently loaded `Clickwrap` object, if available.                            |
| `isAllAccepted() -> Bool`                            | Synchronously returns `true` if all required policies are currently in an accepted state.               |
| `shutdown()`                                         | Shuts down the manager and releases all resources. Call this when the utility is no longer needed.      |

### `ClickwrapListener`

A protocol for receiving events from the `SpotDraftManager`. All methods are called on the main thread.

| Method                         | Description                                                                                             |
| :----------------------------- | :------------------------------------------------------------------------------------------------------ |
| `onReady(clickwrap:)`          | Called when the `Clickwrap` data has been successfully loaded.                                          |
| `onAcceptanceChange(policyId:isAccepted:)` | Called when a single policy's acceptance state changes.                                                 |
| `onAllAcceptedChange(allAccepted:)` | Called when the overall acceptance status of all required policies changes.                             |
| `onAgreementViewed(agreementId:)` | Called when an agreement has been marked as viewed.                                                     |
| `onSubmitSuccessful(submissionPublicId:)` | Called after consent has been successfully submitted to the API.                                        |
| `onError(error:)`              | Called when any error occurs within the utility.                                                        |
| `onPolicyReAcceptanceStatus(result:)` | Called with the result of a `checkForPolicyReAcceptance` call.                                          |

---

## Architecture Overview

The utility follows a clean, unidirectional data flow, ensuring a predictable and maintainable state management lifecycle.

```mermaid
sequenceDiagram
    participant User
    box Host App
        participant HostAppUI as Host App UI (View)
        participant HostAppLogic as Host App Logic (ViewModel)
    end
    box SpotDraftUtility
        participant Manager as SpotDraftManager
        participant Service
        participant Repository
    end
    participant API as SpotDraft API

    Note over User, API: Phase 1: Initialization & Loading
    HostAppLogic->>Manager: initialize(config)
    HostAppLogic->>Manager: setClickwrapListener(self)
    User->>HostAppUI: Navigates to screen
    HostAppUI->>HostAppLogic: onAppear -> loadClickwrap()
    HostAppLogic->>Manager: loadClickwrap()
    Manager->>Service: loadClickwrap()
    Service->>Repository: fetchClickwrapData()
    Repository->>API: GET /clickwrap/{id}
    API-->>Repository: Returns Clickwrap JSON
    Repository-->>Service: Returns mapped Clickwrap model
    Service-->>Manager: Returns Clickwrap model
    Manager->>HostAppLogic: onReady(clickwrap)
    HostAppLogic->>HostAppUI: Updates UI with policies

    Note over User, API: Phase 2: User Interaction
    User->>HostAppUI: Taps a policy checkbox
    HostAppUI->>HostAppLogic: togglePolicy(policyId)
    HostAppLogic->>Manager: togglePolicyAcceptance(policyId)
    Manager->>Service: Updates policy state
    Manager->>HostAppLogic: onAcceptanceChange(...)
    Manager->>HostAppLogic: onAllAcceptedChange(...)
    HostAppLogic->>HostAppUI: Updates checkbox and submit button state

    Note over User, API: Phase 3: Consent Submission
    User->>HostAppUI: Taps 'Submit' button
    HostAppUI->>HostAppLogic: submitConsent(userIdentifier)
    HostAppLogic->>Manager: submitAcceptance(userIdentifier)
    alt Submission Succeeded
        Manager->>Service: submitAcceptance(...)
        Service->>Repository: POST /execute with consent data
        Repository-->>API: Returns Success (200 OK)
        API-->>Repository: Returns submissionPublicId
        Repository-->>Service: Returns submissionPublicId
        Service-->>Manager: Returns submissionPublicId
        Manager->>HostAppLogic: onSubmitSuccessful(submissionPublicId)
        HostAppLogic->>HostAppUI: Navigates to next screen
    else Submission Failed
        Manager->>Service: submitAcceptance(...)
        Service->>Repository: Throws ClickwrapError
        Manager->>HostAppLogic: onError(error)
        HostAppLogic->>HostAppUI: Displays error message
    end
```

---

## Error Handling and Edge Cases

Proper error handling is crucial for a good user experience. The SDK provides a typed `ClickwrapError` enum to make this easy.

| Error                         | When It Occurs                                       | How to Handle                                                                                             |
| :---------------------------- | :--------------------------------------------------- | :-------------------------------------------------------------------------------------------------------- |
| `notInitialized`              | Calling an SDK method before `initialize()`.         | Ensure `initialize()` is called successfully at app launch. This is a programmer error.                   |
| `networkUnavailable`          | The device has no internet connection.               | Display a "No Internet" message to the user and provide a "Retry" button that calls `loadClickwrap()` again. |
| `apiError`                    | The SpotDraft API returned an error (e.g., 404, 500). | Log the error for debugging. If it's a 404, your `clickwrapId` is likely wrong. Otherwise, show a generic error. |
| `policiesNotAccepted`         | Calling `submitAcceptance()` before all required policies are accepted. | This should be prevented by disabling the submit button. Use the `onAllAcceptedChange` listener for this. |
| `decodingError` / `invalidResponse` | The data from the API was malformed.             | This usually indicates an issue with the SDK or API. Log the error and show a generic failure message.      |

---

## Best Practices

-   **Initialize Once**: Call `SpotDraftManager.initialize()` only once when your application starts. Your `App`'s `init()` is the perfect place.
-   **Use a Stable `userIdentifier`**: When calling `submitAcceptance` or `checkForPolicyReAcceptance`, use a persistent and unique identifier for the user, such as their email address or a database UUID. Avoid using temporary or changing values.
-   **Centralize Logic in a ViewModel**: Do not call the SDK directly from your SwiftUI `View`. Use a `ViewModel` to manage state, conform to `ClickwrapListener`, and handle all interactions with the `SpotDraftManager`.
-   **Provide Clear Feedback**: Always show loading indicators (`ProgressView`) during network operations and display clear error messages to the user when something goes wrong.
-   **Secure Your Configuration**: Avoid hardcoding your `clickwrapId` directly in your source code. Use a secure method like a `.xcconfig` file or an obfuscation tool to store sensitive credentials.

---

## Troubleshooting & FAQ

| Question / Issue                                    | Suggested Solution                                                                                                                                                                                                                                                         |
| :-------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`onReady` callback is never fired.**              | 1. Set `enableLogging: true` in `ClickwrapConfig` and check the Xcode console for errors.<br>2. Verify your `clickwrapId` and `baseURL` are correct.<br>3. Check the device's network connectivity.<br>4. Ensure your `domain` is whitelisted in your SpotDraft dashboard. |
| **`ClickwrapError.policiesNotAccepted` on submit.**  | This error means `submitAcceptance()` was called before all required policies were accepted. Use the `onAllAcceptedChange` callback to dynamically enable/disable your submit button.                                                              |
| **`ClickwrapError.apiError` (e.g., 404 Not Found).** | This is almost always caused by an incorrect `clickwrapId`. Double-check the ID in your SpotDraft dashboard.                                                                                                                                                      |
| **Links in policy text are not tappable.**          | The `policy.content` is HTML. You must render it in a view that supports attributed strings, like a `UITextView`. The demo app contains a `HTMLStringView` helper for this exact purpose.                                                                          |

---

## Demo Tour

A complete walkthrough of the SpotDraft Clickwrap SDK demo app, showcasing the full consent lifecycle — from initial registration to post-login policy re-acceptance.

<table>
<tr>

<!-- Left Column: GIF -->
<td width="50%" align="center" valign="top">
  <img 
    src="https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/blob/refactor/ReadmeAssets/video_sample_app_working_flow.gif?raw=true" 
    alt="SpotDraft Clickwrap iOS SDK Demo" 
    width="90%" 
    style="border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" 
  />
</td>

<!-- Right Column: App Flow Content -->
<td width="50%" valign="top" style="padding-left: 20px;">

### 🧭 Application Flow

#### 1. Register Screen — New User Onboarding
- **Show Policies:** Displays required agreements (Terms of Service, Privacy Policy) as interactive checkboxes.  
- **Accept & Submit:** "Sign Up" enabled only after consent; recorded using the user’s email.  
- **Test Configurations:** Config Panel allows switching `clickwrapId` and testing different policy setups instantly.

#### 2. Login Screen — Authentication
- **Enter Credentials:** Email and password login.  
- **Navigate to Home:** Successful login redirects to Home Screen.

#### 3. Home Screen — Policy Re-Acceptance
- **Check for Updates:** Automatically verifies if the user must accept updated policies.  
- **Handle Results:**  
  - No updates → user continues normally.  
  - Updates available → dialog prompts acceptance before proceeding.

</td>
</tr>
</table>


### How to Run the Demo

1.  Clone this repository.
2.  Open `ClickwrapDemoApp.xcodeproj` in Xcode.
3.  Select the `ClickwrapDemoApp` scheme and a simulator.
4.  **Build and Run (Cmd+R)**.

---

## Video Guide

For a complete walkthrough of the implementation process, from setting up your project to a fully working integration, please watch our video guide.

**(Your video link here)**

---

## Roadmap

*   Improved response formatting for easier debugging.
*   Comprehensive error handling with detailed categorization.
*   More granular error handling for clearer feedback and recovery paths.

---

## Contributing

Contributions are welcome! Please feel free to submit a pull request. For major changes, please open an issue first to discuss what you would like to change.

---

## License

This project is licensed under the MIT License.

---

## Contact & Support

-   For issues with the SDK, please [open a GitHub issue](https://github.com/tequity-tech/spotdraft-ios-clickwrap-impl/issues).
-   For questions about your SpotDraft account, please contact [support@spotdraft.com](mailto:support@spotdraft.com).
