import Foundation

/// The only protocol version accepted by this package's transport models.
public enum AgentProtocol {
    public static let currentVersion = 1
}

public enum AgentProtocolError: Error, Equatable, Sendable {
    case unsupportedVersion(received: Int, supported: Int)
    case messageTooLarge(receivedBytes: Int, maximumBytes: Int)
}

/// One deterministic codec for native persistence and transport fixtures.
/// Dates are milliseconds since Unix epoch to match Pigeon/Dart contracts.
public enum AgentWireCodec {
    public static let maximumMessageBytes = 1_048_576

    public static func encode<Value: Encodable>(_ value: Value) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(value)
    }

    public static func decode<Value: Decodable>(
        _ type: Value.Type,
        from data: Data
    ) throws -> Value {
        guard data.count <= maximumMessageBytes else {
            throw AgentProtocolError.messageTooLarge(
                receivedBytes: data.count,
                maximumBytes: maximumMessageBytes
            )
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return try decoder.decode(type, from: data)
    }
}

/// A versioned transport envelope for future XPC requests and responses.
///
/// Payloads are intentionally finite, Codable data types. The eventual XPC
/// service must not accept arbitrary commands, paths, or SQL through this
/// envelope.
public struct AgentEnvelope<Payload: Codable & Equatable & Sendable>: Codable, Equatable, Sendable {
    public let version: Int
    public let requestID: UUID
    public let payload: Payload

    public init(
        version: Int = AgentProtocol.currentVersion,
        requestID: UUID = UUID(),
        payload: Payload
    ) {
        self.version = version
        self.requestID = requestID
        self.payload = payload
    }

    public func validateVersion() throws {
        guard version == AgentProtocol.currentVersion else {
            throw AgentProtocolError.unsupportedVersion(
                received: version,
                supported: AgentProtocol.currentVersion
            )
        }
    }
}

public enum MonitoringState: String, Codable, CaseIterable, Sendable {
    case active
    case paused
    case resuming
}

public enum AgentServiceState: String, Codable, CaseIterable, Sendable {
    case starting
    case ready
    case storageUnavailable
    case unavailable
}

public struct AgentStatus: Codable, Equatable, Sendable {
    public let protocolVersion: Int
    public let monitoringState: MonitoringState
    public let serviceState: AgentServiceState
    public let lastSampleAt: Date?

    public init(
        protocolVersion: Int = AgentProtocol.currentVersion,
        monitoringState: MonitoringState,
        serviceState: AgentServiceState,
        lastSampleAt: Date?
    ) {
        self.protocolVersion = protocolVersion
        self.monitoringState = monitoringState
        self.serviceState = serviceState
        self.lastSampleAt = lastSampleAt
    }
}
