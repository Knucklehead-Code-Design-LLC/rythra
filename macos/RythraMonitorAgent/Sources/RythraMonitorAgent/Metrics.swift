import Foundation

/// Explains why a metric is absent without replacing absence with an estimate.
public enum MetricAvailability: String, Codable, CaseIterable, Sendable {
    case initialSample
    case unsupported
    case paused
    case resuming
    case processExited
    case permissionDenied
    case collectorFailure
}

/// A metric value is either measured or explicitly unavailable.
public enum MetricValue<Value: Codable & Equatable & Sendable>: Codable, Equatable, Sendable {
    case available(Value)
    case unavailable(MetricAvailability)
    case unknown(MetricAvailability?)
    case gap(MetricAvailability)

    public var value: Value? {
        guard case let .available(value) = self else {
            return nil
        }
        return value
    }

    public var availability: MetricAvailability? {
        guard case let .unavailable(reason) = self else {
            return nil
        }
        return reason
    }

    private enum CodingKeys: String, CodingKey {
        case state
        case value
        case reason
    }

    private enum State: String, Codable {
        case available
        case unavailable
        case unknown
        case gap
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let state = try container.decode(State.self, forKey: .state)

        switch state {
        case .available:
            self = .available(try container.decode(Value.self, forKey: .value))
        case .unavailable:
            self = .unavailable(try container.decode(MetricAvailability.self, forKey: .reason))
        case .unknown:
            self = .unknown(try container.decodeIfPresent(MetricAvailability.self, forKey: .reason))
        case .gap:
            self = .gap(try container.decode(MetricAvailability.self, forKey: .reason))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case let .available(value):
            try container.encode(State.available, forKey: .state)
            try container.encode(value, forKey: .value)
        case let .unavailable(reason):
            try container.encode(State.unavailable, forKey: .state)
            try container.encode(reason, forKey: .reason)
        case let .unknown(reason):
            try container.encode(State.unknown, forKey: .state)
            try container.encodeIfPresent(reason, forKey: .reason)
        case let .gap(reason):
            try container.encode(State.gap, forKey: .state)
            try container.encode(reason, forKey: .reason)
        }
    }
}

public struct MemorySnapshot: Codable, Equatable, Sendable {
    public let physicalBytes: UInt64
    public let freeBytes: UInt64
    public let activeBytes: UInt64
    public let inactiveBytes: UInt64
    public let wiredBytes: UInt64
    public let compressedBytes: UInt64
    public let purgeableBytes: UInt64

    public init(
        physicalBytes: UInt64,
        freeBytes: UInt64,
        activeBytes: UInt64,
        inactiveBytes: UInt64,
        wiredBytes: UInt64,
        compressedBytes: UInt64,
        purgeableBytes: UInt64
    ) {
        self.physicalBytes = physicalBytes
        self.freeBytes = freeBytes
        self.activeBytes = activeBytes
        self.inactiveBytes = inactiveBytes
        self.wiredBytes = wiredBytes
        self.compressedBytes = compressedBytes
        self.purgeableBytes = purgeableBytes
    }
}

public struct NetworkRate: Codable, Equatable, Sendable {
    public let receivedBytesPerSecond: MetricValue<UInt64>
    public let sentBytesPerSecond: MetricValue<UInt64>

    public init(
        receivedBytesPerSecond: MetricValue<UInt64>,
        sentBytesPerSecond: MetricValue<UInt64>
    ) {
        self.receivedBytesPerSecond = receivedBytesPerSecond
        self.sentBytesPerSecond = sentBytesPerSecond
    }
}

public enum ThermalState: String, Codable, CaseIterable, Sendable {
    case nominal
    case fair
    case serious
    case critical
}

/// A public-API system sample. It deliberately contains no invented pressure,
/// disk-I/O, or per-process-network values.
public struct SystemSample: Codable, Equatable, Sendable {
    public let protocolVersion: Int
    public let capturedAt: Date
    public let monotonicNanoseconds: UInt64
    public let cpuBusyPercent: MetricValue<Double>
    public let memory: MetricValue<MemorySnapshot>
    public let network: NetworkRate
    public let thermalState: MetricValue<ThermalState>
    public let lowPowerModeEnabled: MetricValue<Bool>

    public init(
        protocolVersion: Int = AgentProtocol.currentVersion,
        capturedAt: Date,
        monotonicNanoseconds: UInt64,
        cpuBusyPercent: MetricValue<Double>,
        memory: MetricValue<MemorySnapshot>,
        network: NetworkRate,
        thermalState: MetricValue<ThermalState>,
        lowPowerModeEnabled: MetricValue<Bool>
    ) {
        self.protocolVersion = protocolVersion
        self.capturedAt = capturedAt
        self.monotonicNanoseconds = monotonicNanoseconds
        self.cpuBusyPercent = cpuBusyPercent
        self.memory = memory
        self.network = network
        self.thermalState = thermalState
        self.lowPowerModeEnabled = lowPowerModeEnabled
    }
}

public enum MetricCapability: String, Codable, CaseIterable, Sendable {
    case supported
    case unavailable
    case intentionallyUnsupported
}

/// Reports capabilities independently so a UI can describe missing data honestly.
public struct CapabilityReport: Codable, Equatable, Sendable {
    public let protocolVersion: Int
    public let systemCPU: MetricCapability
    public let systemMemory: MetricCapability
    public let systemNetwork: MetricCapability
    public let systemThermal: MetricCapability
    public let systemDiskIO: MetricCapability
    public let processCPU: MetricCapability
    public let processMemory: MetricCapability
    public let processDiskIO: MetricCapability
    public let processEnergy: MetricCapability
    public let processNetwork: MetricCapability
    public let subprocessInspection: MetricCapability

    public init(
        protocolVersion: Int = AgentProtocol.currentVersion,
        systemCPU: MetricCapability,
        systemMemory: MetricCapability,
        systemNetwork: MetricCapability,
        systemThermal: MetricCapability,
        systemDiskIO: MetricCapability,
        processCPU: MetricCapability,
        processMemory: MetricCapability,
        processDiskIO: MetricCapability,
        processEnergy: MetricCapability,
        processNetwork: MetricCapability,
        subprocessInspection: MetricCapability
    ) {
        self.protocolVersion = protocolVersion
        self.systemCPU = systemCPU
        self.systemMemory = systemMemory
        self.systemNetwork = systemNetwork
        self.systemThermal = systemThermal
        self.systemDiskIO = systemDiskIO
        self.processCPU = processCPU
        self.processMemory = processMemory
        self.processDiskIO = processDiskIO
        self.processEnergy = processEnergy
        self.processNetwork = processNetwork
        self.subprocessInspection = subprocessInspection
    }

    public static let publicFoundation = CapabilityReport(
        systemCPU: .supported,
        systemMemory: .supported,
        systemNetwork: .supported,
        systemThermal: .supported,
        systemDiskIO: .intentionallyUnsupported,
        processCPU: .unavailable,
        processMemory: .unavailable,
        processDiskIO: .unavailable,
        processEnergy: .unavailable,
        processNetwork: .intentionallyUnsupported,
        subprocessInspection: .intentionallyUnsupported
    )
}
