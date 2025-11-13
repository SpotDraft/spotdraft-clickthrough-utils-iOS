import SwiftUI
import WebKit

// MARK: - WebViewScreen

/// A SwiftUI view that displays a web page within a modal sheet. It includes a loading indicator
/// and a dismiss button to close the view. This component is used for displaying external
/// web content, such as policy documents or terms of service.
struct WebViewScreen: View {
    // MARK: - Properties
    
    @State var url: String
    @State private var isLoading = true
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            // Header with a dismiss button
            HStack {
                Spacer()
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: Strings.xmark)
                        .foregroundColor(.black)
                        .padding()
                        .contentShape(Rectangle())
                }
            }
            
            // WebView with a loading indicator
            ZStack {
                WebView(url: $url, isLoading: $isLoading)
                
                if isLoading {
                    ProgressView()
                }
            }
        }
    }
}

// MARK: - WebView

/// A `UIViewRepresentable` that wraps a `WKWebView` to display web content in SwiftUI.
/// It handles the loading of a URL and communicates the loading state back to the parent view.
struct WebView: UIViewRepresentable {
    // MARK: - Properties
    
    @Binding var url: String
    @Binding var isLoading: Bool
    
    // MARK: - UIViewRepresentable
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        
        // Load the URL, with error handling for invalid URLs
        guard let url = URL(string: url) else {
            // Handle invalid URL gracefully
            print("Invalid URL: \(self.url)")
            return webView
        }
        
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        // The view is not updated after the initial load
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Coordinator
    
    /// The coordinator for the `WebView`, responsible for handling `WKNavigationDelegate` callbacks.
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        /// Called when the web view finishes loading a page.
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
        
        /// Called when an error occurs during navigation.
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            // Optionally, handle the error more gracefully (e.g., show an error message)
            print("WebView failed to load: \(error.localizedDescription)")
        }
        
        /// Called when an error occurs during the initial loading of a page.
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            // Optionally, handle the error more gracefully
            print("WebView failed provisional navigation: \(error.localizedDescription)")
        }
    }
}