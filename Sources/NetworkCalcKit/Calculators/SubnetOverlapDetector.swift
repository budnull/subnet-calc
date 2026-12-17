// Calculators/SubnetOverlapDetector.swift
// NetworkCalcKit

import Foundation

public enum SubnetRelation: String, Sendable {
    case duplicate = "Duplicate"
    case contains = "Contains"
    case contained = "Contained"
    case overlap = "Overlap"
    case adjacent = "Adjacent"
    case disjoint = "Disjoint"
}

public struct SubnetOverlap: Identifiable, Sendable {
    public let id: UUID
    public let networkA: String
    public let networkB: String
    public let relation: SubnetRelation

    public init(networkA: String, networkB: String, relation: SubnetRelation, id: UUID = UUID()) {
        self.id = id
        self.networkA = networkA
        self.networkB = networkB
        self.relation = relation
    }

    public var isConflict: Bool {
        relation != .adjacent
    }
}

public struct SubnetOverlapDetector: Sendable {

    /// Analyze a list of CIDR networks and report non-disjoint relationships.
    ///
    /// Inputs are normalized (host bits cleared) before comparison. Pairs that
    /// do not overlap or touch are omitted from the result. `contains` and
    /// `contained` are expressed from the perspective of the first network.
    public static func analyze(networks: [(IPv4Address, Int)]) throws -> [SubnetOverlap] {
        struct Block {
            let network: UInt64
            let broadcast: UInt64
            let prefix: Int
            let label: String
        }

        var blocks: [Block] = []
        for (ip, prefix) in networks {
            guard (0...32).contains(prefix) else {
                throw NetworkError.invalidCIDRPrefix(prefix)
            }
            let res = try IPv4Calculator.calculate(ip: ip, prefixLength: prefix)
            blocks.append(Block(
                network: UInt64(res.networkAddress.rawValue),
                broadcast: UInt64(res.broadcastAddress.rawValue),
                prefix: prefix,
                label: "\(res.networkAddress.description)/\(prefix)"
            ))
        }

        var results: [SubnetOverlap] = []
        guard blocks.count > 1 else { return results }

        for i in 0..<blocks.count {
            for j in (i + 1)..<blocks.count {
                let a = blocks[i]
                let b = blocks[j]
                let relation = relationBetween(a.network, a.broadcast, b.network, b.broadcast)
                if relation != .disjoint {
                    results.append(SubnetOverlap(
                        networkA: a.label,
                        networkB: b.label,
                        relation: relation
                    ))
                }
            }
        }
        return results
    }

    private static func relationBetween(
        _ aStart: UInt64, _ aEnd: UInt64,
        _ bStart: UInt64, _ bEnd: UInt64
    ) -> SubnetRelation {
        let overlaps = aStart <= bEnd && bStart <= aEnd
        if overlaps {
            if aStart == bStart && aEnd == bEnd {
                return .duplicate
            }
            if aStart < bStart && aEnd >= bEnd {
                return .contains
            }
            if bStart < aStart && bEnd >= aEnd {
                return .contained
            }
            return .overlap
        }

        // Adjacent blocks touch with no gap and do not overlap.
        if aEnd + 1 == bStart || bEnd + 1 == aStart {
            return .adjacent
        }
        return .disjoint
    }
}