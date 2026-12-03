import Testing
@testable import magpieNetCore

struct ByteWriterTests {

    @Test("UInt8 writes one byte")
    func uint8() {
        var w = ByteWriter()
        w.writeUInt8(0xAB)
        #expect(w.bytes == [0xAB])
    }

    @Test("UInt16 is little endian")
    func uint16() {
        var w = ByteWriter()
        w.writeUInt16(0x1234)
        #expect(w.bytes == [0x34, 0x12])
    }

    @Test("UInt32 is little endian")
    func uint32() {
        var w = ByteWriter()
        w.writeUInt32(0x01020304)
        #expect(w.bytes == [0x04, 0x03, 0x02, 0x01])
    }

    @Test("UInt64 is little endian")
    func uint64() {
        var w = ByteWriter()
        w.writeUInt64(0x0102030405060708)
        #expect(w.bytes == [0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01])
    }

    @Test("Maximum and minimum values")
    func extremes() {
        var w = ByteWriter()
        w.writeUInt32(.max)
        w.writeUInt16(0)
        #expect(w.bytes == [0xFF, 0xFF, 0xFF, 0xFF, 0x00, 0x00])
    }

    @Test("Signed integers use two's complement")
    func signed() {
        var w = ByteWriter()
        w.writeInt8(-1)
        w.writeInt16(-2)
        w.writeInt32(-3)
        #expect(w.bytes == [0xFF, 0xFE, 0xFF, 0xFD, 0xFF, 0xFF, 0xFF])
    }

    @Test("Int64 minimum")
    func int64Min() {
        var w = ByteWriter()
        w.writeInt64(.min)
        #expect(w.bytes == [0, 0, 0, 0, 0, 0, 0, 0x80])
    }

    @Test("Bool is one byte")
    func bool() {
        var w = ByteWriter()
        w.writeBool(true)
        w.writeBool(false)
        #expect(w.bytes == [1, 0])
    }

    @Test("Writes keep their order and have no padding")
    func noPadding() {
        var w = ByteWriter()
        w.writeUInt8(1)
        w.writeUInt32(2)
        w.writeUInt8(3)
        #expect(w.count == 6)
        #expect(w.bytes == [1, 2, 0, 0, 0, 3])
    }

    @Test("Reset empties the buffer and it can be reused")
    func reset() {
        var w = ByteWriter(capacity: 64)
        w.writeUInt64(42)
        w.reset()
        #expect(w.count == 0)
        w.writeUInt8(9)
        #expect(w.bytes == [9])
    }
}
