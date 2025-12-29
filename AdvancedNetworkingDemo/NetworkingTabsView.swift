import SwiftUI

struct NetworkingTabsView: View {
    var body: some View {
        TabView {
            NetworkProfilerView(viewModel: NetworkProfilerViewModel())
                .tabItem { Label("Network", systemImage: "antenna.radiowaves.left.and.right") }
            WebSocketChatView(viewModel: WebSocketChatViewModel())
                .tabItem { Label("WebSockets", systemImage: "message") }
        }
    }
}

#Preview {
    NetworkingTabsView()
}
