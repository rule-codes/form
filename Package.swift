// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "form",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Form", targets: ["Form"]),
        .library(name: "Form Macros", targets: ["Form Macros"]),
        .library(name: "Form JSON", targets: ["Form JSON"]),
        .library(name: "Form XML", targets: ["Form XML"]),
        .library(name: "Form Tagged", targets: ["Form Tagged"]),
        .library(name: "Form ISO 4217", targets: ["Form ISO 4217"]),
        .library(name: "Form ISO 8601", targets: ["Form ISO 8601"]),
        .library(name: "Form ISO 3166", targets: ["Form ISO 3166"]),
        .library(name: "Form ISO 639", targets: ["Form ISO 639"]),
        .library(name: "Form IETF RFC 3986", targets: ["Form IETF RFC 3986"]),
        .library(name: "Form IETF RFC 4122", targets: ["Form IETF RFC 4122"]),
        .library(name: "Form IETF RFC 4648", targets: ["Form IETF RFC 4648"]),
        .library(name: "Form Domain", targets: ["Form Domain"]),
        .library(name: "Form Decimal", targets: ["Form Decimal"]),
        .library(name: "Form IETF RFC 3339", targets: ["Form IETF RFC 3339"]),
        .library(name: "Form IETF RFC 4291", targets: ["Form IETF RFC 4291"]),
        .library(name: "Form IETF RFC 6570", targets: ["Form IETF RFC 6570"]),
        .library(name: "Form IETF RFC 791", targets: ["Form IETF RFC 791"]),
        .library(name: "Form IETF RFC 9110", targets: ["Form IETF RFC 9110"]),
        .library(name: "Form IETF RFC 5646", targets: ["Form IETF RFC 5646"]),
        .library(name: "Form Version", targets: ["Form Version"]),
        .library(name: "Form Test Support", targets: ["Form Test Support"]),
    ],
    traits: [
        .trait(name: "IETF_RFC_3986"),
        .trait(name: "IETF_RFC_5646", description: "Form IETF RFC 5646, which codes a language tag as its text"),
        .trait(name: "IETF_RFC_4648", description: "Form IETF RFC 4648, which codes Base64 bytes as their text"),
        .trait(name: "IETF_RFC_9562"),
        .trait(name: "Domain"),
        .trait(name: "ISO_3166"),
        .trait(name: "ISO_4217"),
        .trait(name: "ISO_8601", description: "Form ISO 8601, which codes a duration as its text"),
        .trait(name: "ISO_639"),
        .trait(name: "Tagged"),
        .trait(name: "Version", description: "Form Version, which codes an upstream version as its text"),
        .trait(name: "Macros", description: "Form Macros, the @Form macro, which takes swift-syntax"),
        .trait(name: "JSON", description: "Form JSON: a form coder read and written as JSON, with its shape"),
        .trait(name: "XML", description: "Form XML: a form value read and written as the text of an XML element"),
        .trait(name: "Decimal", description: "Form Decimal, which codes a decimal number as its text"),
        .trait(name: "IETF_RFC_3339", description: "Form IETF RFC 3339, which codes a date and a time as its text"),
        .trait(name: "IETF_RFC_4291", description: "Form IETF RFC 4291, which codes an IPv6 address as its text"),
        .trait(name: "IETF_RFC_6570", description: "Form IETF RFC 6570, which codes a URI template as its text"),
        .trait(name: "IETF_RFC_791", description: "Form IETF RFC 791, which codes an IPv4 address as its text"),
        .trait(name: "IETF_RFC_9110", description: "Form IETF RFC 9110, which codes an HTTP date as its text"),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/coder",
            branch: "main",
            traits: [
                "Map",
                .trait(name: "Macros", condition: .when(traits: ["Macros"])),
                .trait(name: "Syntax", condition: .when(traits: ["Macros"])),
            ]
        ),
        .package(url: "https://github.com/rule-codes/whatwg-url", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-4217", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9562", branch: "main"),
        .package(url: "https://github.com/rule-codes/domain", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "604.0.0"..<"605.0.0"),
        .package(url: "https://github.com/rule-codes/decimal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6570", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/version", branch: "main"),
    ],
    targets: [
        .target(
            name: "Form",
            dependencies: [
                .product(name: "Coder", package: "coder"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "WHATWG URL Form Encoding", package: "whatwg-url"),
            ]
        ),
        .macro(
            name: "Form Macros Implementation",
            dependencies: [
                .product(name: "Coder Macro Support", package: "coder", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftDiagnostics", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntax", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax", condition: .when(traits: ["Macros"])),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax", condition: .when(traits: ["Macros"])),
            ]
        ),
        .target(
            name: "Form Macros",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Macros"])),
                .target(name: "Form Macros Implementation"),
            ]
        ),
        .target(
            name: "Form JSON",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["JSON"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["JSON"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
            ]
        ),
        .target(
            name: "Form XML",
            dependencies: [
                .target(name: "Form"),
                .product(name: "XML", package: "xml", condition: .when(traits: ["XML"])),
            ]
        ),
        .target(
            name: "Form Tagged",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Tagged"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
            ]
        ),
        .target(
            name: "Form ISO 4217",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_4217"])),
                .product(name: "ISO 4217", package: "iso-4217", condition: .when(traits: ["ISO_4217"])),
            ]
        ),
        .target(
            name: "Form ISO 8601",
            dependencies: [
                .target(name: "Form", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_8601"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .target(
            name: "Form ISO 3166",
            dependencies: [
                .target(name: "Form", condition: .when(traits: ["ISO_3166"])),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_3166"])),
                .product(name: "ISO 3166-2", package: "iso-3166-2", condition: .when(traits: ["ISO_3166"])),
            ]
        ),
        .target(
            name: "Form ISO 639",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["ISO_639"])),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["ISO_639"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 3986",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 5646",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_5646"])),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646", condition: .when(traits: ["IETF_RFC_5646"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 4648",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4648"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["IETF_RFC_4648"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 4122",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_9562"])),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562", condition: .when(traits: ["IETF_RFC_9562"])),
            ]
        ),
        .target(
            name: "Form Domain",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Domain"])),
                .product(name: "Domain", package: "domain", condition: .when(traits: ["Domain"])),
            ]
        ),
        .target(
            name: "Form Decimal",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Decimal"])),
                .product(name: "Decimal", package: "decimal", condition: .when(traits: ["Decimal"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 3339",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_3339"])),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["IETF_RFC_3339"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 9110",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_9110"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["IETF_RFC_9110"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 4291",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291", condition: .when(traits: ["IETF_RFC_4291"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 6570",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_6570"])),
                .product(name: "IETF RFC 6570", package: "ietf-rfc-6570", condition: .when(traits: ["IETF_RFC_6570"])),
            ]
        ),
        .target(
            name: "Form IETF RFC 791",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_791"])),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791", condition: .when(traits: ["IETF_RFC_791"])),
            ]
        ),
        .target(
            name: "Form Version",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Version"])),
                .product(name: "Version", package: "version", condition: .when(traits: ["Version"])),
            ]
        ),
        .target(
            name: "Form Test Support",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Form Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Test Support"),
                .product(name: "Coder", package: "coder"),
                .target(name: "Form Macros"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Coder Test Support", package: "coder"),
                .product(name: "JSON", package: "json", condition: .when(traits: ["Macros"])),
                .product(name: "JSON Macros", package: "json", condition: .when(traits: ["Macros"])),
            ]
        ),
        .testTarget(
            name: "Form JSON Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form JSON"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["JSON", "Macros"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON", "Macros"])),
            ]
        ),
        .testTarget(
            name: "Form XML Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form XML"),
                .product(name: "XML", package: "xml", condition: .when(traits: ["XML"])),
            ]
        ),
        .testTarget(
            name: "Form Tagged Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form Tagged"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Tagged"])),
            ]
        ),
        .testTarget(
            name: "Form ISO 4217 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form ISO 4217"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "ISO 4217", package: "iso-4217", condition: .when(traits: ["ISO_4217"])),
            ]
        ),
        .testTarget(
            name: "Form ISO 8601 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form ISO 8601"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .testTarget(
            name: "Form ISO 3166 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form ISO 3166"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "ISO 3166-2", package: "iso-3166-2", condition: .when(traits: ["ISO_3166"])),
            ]
        ),
        .testTarget(
            name: "Form ISO 639 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form ISO 639"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "ISO 639", package: "iso-639", condition: .when(traits: ["ISO_639"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 5646 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 5646"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646", condition: .when(traits: ["IETF_RFC_5646"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 3986 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form IETF RFC 3986"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 4648 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form IETF RFC 4648"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["IETF_RFC_4648"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 4122 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Macros"),
                .target(name: "Form IETF RFC 4122"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562", condition: .when(traits: ["IETF_RFC_9562", "Macros"])),
            ]
        ),
        .testTarget(
            name: "Form Domain Tests",
            dependencies: [
                .target(name: "Form"),
                .product(name: "Coder", package: "coder"),
                .target(name: "Form Domain"),
                .product(name: "Domain", package: "domain", condition: .when(traits: ["Domain"])),
            ]
        ),
        .testTarget(
            name: "Form Decimal Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Decimal"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Decimal"])),
                .product(name: "Decimal", package: "decimal", condition: .when(traits: ["Decimal"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 3339 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 3339"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_3339"])),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339", condition: .when(traits: ["IETF_RFC_3339"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 9110 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 9110"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_9110"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["IETF_RFC_9110"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 4291 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 4291"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_4291"])),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291", condition: .when(traits: ["IETF_RFC_4291"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 6570 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 6570"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_6570"])),
                .product(name: "IETF RFC 6570", package: "ietf-rfc-6570", condition: .when(traits: ["IETF_RFC_6570"])),
            ]
        ),
        .testTarget(
            name: "Form IETF RFC 791 Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form IETF RFC 791"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["IETF_RFC_791"])),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791", condition: .when(traits: ["IETF_RFC_791"])),
            ]
        ),
        .testTarget(
            name: "Form Version Tests",
            dependencies: [
                .target(name: "Form"),
                .target(name: "Form Version"),
                .product(name: "Version", package: "version", condition: .when(traits: ["Version"])),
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
