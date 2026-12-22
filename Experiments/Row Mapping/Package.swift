// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "row-mapping",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    dependencies: [
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: [.defaults, "Pair", "Map", "Optic"]),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(url: "https://github.com/rule-codes/pair", branch: "main"),
        .package(url: "https://github.com/rule-codes/map", branch: "main"),
        .package(url: "https://github.com/rule-codes/sql", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "Checks",
            dependencies: [
                .product(name: "Time", package: "time")
            ]
        ),
        .target(
            name: "SQL Mapping",
            dependencies: [
                .product(name: "Coder", package: "coder"),
                .product(name: "Either", package: "either"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
            ]
        ),
        .target(
            name: "SQL Coding",
            dependencies: [
                .target(name: "SQL Mapping"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Either", package: "either"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
            ]
        ),
        .macro(
            name: "SQL Mapping Macros Implementation",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "SQL Mapping Macros",
            dependencies: [
                .target(name: "SQL Mapping"),
                .target(name: "SQL Mapping Macros Implementation"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
            ]
        ),
        .target(
            name: "Hand",
            dependencies: [
                .target(name: "Checks"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Pairs",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "SQL Mapping"),
                .target(name: "SQL Coding"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Map", package: "map"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Coded",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "SQL Mapping"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Fields",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "SQL Mapping"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Derived",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "SQL Mapping"),
                .target(name: "SQL Mapping Macros"),
                .product(name: "Optic", package: "optic"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Row Mapping Sample",
            dependencies: [
                .target(name: "Checks"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
        .executableTarget(
            name: "Bench Hand",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Hand"),
            ]
        ),
        .testTarget(
            name: "Hand Tests",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Hand"),
                .product(name: "Coder", package: "coder"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
        .executableTarget(
            name: "Bench Pairs",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Pairs"),
            ]
        ),
        .testTarget(
            name: "Pairs Tests",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Pairs"),
                .product(name: "Coder", package: "coder"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
        .executableTarget(
            name: "Bench Coded",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Coded"),
            ]
        ),
        .testTarget(
            name: "Coded Tests",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Coded"),
                .product(name: "Coder", package: "coder"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
        .executableTarget(
            name: "Bench Fields",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Fields"),
                .product(name: "Optic", package: "optic"),
            ]
        ),
        .testTarget(
            name: "Fields Tests",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Fields"),
                .product(name: "Coder", package: "coder"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
        .executableTarget(
            name: "Bench Derived",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Derived"),
                .product(name: "Optic", package: "optic"),
            ]
        ),
        .testTarget(
            name: "Derived Tests",
            dependencies: [
                .target(name: "Checks"),
                .target(name: "Row Mapping Sample"),
                .target(name: "SQL Mapping"),
                .target(name: "Derived"),
                .product(name: "Coder", package: "coder"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
                .product(name: "ISO 9075 Call-Level Interface", package: "iso-9075"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
