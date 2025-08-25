import SwiftUI

struct WelcomeView: View {
    let userName: String
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .resizable().scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundColor(.green)
            
            Text("Welcome, \(userName)!")
                .font(.largeTitle.bold())
            Text("Your account has been created successfully.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button(action: onDismiss) {
                Text("Back to Login")
                    .fontWeight(.semibold)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
        .padding()
    }
}
