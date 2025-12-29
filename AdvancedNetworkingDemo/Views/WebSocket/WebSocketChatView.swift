import SwiftUI

struct WebSocketChatView: View {
    @StateObject var viewModel: WebSocketChatViewModel
    @State private var inputText: String = ""
    @State private var showErrorAlert: Bool = false

    init(viewModel: WebSocketChatViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationView {
            VStack {
                // Endpoint editor
                HStack {
                    TextField("wss://echo.websocket.events", text: $viewModel.endpointString)
                        .textFieldStyle(.roundedBorder)
                        .disableAutocorrection(true)
                        .autocapitalization(.none)
                    Button("Apply") {
                        // no-op; endpointString is read when connect() is tapped
                        // Dismiss keyboard
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
                .padding(.horizontal)

                HStack {
                    Circle()
                        .fill(viewModel.isConnected ? Color.green : (viewModel.isConnecting ? Color.yellow : Color.red))
                        .frame(width: 12, height: 12)
                    Text(viewModel.isConnected ? "Connected" : (viewModel.isConnecting ? "Connecting..." : "Disconnected"))
                    Spacer()
                    if viewModel.isConnected {
                        Button("Disconnect") { viewModel.disconnect() }
                    } else {
                        Button("Connect") { viewModel.connect() }
                    }
                }
                .padding([.horizontal, .top])

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(viewModel.messages) { msg in
                                HStack {
                                    if msg.sender == .user { Spacer() }
                                    VStack(alignment: .leading) {
                                        Text(msg.text)
                                            .padding(8)
                                            .background(msg.sender == .user ? Color.blue.opacity(0.8) : (msg.sender == .bot ? Color.green.opacity(0.3) : Color.gray.opacity(0.2)))
                                            .foregroundColor(msg.sender == .user ? .white : .primary)
                                            .cornerRadius(8)
                                        Text(msg.timestamp.formatted(date: .omitted, time: .shortened))
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    if msg.sender != .user { Spacer() }
                                }
                                .padding(.horizontal)
                                .id(msg.id)
                            }
                        }
                        .padding(.vertical)
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let last = viewModel.messages.last { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }

                HStack {
                    TextField("Message...", text: $inputText)
                        .textFieldStyle(.roundedBorder)
                        .disabled(!viewModel.isConnected || viewModel.isConnecting)
                    Button("Send") {
                        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !text.isEmpty else { return }
                        viewModel.send(text)
                        inputText = ""
                    }
                    .disabled(!viewModel.isConnected || viewModel.isConnecting)
                }
                .padding()
            }
            .navigationTitle("WebSocket Chat")
            .onAppear { /* don't auto-connect */ }
            .onChange(of: viewModel.errorMessage) { _ in
                showErrorAlert = viewModel.errorMessage != nil
            }
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text("Connection Error"), message: Text(viewModel.errorMessage ?? "Unknown error"), dismissButton: .default(Text("OK")) {
                    viewModel.errorMessage = nil
                })
            }
        }
    }
}

#Preview {
    WebSocketChatView(viewModel: WebSocketChatViewModel())
}
