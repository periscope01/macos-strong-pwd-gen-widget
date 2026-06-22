import SwiftUI

@main
struct PwdGenApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.seal.fill")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundColor(.green)
                Text("Widget Installed Successfully!")
                    .font(.title)
                Text("You can now right-click your Desktop and select 'Edit Widgets' (or open the Notification Center) to add the Password Generator Widget.")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .frame(width: 400, height: 300)
            .background(Color(red: 0.12, green: 0.12, blue: 0.14))
            .foregroundColor(.white)
        }
    }
}
