import SwiftUI

struct AboutPage: View {

    var body: some View {

        ZStack {

            VStack(spacing: 20) {

                Spacer()

                Text("About Page")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Welcome to Voltis")
                    .foregroundColor(.secondary)

                Spacer()
            }
            .foregroundColor(.primary)
            .padding()
        }
        .background(.background)
        .ignoresSafeArea()
    }
}

#Preview {
    AboutPage()
}
