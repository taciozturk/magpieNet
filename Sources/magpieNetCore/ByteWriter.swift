//
//  ByteWriter.swift.swift
//  magpieNet
//
//  Created by Taci Öztürk on 3.12.2026.
//

public struct ByteWriter {
    public private(set) var bytes: [UInt8] = []

    public var count: Int {
        bytes.count
    }

    public init(capacity: Int = 0) {
        bytes.reserveCapacity(capacity)
    }

    public mutating func reset() {
        bytes.removeAll(keepingCapacity: true)
    }

    public mutating func writeUInt8(_ value: UInt8) {
        write(value)
    }

    public mutating func writeUInt16(_ value: UInt16) {
        write(value)
    }

    public mutating func writeUInt32(_ value: UInt32) {
        write(value)
    }

    public mutating func writeUInt64(_ value: UInt64) {
        write(value)
    }

    public mutating func writeInt8(_ value: Int8) {
        write(value)
    }

    public mutating func writeInt16(_ value: Int16) {
        write(value)
    }

    public mutating func writeInt32(_ value: Int32) {
        write(value)
    }

    public mutating func writeInt64(_ value: Int64) {
        write(value)
    }

    public mutating func writeBool(_ value: Bool) {
        writeInt8(value ? 1 : 0)
    }

    public mutating func writeVarUInt(_ value: UInt64) {
        var rest = value
        // 0x80 = 0b10000000
        // we split the value into 7 bit chuncks as per LEB128 encoding
        // UInt8(truncatingIfNeeded: rest) keeps the lowest 8 bits and drops the rest.
        // "| 0x80" oring to add 1 to the 8th bit
        // rest >>= 7 right shifts and removes the first added chunk.
        // remaining is below 128 so its top bit is 0 meaning last chunck
        while rest >= 0x80 {
			writeUInt8(UInt8(truncatingIfNeeded: rest) | 0x80)
            rest >>= 7
        }
        writeUInt8(UInt8(rest))
    }

    // little endian for ease of compatibility reasons
    private mutating func write<T: FixedWidthInteger>(_ value: T) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { v in
            bytes.append(contentsOf: v)
        }
    }
}
