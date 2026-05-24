import SwiftUI

struct ChatPage: View {

    var body: some View {

        VStack(spacing: 20) {

            Spacer()

            Image(systemName: "message.fill")
                .font(.system(size: 80))

            Text("Chat Page")
                .font(.largeTitle)
                .fontWeight(.bold)

            Spacer()
        }
        .foregroundColor(.primary)
        .background(.background)
    }
}

#Preview {
    ChatPage()
}