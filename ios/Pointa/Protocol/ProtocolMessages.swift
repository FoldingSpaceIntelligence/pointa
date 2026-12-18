import Foundation

enum ProtocolError: LocalizedError, Equatable {
    case invalidJSON
    case invalidMessage(String)
    case unsupportedMessage(String)

    var errorDescription: String? {
        switch self {
        case .invalidJSON:
            return "消息不是有效 JSON"
        case .invalidMessage(let detail):
            return "消息格式无效：\(detail)"
        case .unsupportedMessage(let type):
            return "不支持的服务器消息：\(type)"
        }
    }
}

struct RoomCode: Equatable, Hashable, Sendable {
    let value: String

    init?(_ rawValue: String) {
        let normalized = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.utf8.count == 6,
              normalized.utf8.allSatisfy({ $0 >= 48 && $0 <= 57 }) else {
            return nil
        }
        value = normalized
    }

    var grouped: String {
        "\(value.prefix(3)) \(value.suffix(3))"
    }
}

enum PairRole: String, Codable, Sendable {
    case learner
    case teacher
}

indirect enum SignalValue: Codable, Equatable, Sendable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: SignalValue])
    case array([SignalValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode([SignalValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: SignalValue].self) {
            self = .object(value)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "unsupported signal value"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value):
            try container.encode(value)
        case .number(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        case .object(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}

struct SignalData: Codable, Equatable, Sendable {
    let kind: String
    let sdp: String?
    let candidate: SignalValue?
    let sdpMid: String?
    let sdpMLineIndex: Int?

    init(
        kind: String,
        sdp: String? = nil,
        candidate: SignalValue? = nil,
        sdpMid: String? = nil,
        sdpMLineIndex: Int? = nil
    ) throws {
        guard !kind.isEmpty else {
            throw ProtocolError.invalidMessage("signal kind is empty")
        }
        self.kind = kind
        self.sdp = sdp
        self.candidate = candidate
        self.sdpMid = sdpMid
        self.sdpMLineIndex = sdpMLineIndex
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        kind = try container.decode(String.self, forKey: .kind)
        guard !kind.isEmpty else {
            throw ProtocolError.invalidMessage("signal kind is empty")
        }
        sdp = try container.decodeIfPresent(String.self, forKey: .sdp)
        candidate = try container.decodeIfPresent(SignalValue.self, forKey: .candidate)
        sdpMid = try container.decodeIfPresent(String.self, forKey: .sdpMid)
        sdpMLineIndex = try container.decodeIfPresent(Int.self, forKey: .sdpMLineIndex)
    }
}

enum ClientMessage: Equatable, Sendable {
    case register
    case resume(RoomCode)
    case join(RoomCode)
    case signal(SignalData)
    case bye

    func encodedString() throws -> String {
        let object: [String: Any]
        switch self {
        case .register:
            object = ["type": "register"]
        case .resume(let roomCode):
            object = ["type": "register", "id": roomCode.value]
        case .join(let roomCode):
            object = ["type": "join", "id": roomCode.value]
        case .signal(let data):
            let encodedData = try JSONEncoder().encode(data)
            let signalObject = try JSONSerialization.jsonObject(with: encodedData)
            object = ["type": "signal", "data": signalObject]
        case .bye:
            object = ["type": "bye"]
        }
        let data = try JSONSerialization.data(withJSONObject: object)
        guard let value = String(data: data, encoding: .utf8) else {
            throw ProtocolError.invalidJSON
        }
        return value
    }
}

enum ServerMessage: Equatable, Sendable {
    case hello(service: String, protocolVersion: Int)
    case registered(id: RoomCode, expiresIn: Int, protocolVersion: Int?)
    case paired(role: PairRole, id: RoomCode)
    case signal(SignalData)
    case peerLeft(reason: String)
    case expired(id: RoomCode)
    case error(code: String)

    init(jsonString: String) throws {
        guard let data = jsonString.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let value = object as? [String: Any],
              let type = value["type"] as? String else {
            throw ProtocolError.invalidJSON
        }

        switch type {
        case "hello":
            guard let service = value["service"] as? String,
                  let protocolVersion = Self.integer(value["protocol"]) else {
                throw ProtocolError.invalidMessage("invalid hello")
            }
            self = .hello(service: service, protocolVersion: protocolVersion)
        case "registered":
            guard let rawID = value["id"] as? String,
                  let id = RoomCode(rawID),
                  let expiresIn = Self.integer(value["expiresIn"]) else {
                throw ProtocolError.invalidMessage("invalid registered")
            }
            self = .registered(
                id: id,
                expiresIn: expiresIn,
                protocolVersion: Self.integer(value["protocol"])
            )
        case "paired":
            guard let rawRole = value["role"] as? String,
                  let role = PairRole(rawValue: rawRole),
                  let rawID = value["id"] as? String,
                  let id = RoomCode(rawID) else {
                throw ProtocolError.invalidMessage("invalid paired")
            }
            self = .paired(role: role, id: id)
        case "signal":
            guard let signalObject = value["data"] else {
                throw ProtocolError.invalidMessage("signal is missing data")
            }
            let signalData = try JSONSerialization.data(withJSONObject: signalObject)
            self = .signal(try JSONDecoder().decode(SignalData.self, from: signalData))
        case "peer-left":
            guard let reason = value["reason"] as? String else {
                throw ProtocolError.invalidMessage("peer-left is missing reason")
            }
            self = .peerLeft(reason: reason)
        case "expired":
            guard let rawID = value["id"] as? String,
                  let id = RoomCode(rawID) else {
                throw ProtocolError.invalidMessage("invalid expired")
            }
            self = .expired(id: id)
        case "error":
            guard let code = value["code"] as? String else {
                throw ProtocolError.invalidMessage("error is missing code")
            }
            self = .error(code: code)
        default:
            throw ProtocolError.unsupportedMessage(type)
        }
    }

    private static func integer(_ value: Any?) -> Int? {
        if let value = value as? Int {
            return value
        }
        if let value = value as? NSNumber {
            return value.intValue
        }
        return nil
    }
}

struct AnnotationPoint: Equatable, Sendable {
    let x: Double
    let y: Double

    init?(x: Double, y: Double) {
        guard Self.isUnit(x), Self.isUnit(y) else {
            return nil
        }
        self.x = x
        self.y = y
    }

    private static func isUnit(_ value: Double) -> Bool {
        value.isFinite && value >= 0 && value <= 1
    }
}

struct PointAnnotation: Equatable, Sendable {
    let id: String
    let point: AnnotationPoint
    let ttl: Int
}

struct StrokeAnnotation: Equatable, Sendable {
    let id: String
    let points: [AnnotationPoint]
    let width: Double
    let ttl: Int
}

enum AnnotationMessage: Equatable, Sendable {
    case point(PointAnnotation)
    case stroke(StrokeAnnotation)
    case clear

    init(jsonString: String) throws {
        guard let data = jsonString.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let value = object as? [String: Any],
              let type = value["type"] as? String else {
            throw ProtocolError.invalidJSON
        }

        switch type {
        case "clear":
            self = .clear
        case "point":
            guard let x = value["x"] as? Double,
                  let y = value["y"] as? Double,
                  let point = AnnotationPoint(x: x, y: y) else {
                throw ProtocolError.invalidMessage("invalid point annotation")
            }
            let id = value["id"] as? String ?? "android-point-\(UUID().uuidString)"
            let ttl = value["ttl"] as? Int ?? 3000
            self = .point(
                PointAnnotation(
                    id: id,
                    point: point,
                    ttl: min(max(ttl, 1), 3000)
                )
            )
        case "stroke":
            guard let rawPoints = value["points"] as? [[Double]],
                  !rawPoints.isEmpty else {
                throw ProtocolError.invalidMessage("invalid stroke annotation")
            }
            let id = value["id"] as? String ?? "android-stroke-\(UUID().uuidString)"
            let width = value["width"] as? Double ?? 7
            let ttl = value["ttl"] as? Int ?? 3000
            let points = rawPoints.compactMap { values -> AnnotationPoint? in
                guard values.count == 2 else {
                    return nil
                }
                return AnnotationPoint(x: values[0], y: values[1])
            }
            guard points.count == rawPoints.count else {
                throw ProtocolError.invalidMessage("invalid stroke point")
            }
            self = .stroke(
                StrokeAnnotation(
                    id: id,
                    points: points,
                    width: min(max(width, 1), 64),
                    ttl: min(max(ttl, 1), 3000)
                )
            )
        default:
            throw ProtocolError.unsupportedMessage(type)
        }
    }

    func wireData() -> Data? {
        let object: [String: Any]
        switch self {
        case .clear:
            object = ["v": 1, "type": "clear"]
        case .point(let point):
            object = [
                "v": 1,
                "type": "point",
                "id": point.id,
                "x": point.point.x,
                "y": point.point.y,
                "ttl": point.ttl
            ]
        case .stroke(let stroke):
            object = [
                "v": 1,
                "type": "stroke",
                "id": stroke.id,
                "points": stroke.points.map { [$0.x, $0.y] },
                "width": stroke.width,
                "ttl": stroke.ttl
            ]
        }
        return try? JSONSerialization.data(withJSONObject: object)
    }
}
