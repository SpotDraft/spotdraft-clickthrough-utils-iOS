import SwiftUI

// MARK: - ComponentViews

/// This file provides a collection of reusable SwiftUI views for building user interfaces.
/// It includes button styles, text fields, error messages, and other common UI components
/// to ensure a consistent look and feel throughout the application.

// MARK: - Button Styles

/// A button style for primary actions, featuring a prominent background color,
/// rounded corners, and a bold font. It provides visual feedback when pressed.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(configuration.isPressed ? Color.blue.opacity(0.8) : Color.blue)
            .foregroundColor(.white)
            .font(.system(size: 16, weight: .semibold))
            .cornerRadius(12)
    }
}

/// A button style for secondary actions, typically used for less prominent buttons.
/// It features a simple text label with a standard font.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(Color.blue)
            .font(.system(size: 16))
    }
}

// MARK: - UI Components

/// A view that displays an error message with a distinct background color and an icon.
/// It is used to provide feedback to the user when an error occurs.
struct ErrorMessage: View {
    var message: String

    var body: some View {
        HStack {
            Image(systemName: Strings.exclamationmarkTriangleFill)
                .foregroundColor(.red)
            Text(message)
                .font(.footnote)
                .foregroundColor(.red)
            Spacer()
        }
        .padding()
        .background(Color.red.opacity(0.2))
        .cornerRadius(8)
    }
}

/// A customizable text field for user input. It supports secure text entry and a read-only state.
/// The border color changes to indicate whether the field is empty or contains text.
struct EditTextField: View {
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var readOnly: Bool = false

    var body: some View {
        let borderColor = text.isEmpty ? Color.gray.opacity(0.5) : Color.blue

        Group {
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).stroke(borderColor, lineWidth: 1))
        .disabled(readOnly)
    }
}

/// A card-based view for displaying a custom configuration item.
/// It shows a title and subtitle and indicates whether the item is selected.
/// Tapping the card triggers a callback.
struct CustomConfigItemCard: View {
    var title: String
    var subtitle: String
    var isSelected: Bool
    var onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            HStack {
                VStack(alignment: .leading) {
                    Text(title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: Strings.checkmarkCircleFill)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// A dropdown menu for selecting a cluster. It displays the currently selected one and
/// presents a list of available clusters in a menu.
struct ClusterDropdown: View {
    var clusters: [String]
    @Binding var selectedCluster: String

    var body: some View {
        VStack(alignment: .leading) {
            Text(Strings.cluster)
                .font(.caption)
                .padding(.leading, 16)

            Menu {
                ForEach(clusters, id: \.self) { cluster in
                    Button(action: {
                        selectedCluster = cluster
                    }) {
                        Text(cluster)
                    }
                }
            } label: {
                HStack {
                    Text(selectedCluster)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.gray)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )
            }
            .foregroundColor(.primary)
        }
    }
}

/// A header view for modal sheets, displaying a title, a description, and a dismiss button.
struct SheetHeader: View {
    let title: String
    let description: String
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: Strings.xmarkCircleFill)
                        .foregroundColor(.gray)
                }
            }
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding([.top, .horizontal])
    }
}

/// A view that displays a short message in a "toast" notification style.
/// It appears at the bottom of the screen and fades out after a short duration.
struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.7))
            .foregroundColor(.white)
            .cornerRadius(8)
            .shadow(radius: 5)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
}

/// A placeholder view displayed when there are no saved configurations.
/// It provides a message to the user indicating that the list is empty.
struct EmptyConfigPlaceholder: View {
    var body: some View {
        VStack {
            Text(Strings.noSavedConfigurations)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}