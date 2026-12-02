//
//  ENetTests.swift
//  magpieNet
//
//  Created by Taci Öztürk on 2.12.2026.
//

import Testing
@testable import magpieNetCore


struct ENetTests {
    @Test("ENet initializes and shuts down")
    func lifecycle() {
        #expect(ENetRuntime.initialize())
        ENetRuntime.shutdown()
    }
}
