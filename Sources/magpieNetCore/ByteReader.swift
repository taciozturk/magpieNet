//
//  ByteReader.swift
//  magpieNet
//
//  Created by Taci Öztürk on 3.12.2026.
//

public enum ByteReaderError: Error, Equatable {
    case outOfBounds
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
