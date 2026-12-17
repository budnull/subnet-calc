import Foundation
import Network

class NetworkService: ObservableObject {
    static let shared = NetworkService()
    
    @Published var interfaces: [NetworkInterface] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {}
    
    func refresh() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await fetchNetworkInterfaces()
                await MainActor.run {
                    self.interfaces = result
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func fetchNetworkInterfaces() async throws -> [NetworkInterface] {
        let interfaces = try NWInterface.getAll()
        var results: [NetworkInterface] = []
        
        for interface in interfaces {
            let name = interface.name
            let displayName = interface.displayName
            
            // Get IP addresses for this interface
            let endpoints = try await NWInterface.endpoints(for: interface)
            
            for endpoint in endpoints {
                if case .hostPort(let host, let port) = endpoint {
                    if let address = try? host.ipv4Address() {
                        let ipString = address.debugDescription
                        let prefixLength = 24 // Default, could be determined from interface
                        let subnet = try? IPv4Calculator.calculate(input: "\(ipString)/\(prefixLength)")
                        
                        let networkInterface = NetworkInterface(
                            name: name,
                            displayName: displayName,
                            ipAddress: ipString,
                            prefixLength: prefixLength,
                            subnetMask: subnet?.subnetMask.description ?? "255.255.255.0",
                            isActive: interface.isUp
                        )
                        results.append(networkInterface)
                    }
                }
            }
        }
        
        return results
    }
}

// Nested type for use in SwiftUI views
struct NetworkServiceViewModel {
    struct NetworkInterface: Identifiable, Hashable {
        let id = UUID()
        let name: String
        let displayName: String
        let ipAddress: String
        let prefixLength: Int
        let subnetMask: String
        let isActive: Bool
    }
}