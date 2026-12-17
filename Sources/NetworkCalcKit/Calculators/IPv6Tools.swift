// Calculators/IPv6Tools.swift
// NetworkCalcKit

import Foundation

public enum IPv6AddressType: String, Sendable {
    case unspecified = "Unspecified"
    case loopback = "Loopback"
    case globalUnicast = "Global Unicast"
    case uniqueLocal = "Unique Local (ULA)"
    case linkLocal = "Link-Local"
    case siteLocal = "Site-Local (deprecated)"
    case multicast = "Multicast"
    case solicitedNodeMulticast = "Solicited-Node Multicast"
    case ipv4Mapped = "IPv4-Mapped"
}

public struct IPv6Tools: Sendable {

    /// Parse a MAC address in common formats (`00:1A:2B:3C:4D:5E`,
    /// `00-1A-2B-3C-4D-5E`, `001A.2B3C.4D5E`, `001A2B3C4D5E`) into 6 bytes.
    public static func parseMAC(_ mac: String) throws -> [UInt8] {
        let cleaned = mac.trimmingCharacters(in: .whitespacesAndNewlines)
            .filter { $0.isHexDigit }
        guard cleaned.count == 12 else {
            throw NetworkError.invalidInput("Invalid MAC address: \(mac)")
        }

        var bytes: [UInt8] = []
        var index = cleaned.startIndex
        for _ in 0..<6 {
            let next = cleaned.index(index, offsetBy: 2)
            let part = String(cleaned[index..<next])
            guard let value = UInt8(part, radix: 16) else {
                throw NetworkError.invalidInput("Invalid MAC address: \(mac)")
            }
            bytes.append(value)
            index = next
        }
        return bytes
    }

    /// Convert a MAC address to the 64-bit EUI-64 interface identifier (4 groups).
    public static func eui64(fromMAC mac: String) throws -> [UInt16] {
        let bytes = try parseMAC(mac)
        // Flip the universal/local bit of the first octet.
        let eui: [UInt8] = [
            bytes[0] ^ 0x02, bytes[1], bytes[2],
            0xFF, 0xFE,
            bytes[3], bytes[4], bytes[5]
        ]
        var groups: [UInt16] = []
        for i in stride(from: 0, to: 8, by: 2) {
            groups.append((UInt16(eui[i]) << 8) | UInt16(eui[i + 1]))
        }
        return groups
    }

    /// EUI-64 interface identifier formatted as four hextets.
    public static func eui64String(fromMAC mac: String) throws -> String {
        try eui64(fromMAC: mac).map { String(format: "%04x", $0) }.joined(separator: ":")
    }

    /// Build the link-local IPv6 address (`fe80::/64` + EUI-64) from a MAC address.
    public static func linkLocalAddress(fromMAC mac: String) throws -> IPv6Address {
        let eui = try eui64(fromMAC: mac)
        return try IPv6Address(groups: [0xFE80, 0, 0, 0, eui[0], eui[1], eui[2], eui[3]])
    }

    /// Classify an IPv6 address (Global Unicast, ULA, link-local, multicast, ...).
    public static func addressTypes(of address: IPv6Address) -> [IPv6AddressType] {
        let g = address.groups

        if g.allSatisfy { $0 == 0 } {
            return [.unspecified]
        }
        if g == [0, 0, 0, 0, 0, 0, 0, 1] {
            return [.loopback]
        }

        var types: [IPv6AddressType] = []

        // ::ffff:0:0/96 IPv4-mapped
        if g[0] == 0, g[1] == 0, g[2] == 0, g[3] == 0, g[4] == 0, g[5] == 0xFFFF {
            types.append(.ipv4Mapped)
        }

        let first = g[0]
        if (first & 0xE000) == 0x2000 { types.append(.globalUnicast) }
        if (first & 0xFE00) == 0xFC00 { types.append(.uniqueLocal) }
        if (first & 0xFFC0) == 0xFE80 { types.append(.linkLocal) }
        if (first & 0xFFC0) == 0xFEC0 { types.append(.siteLocal) }
        if (first & 0xFF00) == 0xFF00 {
            types.append(.multicast)
            // Solicited-node multicast: ff02::1:ff00:0/104
            if g[0] == 0xFF02, g[1] == 0, g[2] == 0, g[3] == 0,
               g[4] == 0, g[5] == 0x0001, (g[6] & 0xFF00) == 0xFF00 {
                types.append(.solicitedNodeMulticast)
            }
        }

        if types.isEmpty {
            types.append(.globalUnicast)
        }
        return types
    }

    /// Reverse DNS lookup name for an IPv6 address (`...ip6.arpa`).
    public static func reverseDNS(_ address: IPv6Address) -> String {
        let nibbles = address.expandedString.replacingOccurrences(of: ":", with: "")
        let reversed = nibbles.reversed().map { String($0) }.joined(separator: ".")
        return "\(reversed).ip6.arpa"
    }

    /// Reverse DNS lookup name for an IPv4 address (`...in-addr.arpa`).
    public static func reverseDNSv4(_ address: IPv4Address) -> String {
        let reversed = address.description
            .split(separator: ".")
            .reversed()
            .joined(separator: ".")
        return "\(reversed).in-addr.arpa"
    }
}