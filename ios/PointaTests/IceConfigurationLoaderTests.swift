import XCTest
@testable import Pointa

final class IceConfigurationLoaderTests: XCTestCase {
    func testSecureSignalingURLMapsToHTTPSIceEndpoint() throws {
        let endpoint = try XCTUnwrap(
            IceConfigurationLoader.endpoint(for: "wss://signal.example.test")
        )
        XCTAssertEqual(endpoint.absoluteString, "https://signal.example.test/ice")
    }

    func testLocalWebSocketURLMapsToHTTPIceEndpoint() throws {
        let endpoint = try XCTUnwrap(
            IceConfigurationLoader.endpoint(for: "ws://127.0.0.1:8080")
        )
        XCTAssertEqual(endpoint.absoluteString, "http://127.0.0.1:8080/ice")
    }

    func testUnsupportedSchemeIsRejected() {
        XCTAssertNil(IceConfigurationLoader.endpoint(for: "https://signal.example.test"))
    }

    func testParsesTurnCredentialsAndURLArrays() throws {
        let data = Data(
            #"{"iceServers":[{"urls":["stun:stun.example.test","turns:turn.example.test:443"],"username":"u","credential":"p"}]}"#.utf8
        )
        let servers = try IceConfigurationLoader.parse(data)

        XCTAssertEqual(servers.count, 1)
        XCTAssertEqual(servers[0].urls.count, 2)
        XCTAssertEqual(servers[0].username, "u")
        XCTAssertEqual(servers[0].credential, "p")
    }
}
