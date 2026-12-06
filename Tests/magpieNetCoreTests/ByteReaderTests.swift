//
//  ByteReaderTests.swift
//  magpieNet
//
//  Created by Taci Öztürk on 4.12.2026.
//

import Testing
@testable import magpieNetCore

struct ByteReaderTests {

    @Test("UInt8")
    func uint8() throws {
        var r = ByteReader([0xAB])
        #expect(try r.readUInt8() == 0xAB)
        #expect(r.isAtEnd)
    }

    @Test("UInt16 little endian")
    func uint16() throws {
        var r = ByteReader([0x34, 0x12])
        #expect(try r.readUInt16() == 0x1234)
    }

    @Test("UInt32 little endian")
    func uint32() throws {
        var r = ByteReader([0x04, 0x03, 0x02, 0x01])
        #expect(try r.readUInt32() == 0x01020304)
    }

    @Test("UInt64 little endian")
    func uint64() throws {
        var r = ByteReader([0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01])
        #expect(try r.readUInt64() == 0x0102030405060708)
    }

    @Test("Signed integers decode two's complement")
    func signed() throws {
        var r = ByteReader([0xFF, 0xFE, 0xFF, 0xFD, 0xFF, 0xFF, 0xFF])
        #expect(try r.readInt8() == -1)
        #expect(try r.readInt16() == -2)
        #expect(try r.readInt32() == -3)
    }

    @Test("Int64 minimum")
    func int64Min() throws {
        var r = ByteReader([0, 0, 0, 0, 0, 0, 0, 0x80])
        #expect(try r.readInt64() == .min)
    }

    @Test("Bool: zero is false, anything else is true")
    func bool() throws {
        var r = ByteReader([0, 1, 2, 255])
        #expect(try r.readBool() == false)
        #expect(try r.readBool() == true)
        #expect(try r.readBool() == true)
        #expect(try r.readBool() == true)
    }

    @Test("Sequential reads track position and remaining")
    func sequence() throws {
        var r = ByteReader([1, 2, 0, 0, 0, 3])
        #expect(r.remaining == 6)
        #expect(try r.readUInt8() == 1)
        #expect(r.position == 1)
        #expect(try r.readUInt32() == 2)
        #expect(try r.readUInt8() == 3)
        #expect(r.remaining == 0)
        #expect(r.isAtEnd)
    }

    @Test("Reading from empty input throws")
    func empty() {
        var r = ByteReader([])
        #expect(throws: ByteReaderError.outOfBounds) {
            try r.readUInt8()
        }
    }

    @Test("Truncated read throws for every width")
    func truncated() {
        var r16 = ByteReader([1])
        #expect(throws: ByteReaderError.outOfBounds) {
            try r16.readUInt16()
        }

        var r32 = ByteReader([1, 2, 3])
        #expect(throws: ByteReaderError.outOfBounds) {
            try r32.readUInt32()
        }

        var r64 = ByteReader([1, 2, 3, 4, 5, 6, 7])
        #expect(throws: ByteReaderError.outOfBounds) {
            try r64.readUInt64()
        }
    }

    @Test("A failed read does not move the cursor")
    func failedReadKeepsPosition() throws {
        var r = ByteReader([1, 2, 3])
        _ = try r.readUInt8()

        #expect(throws: ByteReaderError.outOfBounds) {
            try r.readUInt32()
        }
        #expect(r.position == 1)
        #expect(try r.readUInt8() == 2)
    }

    @Test("Reading past the end after consuming everything throws")
    func pastEnd() throws {
        var r = ByteReader([7])
        _ = try r.readUInt8()

        #expect(throws: ByteReaderError.outOfBounds) {
            try r.readUInt8()
        }
    }

    @Test("Writer output is read back identically")
    func roundTrip() throws {
        var w = ByteWriter()
        w.writeUInt8(200)
        w.writeInt16(-1234)
        w.writeUInt32(0xDEADBEEF)
        w.writeInt64(.min)
        w.writeBool(true)

        var r = ByteReader(w.bytes)
        #expect(try r.readUInt8() == 200)
        #expect(try r.readInt16() == -1234)
        #expect(try r.readUInt32() == 0xDEADBEEF)
        #expect(try r.readInt64() == .min)
        #expect(try r.readBool() == true)
        #expect(r.isAtEnd)
    }

    @Test(arguments: [0, 1, 127, 128, 16_383, 16_384, UInt64(UInt32.max), .max] as [UInt64])
    func unsignedRoundTrip(value: UInt64) throws {
        var writer = ByteWriter()
        writer.writeVarUInt(value)
        var reader = ByteReader(writer.bytes)
        #expect(try reader.readVarUInt() == value)
    }

    @Test(arguments: [0, -1, 1, -64, 64, .min, .max] as [Int64])
    func signedRoundTrip(value: Int64) throws {
        var writer = ByteWriter()
        writer.writeVarInt(value)
        var reader = ByteReader(writer.bytes)
        #expect(try reader.readVarInt() == value)
    }

    @Test(arguments: [
        [0x80, 0x00],                                   // overlong zero
        [0xFF, 0x00],                                   // overlong 127
        Array(repeating: 0xFF, count: 9) + [0x02],      // exceeds 64 bits
        Array(repeating: 0x80, count: 10) + [0x00],     // 11 bytes
        [],                                             // empty
        [0x80],                                         // truncated
    ] as [[UInt8]])
    func rejectsBadInput(bytes: [UInt8]) {
        var reader = ByteReader(bytes)
        #expect(throws: (any Error).self) { try reader.readVarUInt() }
    }
}
