// The Swift Programming Language
// https://docs.swift.org/swift-book
import CENet

enum ENetRuntime {
    static func initialize() -> Bool { enet_initialize() == 0 }
    static func shutdown() { enet_deinitialize() }
}
