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

    // little endian for ease of compatibility reasons
    private mutating func write<T: FixedWidthInteger>(_ value: T) {
        var little = value.littleEndian
        withUnsafeBytes(of: &little) { v in
            bytes.append(contentsOf: v)
        }
    }
}
