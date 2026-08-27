import Foundation

public protocol SystemSampling: Sendable {
    func sample() throws -> SystemSample
}

public protocol HostStatisticsReading: Sendable {
    func readMemory() throws -> MemorySnapshot
}

public protocol ProcessorLoadReading: Sendable {
    /// Returns a cumulative processor tick counter. Delta calculation belongs to
    /// the concrete sampler so first, reset, and wake samples stay unavailable.
    func readCumulativeTicks() throws -> ProcessorTicks
}

public struct ProcessorTicks: Codable, Equatable, Sendable {
    public let user: UInt64
    public let system: UInt64
    public let nice: UInt64
    public let idle: UInt64

    public init(user: UInt64, system: UInt64, nice: UInt64, idle: UInt64) {
        self.user = user
        self.system = system
        self.nice = nice
        self.idle = idle
    }
}

public protocol InterfaceStatisticsReading: Sendable {
    func readInterfaces() throws -> [NetworkInterfaceCounters]
}

public struct NetworkInterfaceCounters: Codable, Equatable, Sendable {
    public let name: String
    public let isUpAndRunning: Bool
    public let isLoopback: Bool
    public let receivedBytes: UInt64
    public let sentBytes: UInt64

    public init(
        name: String,
        isUpAndRunning: Bool,
        isLoopback: Bool,
        receivedBytes: UInt64,
        sentBytes: UInt64
    ) {
        self.name = name
        self.isUpAndRunning = isUpAndRunning
        self.isLoopback = isLoopback
        self.receivedBytes = receivedBytes
        self.sentBytes = sentBytes
    }
}

public struct ObservedProcess: Codable, Equatable, Hashable, Sendable {
    public let processID: Int32
    public let displayName: String

    public init(processID: Int32, displayName: String) {
        self.processID = processID
        self.displayName = displayName
    }
}

public struct ProcessMetricSample: Codable, Equatable, Sendable {
    public let processID: Int32
    public let cpuBusyPercent: MetricValue<Double>
    public let memoryBytes: MetricValue<UInt64>
    public let diskReadBytesPerSecond: MetricValue<UInt64>
    public let diskWriteBytesPerSecond: MetricValue<UInt64>
    public let energyMilliJoulesPerSecond: MetricValue<Double>
    public let networkReceivedBytesPerSecond: MetricValue<UInt64>
    public let networkSentBytesPerSecond: MetricValue<UInt64>

    public init(
        processID: Int32,
        cpuBusyPercent: MetricValue<Double>,
        memoryBytes: MetricValue<UInt64>,
        diskReadBytesPerSecond: MetricValue<UInt64>,
        diskWriteBytesPerSecond: MetricValue<UInt64>,
        energyMilliJoulesPerSecond: MetricValue<Double>,
        networkReceivedBytesPerSecond: MetricValue<UInt64>,
        networkSentBytesPerSecond: MetricValue<UInt64>
    ) {
        self.processID = processID
        self.cpuBusyPercent = cpuBusyPercent
        self.memoryBytes = memoryBytes
        self.diskReadBytesPerSecond = diskReadBytesPerSecond
        self.diskWriteBytesPerSecond = diskWriteBytesPerSecond
        self.energyMilliJoulesPerSecond = energyMilliJoulesPerSecond
        self.networkReceivedBytesPerSecond = networkReceivedBytesPerSecond
        self.networkSentBytesPerSecond = networkSentBytesPerSecond
    }
}

public protocol ProcessMetricsProviding: Sendable {
    func sample(processes: [ObservedProcess]) -> [Int32: ProcessMetricSample]
}

/// The default M1 process provider. A future private compatibility adapter may
/// conform to the same protocol without changing the public sampling contract.
public struct UnsupportedProcessMetricsProvider: ProcessMetricsProviding {
    public init() {}

    public func sample(processes: [ObservedProcess]) -> [Int32: ProcessMetricSample] {
        var results: [Int32: ProcessMetricSample] = [:]

        for process in processes {
            guard results[process.processID] == nil else {
                continue
            }
            results[process.processID] = ProcessMetricSample(
                processID: process.processID,
                cpuBusyPercent: .unavailable(.unsupported),
                memoryBytes: .unavailable(.unsupported),
                diskReadBytesPerSecond: .unavailable(.unsupported),
                diskWriteBytesPerSecond: .unavailable(.unsupported),
                energyMilliJoulesPerSecond: .unavailable(.unsupported),
                networkReceivedBytesPerSecond: .unavailable(.unsupported),
                networkSentBytesPerSecond: .unavailable(.unsupported)
            )
        }

        return results
    }
}
