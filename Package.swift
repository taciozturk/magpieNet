// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let enetSources = [
    "callbacks.c", "compress.c", "host.c", "list.c",
    "packet.c", "peer.c", "protocol.c", "unix.c", "win32.c",
].map { "enet/\($0)" }

let posix: [Platform] = [.macOS, .linux]

let concurrency: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "magpieNet",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(name: "magpieNetCore", targets: ["magpieNetCore"]),
        .library(name: "magpieNetServer", targets: ["magpieNetServer"]),
        .library(name: "magpieNetClient", targets: ["magpieNetClient"]),
        .library(name: "magpieWorld", targets: ["magpieWorld"]),
    ],
    dependencies: [
        .package(url: "https://github.com/taciozturk/magpie.git", branch: "main"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "CENet",
            path: "Sources/CENet",
            sources: enetSources,
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("enet/include"),
                .define("HAS_FCNTL", .when(platforms: posix)),
                .define("HAS_POLL", .when(platforms: posix)),
                .define("HAS_GETADDRINFO", .when(platforms: posix)),
                .define("HAS_GETNAMEINFO", .when(platforms: posix)),
                .define("HAS_INET_PTON", .when(platforms: posix)),
                .define("HAS_INET_NTOP", .when(platforms: posix)),
                .define("HAS_MSGHDR_FLAGS", .when(platforms: posix)),
                .define("HAS_SOCKLEN_T", .when(platforms: posix)),
            ],
            linkerSettings: [
                .linkedLibrary("ws2_32", .when(platforms: [.windows])),
                .linkedLibrary("winmm", .when(platforms: [.windows])),
            ]
        ),
        .target(
            name: "magpieNetCore",
            dependencies: ["CENet"],
            swiftSettings: concurrency
        ),
        .target(name: "magpieWorld",
                dependencies: [
                    .product(name: "magpie", package: "magpie")
                ],
                swiftSettings: concurrency
               ),
        .target(name: "magpieNetServer",
                dependencies: [
                    "magpieNetCore",
                    "magpieWorld",
                    .product(name: "magpie", package: "magpie")
                ],
                swiftSettings: concurrency
               ),
        .target(name: "magpieNetClient",
                dependencies: [
                    "magpieNetCore",
                    .product(name: "magpie", package: "magpie")
                ],
                swiftSettings: concurrency
               ),
        .testTarget(
            name: "magpieNetCoreTests",
            dependencies: ["magpieNetCore"],
            swiftSettings: concurrency
        ),
    ]
)
