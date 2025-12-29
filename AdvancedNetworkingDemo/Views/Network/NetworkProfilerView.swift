import SwiftUI

// ...existing code...

struct NetworkProfilerView: View {
    @StateObject var viewModel: NetworkProfilerViewModel
    @State private var showingDetail: RemoteUser?

    init(viewModel: NetworkProfilerViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading && viewModel.objects.isEmpty {
                    ProgressView("Loading...")
                } else if !viewModel.objects.isEmpty {
                    List(viewModel.objects) { user in
                        Button {
                            showingDetail = user
                        } label: {
                            HStack(spacing: 12) {
                                if let url = user.photo {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .empty: ProgressView().frame(width:44,height:44)
                                        case .success(let img): img.resizable().scaledToFill().frame(width:44,height:44).clipShape(Circle())
                                        case .failure: Image(systemName: "person.crop.circle.badge.exclamationmark").resizable().frame(width:44,height:44)
                                        @unknown default: EmptyView()
                                        }
                                    }
                                } else {
                                    Image(systemName: "person.crop.circle").resizable().frame(width:44,height:44)
                                }
                                VStack(alignment: .leading) {
                                    Text(user.name).font(.headline)
                                    Text(user.company ?? user.username ?? "")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable { viewModel.refresh() }
                } else if let err = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text("Error")
                            .font(.title2)
                        Text(err)
                            .multilineTextAlignment(.center)
                        Button("Retry") { viewModel.refresh() }
                    }
                    .padding()
                } else {
                    VStack(spacing: 12) {
                        Text("No items")
                        Button("Reload") { viewModel.refresh() }
                    }
                }
            }
            .navigationTitle("Network Profiler")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { viewModel.refresh() }) { Image(systemName: "arrow.clockwise") } } }
            .onAppear { if viewModel.objects.isEmpty { viewModel.refresh() } }
            .sheet(item: $showingDetail) { user in
                NavigationView {
                    VStack(alignment: .leading, spacing: 12) {
                        if let url = user.photo { AsyncImage(url: url) { phase in if let img = try? phase.image { img.resizable().frame(width:120,height:120).clipShape(Circle()) } else { Image(systemName: "person.crop.circle").resizable().frame(width:120,height:120) } } }
                        Text(user.name).font(.title2)
                        Text(user.company ?? "")
                        Text(user.email ?? "")
                        Text(user.address ?? "")
                        Spacer()
                    }
                    .padding()
                    .navigationTitle("Details")
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showingDetail = nil } } }
                }
            }
        }
    }
}

#Preview {
    NetworkProfilerView(viewModel: NetworkProfilerViewModel())
}
