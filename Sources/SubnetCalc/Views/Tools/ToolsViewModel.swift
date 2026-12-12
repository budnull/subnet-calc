// ToolsViewModel.swift
import Foundation
import NetworkCalcKit

@MainActor
class ToolsViewModel: ObservableObject {
    @Published var isScanning = false
    @Published var scanProgress = 0.0
    @Published var pingResults: [PingResult] = []
    @Published var errorMessage: String? = nil
    
    private var scanTask: Task<(), Never>?
    private let maxHosts = 512
    
    struct PingResult: Identifiable, Hashable {
        let id = UUID()
        let ip: IPv4Address
        let hostname: String?
        let timestamp: Date
        var isReachable: Bool
    }
    
    func startScan() async {
        guard !isScanning else { return }
        isScanning = true
        scanProgress = 0
        pingResults = []
        
        scanTask = Task {
            defer { isScanning = false }
            
            // Discover local network first
            guard let localIP = getLocalIP() else {
                await MainActor.run { self.errorMessage = "Unable to detect local network" }
                return
            }
            
            let network = try! IPv4Calculator.calculate(ip: localIP, prefixLength: 24)
            let hosts = Array((network.firstUsableHost...network.lastUsableHost).prefix(maxHosts))
            let total = Double(hosts.count)
            
            for (index, ip) in hosts.enumerated() {
                // Fast ping with timeout
                let semaphore = DispatchSemaphore(value: 0)
                var error: Error?
                var result = false
                
                DispatchQueue.global(qos: .userInitiated).async {
                    do {
                        result = try SubnetTools.ping(host: ip.description, timeout: 300)
                        error = nil
                    } catch {
                        error = error
                    }
                    semaphore.signal()
                }
                
                semaphore.wait()
                
                await MainActor.run {
                    let pingResult = PingResult(
                        ip: ip,
                        hostname: try? DNSResolver.shared.resolve(ip: ip),
                        timestamp: Date(),
                        isReachable: result
                    )
                    pingResults.append(pingResult)
                    scanProgress = Double(index + 1) / total * 100
                    
                    if index + 1 == hosts.count {
                        isScanning = false
                    }
                }
                
                // Respect cancellation
                if Task.isCancelled {
                    break
                }
            }
        }
    }
    
    func cancelScan() {
        scanTask?.cancel()
        isScanning = false
    }
    
    private func getLocalIP() -> IPv4Address? {
        // Simple detection via ifconfig
        let ifconfig = try? shell("ifconfig | grep "inet " | grep -v "127.0.0.1" | head -1")
        return ifconfig.flatMap { try? IPv4Address(string: $0) }
    }
    
    // Copy to clipboard
    func copyToClipboard(ip: IPv4Address) {
        let pasteboard = NSPasteboard.general
        pasteboard.setString(ip.description, forType: .string)
    }
}
