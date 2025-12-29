//
//  ContentView.swift
//  AdvancedNetworkingDemo
//
//  Created by Sumit Kumar on 17/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NetworkProfilerView(viewModel: NetworkProfilerViewModel())
                .tabItem {
                    Label("Network", systemImage: "antenna.radiowaves.left.and.right")
                }

            WebSocketChatView(viewModel: WebSocketChatViewModel())
                .tabItem {
                    Label("WebSockets", systemImage: "message")
                }
        }
    }
}

#Preview {
    ContentView()
}
