//
//  SubnetOverlapDetectorTests.swift
//  NetworkCalcKitTests
//

import XCTest
@testable import NetworkCalcKit

final class SubnetOverlapDetectorTests: XCTestCase {

    private func net(_ ip: String, _ prefix: Int) throws -> (IPv4Address, Int) {
        (try IPv4Address(string: ip), prefix)
    }

    func testDuplicateNetworks() throws {
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("192.168.1.0", 24),
            try net("192.168.1.0", 24)
        ])
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results[0].relation, .duplicate)
        XCTAssertTrue(results[0].isConflict)
    }

    func testContainsAndContained() throws {
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("192.168.0.0", 16),
            try net("192.168.1.0", 24)
        ])
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results[0].relation, .contains)

        let reversed = try SubnetOverlapDetector.analyze(networks: [
            try net("192.168.1.0", 24),
            try net("192.168.0.0", 16)
        ])
        XCTAssertEqual(reversed.count, 1)
        XCTAssertEqual(reversed[0].relation, .contained)
    }

    func testHostBitsAreNormalizedBeforeComparison() throws {
        // Host bits set in the first network: normalized to 192.168.1.0/24.
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("192.168.1.200", 24),
            try net("192.168.1.0", 24)
        ])
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results[0].relation, .duplicate)
        XCTAssertEqual(results[0].networkA, "192.168.1.0/24")
    }

    func testAdjacentNetworks() throws {
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("192.168.0.0", 25),
            try net("192.168.0.128", 25)
        ])
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results[0].relation, .adjacent)
        XCTAssertFalse(results[0].isConflict)
    }

    func testDisjointNetworksAreNotReported() throws {
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("10.0.0.0", 24),
            try net("192.168.1.0", 24)
        ])
        XCTAssertTrue(results.isEmpty)
    }

    func testMultipleNetworksFindAllConflicts() throws {
        let results = try SubnetOverlapDetector.analyze(networks: [
            try net("10.0.0.0", 8),
            try net("10.1.0.0", 16),
            try net("10.1.2.0", 24),
            try net("172.16.0.0", 12)
        ])
        // 3 overlapping pairs among the three 10.x networks.
        XCTAssertEqual(results.count, 3)
        XCTAssertTrue(results.allSatisfy { $0.isConflict })
    }

    func testInvalidPrefixThrows() {
        XCTAssertThrowsError(try SubnetOverlapDetector.analyze(networks: [
            (IPv4Address(10, 0, 0, 0), 33)
        ]))
    }
}