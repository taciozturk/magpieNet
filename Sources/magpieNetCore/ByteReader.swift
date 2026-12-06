//
//  ByteReader.swift
//  magpieNet
//
//  Created by Taci Öztürk on 3.12.2026.
//

public enum ByteReaderError: Error, Equatable {
    case outOfBounds
}

enum VarintError: Error, Equatable {
    case overlong
    case overflow
    case outOfRange
}

public struct ByteReader {
    private let bytes: [UInt8]
    public private(set) var position: Int = 0

    public init(_ bytes: [UInt8]) {
        self.bytes = bytes
    }

    public var count: Int {
        bytes.count
    }

    public var remaining: Int {
        bytes.count - position
    }

    public var isAtEnd: Bool {
        position == bytes.count
    }

    public mutating func readUInt8() throws -> UInt8 {
        try read()
    }

    public mutating func readUInt16() throws -> UInt16 {
        try read()
    }

    public mutating func readUInt32() throws -> UInt32 {
        try read()
    }

    public mutating func readUInt64() throws -> UInt64 {
        try read()
    }

    public mutating func readInt8() throws -> Int8 {
        try read()
    }

    public mutating func readInt16() throws -> Int16 {
        try read()
    }

    public mutating func readInt32() throws -> Int32 {
        try read()
    }

    public mutating func readInt64() throws -> Int64 {
        try read()
    }

    public mutating func readBool() throws -> Bool {
        try readUInt8() != 0
    }

    mutating func readVarUInt() throws -> UInt64 {
        var copy = self
        var result: UInt64 = 0
        for shift in stride(from: 0, to: 64, by: 7) {
            let byte = try copy.readUInt8()
            if shift == 63 && byte > 1 { throw VarintError.overflow }
            result |= UInt64(byte & 0x7F) << shift
            if byte & 0x80 == 0 {
                if byte == 0 && shift > 0 { throw VarintError.overlong }
                self = copy
                return result
            }
        }
        throw VarintError.overflow
    }

    mutating func readVarUInt(max: UInt64) throws -> UInt64 {
        var copy = self
        let value = try copy.readVarUInt()
        guard value <= max else { throw VarintError.outOfRange }
        self = copy
        return value
    }

    mutating func readVarInt() throws -> Int64 {
        let raw = try readVarUInt()
        return Int64(bitPattern: (raw >> 1) ^ (0 &- (raw & 1)))
    }

    // for each byte index i:
    // - the byte is widened to T
    // - shifted left by 8 * i bits
    // - then OR ed
    // byte 0 is the lowest which is little endian
    // for signed types, truncatingIfNeeded keeps the raw bits
    // so a 0xFF byte in Int8 becomes -1 correctly
    private mutating func read<T: FixedWidthInteger>() throws -> T {
        let size = MemoryLayout<T>.size
        guard remaining >= size else {
            throw ByteReaderError.outOfBounds
        }

        var value: T = 0
        for i in 0..<size {
            value |= T(truncatingIfNeeded: bytes[position + i]) << (8 * i)
        }
        position += size
        return value
    }
}
