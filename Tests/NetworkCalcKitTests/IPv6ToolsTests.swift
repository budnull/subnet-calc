//
//  IPv6ToolsTests.swift
//  NetworkCalcKitTests
//

import XCTest
@testable import NetworkCalcKit

final class IPv6ToolsTests: XCTestCase {

    // MARK: - MAC / EUI-64

    func testEUI64_fromColonMAC() throws {
        let groups = try IPv6Tools.eui64(fromMAC: "00:1A:2B:3C:4D:5E")
        XCTAssertEqual(groups, [0x021A, 0x2BFF, 0xFE3C, 0x4D5E])
        XCTAssertEqual(try IPv6Tools.eui64String(fromMAC: "00:1A:2B:3C:4D:5E"), "021a:2bff:fe3c:4d5e")
    }

    func testEUI64_fromDashMAC() throws {
        let groups = try IPv6Tools.eui64(fromMAC: "00-1A-2B-3C-4D-5E")
        XCTAssertEqual(groups, [0x021A, 0x2BFF, 0xFE3C, 0x4D5E])
    }

    func testEUI64_fromPlainMAC() throws {
        let groups = try IPv6Tools.eui64(fromMAC: "001A2B3C4D5E")
        XCTAssertEqual(groups, [0x021A, 0x2BFF, 0xFE3C, 0x4D5E])
    }

    func testEUI64_localBitAlreadySet() throws {
        // First octet 0x02 already has the U/L bit set: XOR flips it off.
        let groups = try IPv6Tools.eui64(fromMAC: "02:00:00:00:00:01")
        XCTAssertEqual(groups, [0x0000, 0x00FF, 0xFE00, 0x0001])
    }

    func testParseMAC_invalid() {
        XCTAssertThrowsError(try IPv6Tools.parseMAC("00:1A:2B:3C:4D"))
        XCTAssertThrowsError(try IPv6Tools.parseMAC("ZZ:1A:2B:3C:4D:5E"))
    }

    // MARK: - Link-local

    func testLinkLocalAddress_fromMAC() throws {
        let addr = try IPv6Tools.linkLocalAddress(fromMAC: "00:1A:2B:3C:4D:5E")
        XCTAssertEqual(addr.groups, [0xFE80, 0, 0, 0, 0x021A, 0x2BFF, 0xFE3C, 0x4D5E])
        XCTAssertEqual(addr.compressedString, "fe80::21a:2bff:fe3c:4d5e")
    }

    // MARK: - Address classification

    func testAddressTypes() throws {
        XCTAssertEqual(IPv6Tools.addressTypes(of: try IPv6Address(string: "2001:db8::1")), [.globalUnicast])
        XCTAssertEqual(IPv6Tools.addressTypes(of: try IPv6Address(string: "fd00::1")), [.uniqueLocal])
        XCTAssertEqual(IPv6Tools.addressTypes(of: try IPv6Address(string: "fe80::1")), [.linkLocal])
        XCTAssertEqual(IPv6Tools.addressTypes(of: try IPv6Address(string: "::1")), [.loopback])
        XCTAssertEqual(IPv6Tools.addressTypes(of: try IPv6Address(string: "::")), [.unspecified])
        XCTAssertTrue(IPv6Tools.addressTypes(of: try IPv6Address(string: "ff02::1")).contains(.multicast))
        XCTAssertTrue(IPv6Tools.addressTypes(of: try IPv6Address(string: "ff02::1:ff00:1")).contains(.solicitedNodeMulticast))
        XCTAssertTrue(IPv6Tools.addressTypes(of: try IPv6Address(string: "::ffff:c000:201")).contains(.ipv4Mapped))
    }

    // MARK: - Reverse DNS

    func testReverseDNSv6() throws {
        let addr = try IPv6Address(string: "2001:db8::1")
        XCTAssertEqual(
            IPv6Tools.reverseDNS(addr),
            "1.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.0.8.b.d.0.1.0.0.2.ip6.arpa"
        )
    }

    func testReverseDNSv4() {
        XCTAssertEqual(
            IPv6Tools.reverseDNSv4(IPv4Address(192, 168, 1, 10)),
            "10.1.168.192.in-addr.arpa"
        )
    }
}