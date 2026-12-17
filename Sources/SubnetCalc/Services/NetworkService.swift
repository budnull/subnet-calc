import Foundation
import Combine
import Darwin
import NetworkCalcKit

struct NetworkInterfaceInfo: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let displayName: String
    let ipAddress: String
    let prefixLength: Int
    let subnetMask: String
    let isActive: Bool
}

final class NetworkService: ObservableObject {
    static let shared = NetworkService()
    
    @Published var interfaces: [NetworkInterfaceInfo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {}
    
    func refresh() {
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Self.readInterfaces()
            DispatchQueue.main.async {
                self.interfaces = result
                self.isLoading = false
            }
        }
    }
    
    private static func readInterfaces() -> [NetworkInterfaceInfo] {
        var results: [NetworkInterfaceInfo] = []
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            return results
        }
        defer { freeifaddrs(ifaddr) }
        
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let flags = Int32(ptr.pointee.ifa_flags)
            guard let sockaddr = ptr.pointee.ifa_addr else { continue }
            guard sockaddr.pointee.sa_family == UInt8(AF_INET) else { continue }
            
            let isUp = (flags & IFF_UP) != 0
            let isLoopback = (flags & IFF_LOOPBACK) != 0
            let name = String(cString: ptr.pointee.ifa_name)
            
            var hostBuffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            guard getnameinfo(sockaddr,
                              socklen_t(sockaddr.pointee.sa_len),
                              &hostBuffer,
                              socklen_t(hostBuffer.count),
                              nil, 0,
                              NI_NUMERICHOST) == 0 else { continue }
            
            let ipAddress = String(cString: hostBuffer)
            
            var subnetMask = "255.255.255.255"
            var prefixLength = 32
            
            if let netmask = ptr.pointee.ifa_netmask {
                var maskBuffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(netmask,
                               socklen_t(netmask.pointee.sa_len),
                               &maskBuffer,
                               socklen_t(maskBuffer.count),
                               nil, 0,
                               NI_NUMERICHOST) == 0 {
                    subnetMask = String(cString: maskBuffer)
                    prefixLength = Self.prefixLength(fromMask: subnetMask)
                }
            }
            
            let displayName = isLoopback ? "\(name) (loopback)" : name
            
            results.append(NetworkInterfaceInfo(
                name: name,
                displayName: displayName,
                ipAddress: ipAddress,
                prefixLength: prefixLength,
                subnetMask: subnetMask,
                isActive: isUp
            ))
        }
        
        return results.sorted { $0.name < $1.name }
    }
    
    private static func prefixLength(fromMask mask: String) -> Int {
        mask.split(separator: ".").reduce(0) { count, octet in
            guard let value = UInt8(octet) else { return count }
            return count + value.nonzeroBitCount
        }
    }
}