import SwiftUI

struct RecordPage: View {

    var body: some View {

        VStack(spacing: 20) {

            Spacer()

            Image(systemName: "mic.fill")
                .font(.system(size: 80))

            Text("Record Page")
                .font(.largeTitle)
                .fontWeight(.bold)

            Spacer()
        }
        .foregroundColor(.primary)
        .background(.background)
    }
}