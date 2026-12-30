import Foundation

/// Declares a user-approved resource buffer contributed by a host setting (e.g. 60/90/120 Hz
/// Edge Visualizer) or an out-of-process extension so Performance Monitor discloses the
/// extra overhead transparently and adjusts spike alert thresholds accordingly.
public struct ResourceBudgetAllowance: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var ownerId: String
    public var ownerName: String
    public var settingLabel: String
    public var reason: String
    public var cpuDeltaBufferPercent: Double
    public var memoryDeltaBufferMB: Double
    public var gpuDeltaBufferPercent: Double
    public var batteryDeltaBufferScore: Double
    public var isActive: Bool

    public static let maxCPUBufferPercent: Double = 60.0
    public static let maxMemoryBufferMB: Double = 1024.0
    public static let maxGPUBufferPercent: Double = 50.0
    public static let maxBatteryBufferScore: Double = 60.0

    public init(
        id: String,
        ownerId: String,
        ownerName: String,
        settingLabel: String,
        reason: String,
        cpuDeltaBufferPercent: Double = 0.0,
        memoryDeltaBufferMB: Double = 0.0,
        gpuDeltaBufferPercent: Double = 0.0,
        batteryDeltaBufferScore: Double = 0.0,
        isActive: Bool = true
    ) {
        self.id = id
        self.ownerId = ownerId
        self.ownerName = ownerName
        self.settingLabel = settingLabel
        self.reason = reason
        self.cpuDeltaBufferPercent = cpuDeltaBufferPercent
        self.memoryDeltaBufferMB = memoryDeltaBufferMB
        self.gpuDeltaBufferPercent = gpuDeltaBufferPercent
        self.batteryDeltaBufferScore = batteryDeltaBufferScore
        self.isActive = isActive
    }

    public func clamped() -> ResourceBudgetAllowance {
        func clamp(_ value: Double, max maxVal: Double) -> Double {
            guard value.isFinite else { return 0.0 }
            return min(maxVal, max(0.0, value))
        }
        return ResourceBudgetAllowance(
            id: id.trimmingCharacters(in: .whitespacesAndNewlines),
            ownerId: ownerId.trimmingCharacters(in: .whitespacesAndNewlines),
            ownerName: ownerName.trimmingCharacters(in: .whitespacesAndNewlines),
            settingLabel: settingLabel.trimmingCharacters(in: .whitespacesAndNewlines),
            reason: reason.trimmingCharacters(in: .whitespacesAndNewlines),
            cpuDeltaBufferPercent: clamp(cpuDeltaBufferPercent, max: Self.maxCPUBufferPercent),
            memoryDeltaBufferMB: clamp(memoryDeltaBufferMB, max: Self.maxMemoryBufferMB),
            gpuDeltaBufferPercent: clamp(gpuDeltaBufferPercent, max: Self.maxGPUBufferPercent),
            batteryDeltaBufferScore: clamp(batteryDeltaBufferScore, max: Self.maxBatteryBufferScore),
            isActive: isActive
        )
    }

    public var hasNonZeroBuffer: Bool {
        cpuDeltaBufferPercent > 0.01
            || memoryDeltaBufferMB > 0.01
            || gpuDeltaBufferPercent > 0.01
            || batteryDeltaBufferScore > 0.01
    }

    public var compactBufferSummary: String {
        var parts: [String] = []
        if cpuDeltaBufferPercent > 0.01 {
            parts.append(String(format: "+%.0f%% CPU", cpuDeltaBufferPercent))
        }
        if memoryDeltaBufferMB > 0.01 {
            parts.append(String(format: "+%.0f MB RAM", memoryDeltaBufferMB))
        }
        if gpuDeltaBufferPercent > 0.01 {
            parts.append(String(format: "+%.0f%% GPU", gpuDeltaBufferPercent))
        }
        if batteryDeltaBufferScore > 0.01 {
            parts.append(String(format: "+%.0f Power", batteryDeltaBufferScore))
        }
        return parts.isEmpty ? "No extra buffer" : parts.joined(separator: " • ")
    }
}

/// Base spike thresholds combined with currently active user-approved resource allowances.
public struct EffectiveSpikeThresholds: Codable, Equatable, Sendable {
    public let baseCpuDeltaPercent: Double
    public let baseMemoryDeltaMB: Double
    public let baseGpuDeltaPercent: Double
    public let baseBatteryDeltaScore: Double

    public let approvedCpuBufferPercent: Double
    public let approvedMemoryBufferMB: Double
    public let approvedGpuBufferPercent: Double
    public let approvedBatteryBufferScore: Double

    public let activeAllowanceCount: Int

    public var effectiveCpuDeltaPercent: Double { baseCpuDeltaPercent + approvedCpuBufferPercent }
    public var effectiveMemoryDeltaMB: Double { baseMemoryDeltaMB + approvedMemoryBufferMB }
    public var effectiveGpuDeltaPercent: Double { baseGpuDeltaPercent + approvedGpuBufferPercent }
    public var effectiveBatteryDeltaScore: Double { baseBatteryDeltaScore + approvedBatteryBufferScore }

    public var hasAnyBuffer: Bool {
        approvedCpuBufferPercent > 0.01
            || approvedMemoryBufferMB > 0.01
            || approvedGpuBufferPercent > 0.01
            || approvedBatteryBufferScore > 0.01
    }

    public init(
        baseCpuDeltaPercent: Double,
        baseMemoryDeltaMB: Double,
        baseGpuDeltaPercent: Double,
        baseBatteryDeltaScore: Double,
        allowances: [ResourceBudgetAllowance]
    ) {
        self.baseCpuDeltaPercent = baseCpuDeltaPercent
        self.baseMemoryDeltaMB = baseMemoryDeltaMB
        self.baseGpuDeltaPercent = baseGpuDeltaPercent
        self.baseBatteryDeltaScore = baseBatteryDeltaScore

        let active = allowances.filter { $0.isActive && $0.hasNonZeroBuffer }
        self.activeAllowanceCount = active.count
        self.approvedCpuBufferPercent = min(
            ResourceBudgetAllowance.maxCPUBufferPercent,
            active.reduce(0.0) { $0 + max(0.0, $1.cpuDeltaBufferPercent) }
        )
        self.approvedMemoryBufferMB = min(
            ResourceBudgetAllowance.maxMemoryBufferMB,
            active.reduce(0.0) { $0 + max(0.0, $1.memoryDeltaBufferMB) }
        )
        self.approvedGpuBufferPercent = min(
            ResourceBudgetAllowance.maxGPUBufferPercent,
            active.reduce(0.0) { $0 + max(0.0, $1.gpuDeltaBufferPercent) }
        )
        self.approvedBatteryBufferScore = min(
            ResourceBudgetAllowance.maxBatteryBufferScore,
            active.reduce(0.0) { $0 + max(0.0, $1.batteryDeltaBufferScore) }
        )
    }
}
