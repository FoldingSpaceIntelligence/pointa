import XCTest
@testable import Pointa

final class ServerConfigurationTests: XCTestCase {
    private let key: [UInt8] = [
        0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
        0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30,
    ]

    func testEncodedWSSURLIsDecoded() throws {
        let encoded = try encode("wss://signal.example.test")
        XCTAssertEqual(
            ServerConfiguration.decode(encoded)?.absoluteString,
            "wss://signal.example.test"
        )
    }

    func testPlainOrNonWSSValuesAreRejected() throws {
        XCTAssertNil(ServerConfiguration.decode("wss://signal.example.test"))
        XCTAssertNil(ServerConfiguration.decode(try encode("https://signal.example.test")))
    }

    func testHexEncodedWSSURLIsDecoded() {
        let encoded = Data(
            "wss://signal.example.test".utf8
        ).enumerated().map { index, byte in
            String(
                format: "%02x",
                byte ^ key[index % key.count] ^ UInt8((index * 29) & 0xff)
            )
        }.joined()

        XCTAssertEqual(
            ServerConfiguration.decode(encoded)?.absoluteString,
            "wss://signal.example.test"
        )
    }

    private func encode(_ value: String) throws -> String {
        let bytes = Data(value.utf8).enumerated().map { index, byte in
            byte ^ key[index % key.count] ^ UInt8((index * 29) & 0xff)
        }
        return Data(bytes).base64EncodedString()
    }
}
