import SwiftUI
import NetworkCalcKit

struct NetworkInfoView: View {
    @StateObject private var networkService = NetworkService.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if networkService.isLoading {
                    ProgressView("Loading network information...")
                        .padding()
                } else if let error = networkService.errorMessage {
                    ErrorBanner(message: error)
                } else if networkService.interfaces.isEmpty {
                    VStack(alignment: .center, spacing: 16) {
                        Image(systemName: "wifi.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No network interfaces found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Make sure you have network interfaces available")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                } else {
                    ForEach(networkService.interfaces) { iface in
                        NetworkInterfaceRow(iface: iface)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Network Info")
        .onAppear {
            networkService.refresh()
        }
    }
}

// Nested type from NetworkService for use in SwiftUI views
typealias NetworkInterface = NetworkService.NetworkServiceViewModel.NetworkInterface

struct NetworkInterfaceRow: View {
    let iface: NetworkInterface
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(iface.displayName)
                    .font(.headline)
                Spacer()
                if iface.isActive {
                    Image(systemName: "wifi")
                        .foregroundColor(.green)
                }
            }
            
            HStack {
                Label("IP Address", systemImage: "network")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(iface.ipAddress)
                    .font(.subheadline)
                    .monospaced()
                    .lineLimit(1)
            }
            
            HStack {
                Label("Prefix", systemImage: "number")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("/\(iface.prefixLength)")
                    .font(.subheadline)
                    .monospaced()
            }
            
            HStack {
                Label("Subnet Mask", systemImage: "network")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(iface.subnetMask)
                    .font(.subheadline)
                    .monospaced()
            }
            
            Divider()
                .padding(.vertical, 4)
        }
        .background(Color(.secondary).opacity(0.1))
        .cornerRadius(8)
    }
}