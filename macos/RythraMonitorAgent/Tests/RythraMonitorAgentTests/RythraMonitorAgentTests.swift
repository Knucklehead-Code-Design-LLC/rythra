import Foundation
import XCTest
@testable import RythraMonitorAgent

final class RythraMonitorAgentTests: XCTestCase {
    func testEnvelopeRoundTripsAndAcceptsCurrentVersion() throws {
        let requestID = UUID(uuidString: "A5917F76-891A-4D8A-BCCC-E47747E431D2")!
        let envelope = AgentEnvelope(requestID: requestID, payload: AgentStatus(
            monitoringState: .active,
            serviceState: .ready,
            lastSampleAt: Date(timeIntervalSince1970: 1_725_000_000)
        ))

        let data = try AgentWireCodec.encode(envelope)
        let decoded = try AgentWireCodec.decode(AgentEnvelope<AgentStatus>.self, from: data)

        XCTAssertEqual(decoded, envelope)
        XCTAssertNoThrow(try decoded.validateVersion())
    }

    func testEnvelopeRejectsUnsupportedVersion() {
        let envelope = AgentEnvelope(version: 2, payload: "snapshot")

        XCTAssertThrowsError(try envelope.validateVersion()) { error in
            XCTAssertEqual(
                error as? AgentProtocolError,
                .unsupportedVersion(received: 2, supported: AgentProtocol.currentVersion)
            )
        }
    }

    func testMetricValuePreservesUnavailableReason() throws {
        let metric: MetricValue<UInt64> = .unavailable(.resuming)
        let decoded = try JSONDecoder().decode(
            MetricValue<UInt64>.self,
            from: JSONEncoder().encode(metric)
        )

        XCTAssertEqual(decoded, metric)
        XCTAssertNil(decoded.value)
        XCTAssertEqual(decoded.availability, .resuming)
    }

    func testMetricValueKeepsUnknownAndGapDistinct() throws {
        let unknown = MetricValue<Double>.unknown(.initialSample)
        let gap = MetricValue<Double>.gap(.paused)

        XCTAssertNotEqual(unknown, gap)
        XCTAssertNil(unknown.value)
        XCTAssertNil(gap.value)
    }

    func testMetricValueUsesStableStateEncoding() throws {
        let metric: MetricValue<Double> = .available(41.25)
        let object = try XCTUnwrap(
            JSONSerialization.jsonObject(with: AgentWireCodec.encode(metric)) as? [String: Any]
        )

        XCTAssertEqual(object["state"] as? String, "available")
        XCTAssertEqual(object["value"] as? Double, 41.25)
    }

    func testWireCodecRejectsOversizedMessagesBeforeDecoding() {
        let data = Data(repeating: 0, count: AgentWireCodec.maximumMessageBytes + 1)

        XCTAssertThrowsError(try AgentWireCodec.decode(String.self, from: data)) { error in
            XCTAssertEqual(
                error as? AgentProtocolError,
                .messageTooLarge(
                    receivedBytes: AgentWireCodec.maximumMessageBytes + 1,
                    maximumBytes: AgentWireCodec.maximumMessageBytes
                )
            )
        }
    }

    func testSystemSampleRoundTripsWithMixedAvailability() throws {
        let sample = SystemSample(
            capturedAt: Date(timeIntervalSince1970: 1_725_000_000),
            monotonicNanoseconds: 42,
            cpuBusyPercent: .available(37.5),
            memory: .available(MemorySnapshot(
                physicalBytes: 16_000,
                freeBytes: 4_000,
                activeBytes: 5_000,
                inactiveBytes: 2_000,
                wiredBytes: 3_000,
                compressedBytes: 1_000,
                purgeableBytes: 500
            )),
            network: NetworkRate(
                receivedBytesPerSecond: .unavailable(.initialSample),
                sentBytesPerSecond: .available(128)
            ),
            thermalState: .available(.nominal),
            lowPowerModeEnabled: .available(false)
        )

        let decoded = try JSONDecoder().decode(
            SystemSample.self,
            from: JSONEncoder().encode(sample)
        )

        XCTAssertEqual(decoded, sample)
    }

    func testUnsupportedProcessProviderReturnsExplicitValuesForEveryProcess() {
        let provider = UnsupportedProcessMetricsProvider()
        let results = provider.sample(processes: [
            ObservedProcess(processID: 101, displayName: "Safari"),
            ObservedProcess(processID: 202, displayName: "Xcode"),
        ])

        XCTAssertEqual(results.count, 2)
        XCTAssertEqual(results[101]?.cpuBusyPercent.availability, .unsupported)
        XCTAssertEqual(results[202]?.memoryBytes.availability, .unsupported)
        XCTAssertEqual(results[101]?.networkReceivedBytesPerSecond.availability, .unsupported)
    }

    func testUnsupportedProcessProviderKeepsFirstDuplicateProcess() {
        let provider = UnsupportedProcessMetricsProvider()
        let results = provider.sample(processes: [
            ObservedProcess(processID: 101, displayName: "First"),
            ObservedProcess(processID: 101, displayName: "Duplicate"),
        ])

        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results[101]?.processID, 101)
    }

    func testPublicFoundationCapabilitiesDoNotOverclaimPrivateMetrics() {
        let report = CapabilityReport.publicFoundation

        XCTAssertEqual(report.systemCPU, .supported)
        XCTAssertEqual(report.systemNetwork, .supported)
        XCTAssertEqual(report.processCPU, .unavailable)
        XCTAssertEqual(report.processNetwork, .intentionallyUnsupported)
        XCTAssertEqual(report.subprocessInspection, .intentionallyUnsupported)
    }
}
