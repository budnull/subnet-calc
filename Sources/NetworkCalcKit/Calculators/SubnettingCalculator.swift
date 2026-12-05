// Calculators/SubnettingCalculator.swift
// NetworkCalcKit

import Foundation

public struct SubnettingCalculator: Sendable {
    
    /// Divide a network into N equal subnets
    public static func divideEqually(network: IPv4Address, prefixLength: Int, numberOfSubnets: Int) throws -> [SubnetAllocation] {
        guard (0...32).contains(prefixLength) else {
            throw NetworkError.invalidCIDRPrefix(prefixLength)
        }
        guard numberOfSubnets > 0 else { throw NetworkError.invalidInput("Number of subnets must be > 0") }
        
        // Normalize the parent network first: if the caller passes a host address
        // (e.g. 192.168.1.200/24), the generated subnets must stay inside the
        // 192.168.1.0/24 block instead of spilling past its boundary.
        let parent = try IPv4Calculator.calculate(ip: network, prefixLength: prefixLength)
        let baseRaw = parent.networkAddress.rawValue
        
        let additionalBits = bitsNeeded(for: numberOfSubnets)
        let newPrefix = prefixLength + additionalBits
        
        guard newPrefix <= 32 else {
            throw NetworkError.subnetsExceedSpace(requested: numberOfSubnets, maxPossible: 1 << (32 - prefixLength))
        }
        
        let actualSubnets = 1 << additionalBits
        let subnetSize = UInt64(1) << (32 - newPrefix)
        var allocations: [SubnetAllocation] = []
        
        for i in 0..<actualSubnets {
            let offset = UInt64(i) * subnetSize
            let netRaw = baseRaw + UInt32(offset)
            let ip = IPv4Address(rawValue: netRaw)
            let result = try IPv4Calculator.calculate(ip: ip, prefixLength: newPrefix)
            
            let alloc = SubnetAllocation(
                name: "Subnet \(i + 1)",
                networkAddress: result.networkAddress,
                broadcastAddress: result.broadcastAddress,
                prefixLength: result.prefixLength,
                subnetMask: result.subnetMask,
                firstUsableHost: result.firstUsableHost,
                lastUsableHost: result.lastUsableHost,
                totalAddresses: result.totalAddresses,
                usableHosts: result.usableHosts,
                requestedHosts: nil
            )
            allocations.append(alloc)
            
            // Return exactly the requested number of subnets, even when the
            // parent block could host a larger power-of-two split.
            if i + 1 == numberOfSubnets { break }
        }
        
        return allocations
    }
    
    /// VLSM allocation: allocate subnets for varying host requirements
    public static func divideVLSM(network: IPv4Address, prefixLength: Int, requirements: [(name: String, hosts: Int)]) throws -> [SubnetAllocation] {
        guard (0...32).contains(prefixLength) else {
            throw NetworkError.invalidCIDRPrefix(prefixLength)
        }
        
        // Normalize the parent network so allocations always start at the
        // network address and never leave the requested block.
        let parent = try IPv4Calculator.calculate(ip: network, prefixLength: prefixLength)
        let sortedReqs = requirements.sorted { $0.hosts > $1.hosts }
        var allocations: [SubnetAllocation] = []
        var currentRaw = UInt64(parent.networkAddress.rawValue)
        let maxRaw = UInt64(parent.broadcastAddress.rawValue)
        
        for req in sortedReqs {
            guard req.hosts > 0 else {
                throw NetworkError.invalidHostCount(name: req.name, hosts: req.hosts)
            }
            
            // Add network + broadcast addresses, guarding against Int overflow.
            let (neededSize, overflow) = req.hosts.addingReportingOverflow(2)
            guard !overflow else {
                throw NetworkError.invalidHostCount(name: req.name, hosts: req.hosts)
            }
            
            let additionalBits = bitsNeeded(for: neededSize)
            let prefix = 32 - additionalBits
            
            guard prefix >= prefixLength else {
                throw NetworkError.invalidInput("Cannot satisfy requirement: \(req.name)")
            }
            
            let size = UInt64(1) << additionalBits
            
            if currentRaw % size != 0 {
                currentRaw = ((currentRaw / size) + 1) * size
            }
            
            let endRaw = currentRaw + size - 1
            if endRaw > maxRaw {
                throw NetworkError.subnetsExceedSpace(requested: req.hosts, maxPossible: 0)
            }
            
            let ip = IPv4Address(rawValue: UInt32(currentRaw))
            let result = try IPv4Calculator.calculate(ip: ip, prefixLength: prefix)
            
            let alloc = SubnetAllocation(
                name: req.name,
                networkAddress: result.networkAddress,
                broadcastAddress: result.broadcastAddress,
                prefixLength: result.prefixLength,
                subnetMask: result.subnetMask,
                firstUsableHost: result.firstUsableHost,
                lastUsableHost: result.lastUsableHost,
                totalAddresses: result.totalAddresses,
                usableHosts: result.usableHosts,
                requestedHosts: req.hosts
            )
            allocations.append(alloc)
            
            // Move past the allocated block. Working in UInt64 avoids the
            // UInt32 overflow that occurred when the last block ended at 255.255.255.255.
            currentRaw = endRaw + 1
        }
        
        return allocations
    }
    
    /// Number of bits needed to represent `count` distinct values (ceil(log2(count))).
    private static func bitsNeeded(for count: Int) -> Int {
        guard count > 1 else { return 0 }
        return Int.bitWidth - (count - 1).leadingZeroBitCount
    }
}
